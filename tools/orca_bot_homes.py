"""Discover local Orca bots and match them to their home folders."""

import json
import os
import subprocess
import sys

BOT_REPOS = {
    'Akashi (Reviewer)': 'akashi-bot',
    'Aomine (Dev)': 'aomine-bot',
    'Midorima (Tester)': 'midorima-bot',
    'Momoi (BA)': 'momoi-bot',
    'Murasakibara (DevOps)': 'murasakibara-bot',
    'Kise (Designer)': 'kise-bot',
}
REQUIRED_BOTS = tuple(name for name in BOT_REPOS if name != 'Kise (Designer)')


def orca_command():
    configured = os.environ.get('ORCA_CLI_COMMAND')
    if configured:
        return configured
    if os.environ.get('ORCA_DEV_REPO_ROOT'):
        return 'orca-dev'
    return 'orca-ide' if sys.platform.startswith('linux') else 'orca'


def local_roster():
    result = subprocess.run(
        [orca_command(), 'bot', 'list', '--environment', 'local', '--json'],
        capture_output=True, text=True, check=True, timeout=20
    )
    payload = json.loads(result.stdout)
    if payload.get('ok') is not True or not isinstance(payload.get('result', {}).get('bots'), list):
        raise ValueError('Phản hồi danh sách bot Orca không hợp lệ')
    return [bot for bot in payload['result']['bots'] if not bot.get('server')]


def match_bot_homes(root, roster):
    homes = {}
    errors, notes = [], []
    roster_ids = {bot['id'] for bot in roster}
    for folder in sorted(os.listdir(root)):
        bj = os.path.join(root, folder, 'bot.json')
        if not os.path.isfile(bj):
            continue
        try:
            with open(bj) as handle:
                bot_id = json.load(handle)['id']
            if not isinstance(bot_id, str) or not bot_id:
                raise ValueError('id không hợp lệ')
        except (OSError, ValueError, KeyError, TypeError):
            notes.append(f'{folder}: bot.json không đọc được hoặc thiếu ID')
            continue
        if bot_id not in roster_ids:
            notes.append(f'{folder}: thư mục chưa đăng ký trong Orca local')
            continue
        # Resolve symlinks so two aliases to the same home do not look like two homes.
        home = os.path.realpath(os.path.join(root, folder))
        homes.setdefault(bot_id, {}).setdefault(home, folder)

    by_name = {}
    for bot in roster:
        by_name.setdefault(bot['name'].casefold(), []).append(bot)
    for name in REQUIRED_BOTS:
        if name.casefold() not in by_name:
            errors.append(f'{name}: thiếu bot trong Orca local')
    for matches in by_name.values():
        if len(matches) > 1:
            errors.append(f"{matches[0]['name']}: trùng tên trong Orca local")

    bots = {}
    for bot in roster:
        matches = homes.get(bot['id'], {})
        if len(matches) != 1:
            reason = 'thiếu thư mục có bot.json đúng ID' if not matches else 'nhiều thư mục có cùng ID'
            errors.append(f"{bot['name']}: {reason}")
            continue
        folder = next(iter(matches.values()))
        bots[folder] = bot
    return bots, errors, notes
