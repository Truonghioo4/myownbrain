#!/usr/bin/env python3
"""Token usage per Orca bot in a time window, read from Claude Code transcripts.

    python3 tools/flow-bot-usage.py --from "2026-12-04 09:00" --to "2026-12-04 12:00"

One row per bot: API calls, input Mtok (cache read + write + uncached), average and peak
context per call, output Mtok, auto-compactions. Cost driver = avg context x calls.
"""
import argparse
import json
import re
import sqlite3
import subprocess
from pathlib import Path
from datetime import datetime

from orca_bot_homes import BOT_REPOS, local_roster, match_bot_homes

PROJECTS = Path.home() / '.claude/projects'
BOT_HOME = Path.home() / '.orca/bots'
SESSION_DB = Path.home() / 'Library/Application Support/orca/agent-session-domain.db'


def chat_transcripts(chat, session_db):
    chat = chat.removeprefix('orca_session_id:')
    with sqlite3.connect(session_db.as_uri() + '?mode=ro', uri=True) as db:
        row = db.execute('SELECT record_json FROM agent_session_records WHERE session_id = ?', (chat,)).fetchone()
    if not row:
        raise ValueError(f'Unknown Orca chat: {chat}')
    handles = json.loads(row[0]).get('providerHandleChain', [])
    return {link['handle']['sessionId'] for link in handles if link['handle'].get('provider') == 'claude'}


def ts(value):
    return datetime.fromisoformat(value.replace('Z', '+00:00')).astimezone()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--from', dest='start', required=True, help='local time, e.g. "2026-12-04 09:00"')
    ap.add_argument('--to', dest='end', default=None, help='local time, default now')
    ap.add_argument('--chat', action='append', default=[], help='Orca chat ID of a ticket participant; repeat per chat')
    ap.add_argument('--session-db', type=Path, default=SESSION_DB, help='Orca session database on this machine')
    args = ap.parse_args()
    selected = set()
    for chat in args.chat:
        try:
            transcripts = chat_transcripts(chat, args.session_db.expanduser().resolve())
        except (sqlite3.Error, ValueError) as exc:
            ap.error(str(exc))
        if not transcripts:
            print(f'No Claude transcript registered for {chat}')
        selected.update(transcripts)
    if args.chat and not selected:
        return
    try:
        homes, _, _ = match_bot_homes(BOT_HOME, local_roster())
    except (OSError, ValueError, TypeError, KeyError, subprocess.SubprocessError) as exc:
        ap.error(f'Could not read Orca bot homes: {exc}')
    found = set()
    start = ts(args.start)
    end = ts(args.end) if args.end else datetime.now().astimezone()

    print(f'{"bot":13} {"calls":>6} {"in Mtok":>8} {"avg ctx":>8} {"peak":>8} {"out Mtok":>8} {"compact":>7}')
    total_calls = total_in = 0
    for folder, identity in homes.items():
        if identity['name'] not in BOT_REPOS:
            continue
        bot = BOT_REPOS[identity['name']].removesuffix('-bot')
        calls = tok_in = tok_out = peak = compacts = 0
        messages = {}
        home = BOT_HOME / folder
        projects = {PROJECTS / re.sub(r'[^a-zA-Z0-9-]', '-', str(path)) for path in (home, home.resolve())}
        for path in sorted({file for project in projects for file in project.glob('*.jsonl')}):
            if selected and path.stem not in selected:
                continue
            found.add(path.stem)
            if datetime.fromtimestamp(path.stat().st_mtime).astimezone() < start:
                continue
            with path.open(errors='ignore') as transcript:
                for line in transcript:
                    try:
                        row = json.loads(line)
                        when = ts(row['timestamp'])
                    except (ValueError, KeyError, TypeError):
                        continue
                    if not start <= when <= end:
                        continue
                    if row.get('subtype') == 'compact_boundary' or row.get('isCompactSummary'):
                        compacts += 1
                    usage = (row.get('message') or {}).get('usage') if isinstance(row.get('message'), dict) else None
                    if not usage:
                        continue
                    key = row['message'].get('id') or row.get('requestId') or row.get('uuid')
                    if not key:
                        continue
                    if key not in messages or when >= messages[key][0]:
                        messages[key] = (when, usage)
        for _, usage in messages.values():
            ctx = sum(usage.get(k) or 0 for k in
                      ('input_tokens', 'cache_read_input_tokens', 'cache_creation_input_tokens'))
            calls += 1
            tok_in += ctx
            tok_out += usage.get('output_tokens') or 0
            peak = max(peak, ctx)
        if calls:
            print(f'{bot:13} {calls:6} {tok_in / 1e6:8.1f} {tok_in / calls / 1e3:7.0f}k {peak / 1e3:7.0f}k '
                  f'{tok_out / 1e6:8.2f} {compacts:7}')
        total_calls += calls
        total_in += tok_in
    if selected - found:
        ap.error('Missing bot transcripts: ' + ', '.join(sorted(selected - found)))
    print(f'{"total":13} {total_calls:6} {total_in / 1e6:8.1f}')


if __name__ == '__main__':
    main()
