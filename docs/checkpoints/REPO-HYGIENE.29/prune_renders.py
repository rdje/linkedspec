"""Retire the obsolete Lua review book renders after an exact idle plan."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys


GUARD = Path('docs/checkpoints/REPO-HYGIENE.27/prune.py')
DATA = Path('.linkedspec-data')


def render_root(suffix):
    return DATA / f'lua-startup-reading-2.1.{suffix}' / 'book'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    operation = parser.add_mutually_exclusive_group()
    operation.add_argument('--apply-plan', metavar='SHA256')
    operation.add_argument('--check-held-file', action='store_true')
    args = parser.parse_args()
    repo = subprocess.check_output(['git', 'rev-parse', '--show-toplevel'], text=True).strip()
    if Path(repo).resolve() != Path.cwd().resolve():
        parser.error('run from the LinkedSpec repository root')

    guard = runpy.run_path(str(GUARD))
    require = guard['require']
    book_inventory = guard['book_inventory']
    if args.check_held_file:
        held_file = render_root(3) / 'index.html'
        book_inventory(held_file.parent)
        with held_file.open('rb'):
            red = subprocess.run([sys.executable, __file__], capture_output=True, text=True, timeout=100)
        require(red.returncode != 0 and 'active project artifact' in red.stderr
                and str(held_file) in red.stderr, red.stdout + red.stderr)
        print('Held-file control refused the selected render.')
        return

    latest = render_root(21)
    latest_dirs, latest_files = book_inventory(latest)
    roots = [render_root(suffix) for suffix in range(3, 21)]
    referenced = guard['references'](root.parent for root in roots)
    books = {}
    for root in roots:
        if root.parent in referenced or not os.path.lexists(root):
            print(f'Retained or absent: {root}')
            continue
        directories, files = book_inventory(root)
        require(directories[root][7] < latest_dirs[latest][7], f'render is not older: {root}')
        require(not subprocess.check_output(['git', 'ls-files', '-z', '--', str(root)]),
                f'tracked entries under {root}')
        subprocess.run(['git', 'check-ignore', '-q', '--', str(root)], check=True)
        books[root] = (directories, files)

    require(books, 'no verified obsolete renders')
    guard['liveness'](books, {})
    rows = sorted((str(path), identity)
                  for inventories in books.values()
                  for entries in inventories
                  for path, identity in entries.items())
    plan = hashlib.sha256(json.dumps(rows, separators=(',', ':')).encode()).hexdigest()
    result = {
        'plan': plan,
        'roots': len(books),
        'files': sum(len(files) for _, files in books.values()),
        'allocated_file_bytes': sum(item[6] * 512 for _, files in books.values()
                                    for item in files.values()),
        'latest_files': len(latest_files),
    }
    print(json.dumps(result, sort_keys=True), flush=True)
    if args.apply_plan is None:
        return

    require(plan == args.apply_plan, 'render inventory differs from the reviewed plan')
    require(shutil.rmtree.avoids_symlink_attacks, 'this runtime lacks confined tree removal')
    for root, inventory in books.items():
        require(book_inventory(root) == inventory, f'render changed: {root}')
        shutil.rmtree(root)
    require(not any(os.path.lexists(root) for root in books), 'obsolete render residue')
    require(book_inventory(latest) == (latest_dirs, latest_files), 'current render changed')
    print('Removed only the reviewed roots. Current render identities are unchanged.')


if __name__ == '__main__':
    main()
