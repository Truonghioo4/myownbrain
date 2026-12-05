#!/usr/bin/env python3
"""Link registered local Orca bots to their Git checkouts."""

import argparse
import json
from pathlib import Path
import stat
import subprocess
import sys
from tempfile import mkdtemp

from orca_bot_homes import BOT_REPOS, local_roster, match_bot_homes


def bot_id(manifest):
    return json.loads(manifest.read_bytes())['id']


def check_checkout(repo):
    top = subprocess.check_output(
        ['git', '-C', str(repo), 'rev-parse', '--show-toplevel'], text=True
    ).strip()
    soul = repo / 'SOUL.md'
    if Path(top).resolve() != repo or not soul.is_file() or soul.is_symlink():
        raise ValueError(f'{repo}: cần thư mục gốc của repo bot và SOUL.md')
    tracked = subprocess.check_output(['git', '-C', str(repo), 'ls-files', '--', 'bot.json'])
    if tracked or subprocess.run(
        ['git', '-C', str(repo), 'check-ignore', '--quiet', '--', 'bot.json']
    ).returncode:
        raise ValueError(f'{repo}: bot.json phải được Git ignore')


def plan_links(root, repo_root, roster):
    team = [bot for bot in roster if bot['name'] in BOT_REPOS]
    homes, errors, _ = match_bot_homes(root, team)
    if errors:
        raise ValueError('\n'.join(errors))
    plans = []
    for folder, bot in homes.items():
        home = root / folder
        repo = (repo_root / BOT_REPOS[bot['name']]).resolve(strict=True)
        if home.is_symlink() and home.resolve(strict=True) != repo:
            raise ValueError(f'{home}: đang trỏ tới checkout khác')
        if home.resolve() == repo and not home.is_symlink():
            raise ValueError(f'{home}: repo nằm ngay trong thư mục home Orca')
        check_checkout(repo)
        manifest = repo / 'bot.json'
        if manifest.is_symlink() or (manifest.exists() and bot_id(manifest) != bot['id']):
            raise ValueError(f'{manifest}: manifest thuộc bot khác hoặc là symlink')
        if manifest.exists() and manifest.read_bytes() != (home / 'bot.json').read_bytes():
            raise ValueError(f'{manifest}: khác manifest đang dùng trong Orca')
        plans.append((home, repo, bot['id']))
    if len({repo for _, repo, _ in plans}) != len(plans):
        raise ValueError('Hai bot đang trỏ cùng một checkout')
    return plans


def link_home(home, repo, expected_id, backup):
    source = home / 'bot.json'
    target = repo / 'bot.json'
    if bot_id(source) != expected_id or home.is_symlink():
        raise ValueError(f'{home}: thư mục hoặc ID đổi trong lúc setup')
    contents = source.read_bytes()
    created = moved = linked = False
    saved = backup / home.name
    try:
        if target.is_symlink():
            raise ValueError(f'{target}: manifest là symlink')
        if target.exists():
            if target.read_bytes() != contents:
                raise ValueError(f'{target}: khác manifest đang dùng trong Orca')
        else:
            with target.open('xb') as out:
                created = True
                out.write(contents)
        home.rename(saved)
        moved = True
        home.symlink_to(repo, target_is_directory=True)
        linked = True
        if home.resolve(strict=True) != repo or bot_id(home / 'bot.json') != expected_id:
            raise ValueError(f'{home}: không xác minh được link')
        lock_soul(repo)
    except BaseException:
        if linked:
            home.unlink()
        if moved:
            saved.rename(home)
        if created:
            target.unlink()
        raise


def lock_soul(repo):
    soul = repo / 'SOUL.md'
    mode = stat.S_IMODE(soul.stat().st_mode)
    if mode & 0o222:
        soul.chmod(mode & ~0o222)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo-root', type=Path, default=Path.home() / 'Workspaces/bot')
    parser.add_argument('--root', type=Path, default=Path.home() / '.orca/bots')
    parser.add_argument('--apply', action='store_true', help='Apply the changes after reviewing the dry run')
    args = parser.parse_args()
    root = args.root.expanduser().resolve()
    try:
        plans = plan_links(root, args.repo_root.expanduser().resolve(), local_roster())
        backup = None
        for home, repo, expected_id in plans:
            if home.is_symlink():
                print(f'Đã nối {home.name} → {repo}')
                if args.apply:
                    lock_soul(repo)
                continue
            if args.apply:
                if backup is None:
                    parent = root.parent / 'bot-backups'
                    parent.mkdir(mode=0o700, exist_ok=True)
                    backup = Path(mkdtemp(prefix='repo-link-', dir=parent))
                    print(f'Bản sao lưu: {backup}', flush=True)
                link_home(home, repo, expected_id, backup)
            print(f'{"Đã nối" if args.apply else "Sẽ nối"} {home.name} → {repo}')
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as error:
        print(f'LỖI: {error}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
