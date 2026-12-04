"""Retire only the reviewed, idle December 4 mdBook renders."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys


DATA = Path(".linkedspec-data")
GUARD = Path("docs/checkpoints/REPO-HYGIENE.27/prune.py")
CURRENT = DATA / "perl-bare-array-98/book"
RENDER_OWNERS = (
    *(f"lua-startup-reading-2.1.{number}" for number in range(21, 26)),
    *(f"lua-startup-reading-2.30.{number}" for number in range(3, 7)),
    "lua-startup-reading-2.4.2",
    "lua-startup-reading-2.5.2",
    "lua-startup-reading-2.6.2",
    "lua-startup-reading-2.7.3",
    "perl-numeric-array-94",
    "repo-hygiene-29",
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply-plan", metavar="SHA256")
    mode.add_argument("--check-held-file", action="store_true")
    arguments = parser.parse_args()
    repo = subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip()
    if Path(repo).resolve() != Path.cwd().resolve():
        parser.error("run from the LinkedSpec repository root")

    guard = runpy.run_path(str(GUARD))
    require = guard["require"]
    inventory = guard["book_inventory"]
    current = inventory(CURRENT)
    roots = [DATA / owner / "book" for owner in RENDER_OWNERS]
    reader_paths = guard["references"](root.parent for root in roots)
    selected = {}
    for root in roots:
        if root.parent in reader_paths or not os.path.lexists(root):
            print(f"Retained or absent: {root}", file=sys.stderr)
            continue
        book = inventory(root)
        require(book[0][root][7] < current[0][CURRENT][7], f"render is not older: {root}")
        require(not subprocess.check_output(["git", "ls-files", "-z", "--", str(root)]),
                f"tracked entries under {root}")
        subprocess.run(["git", "check-ignore", "-q", "--", str(root)], check=True)
        selected[root] = book

    require(selected, "no verified obsolete renders")
    if arguments.check_held_file:
        held = next(iter(selected)) / "index.html"
        with held.open("rb"):
            child = subprocess.run([sys.executable, __file__], capture_output=True, text=True, timeout=100)
        require(child.returncode != 0 and "active project artifact" in child.stderr
                and str(held) in child.stderr, child.stdout + child.stderr)
        print(f"Held-file control refused {held}.")
        return

    guard["liveness"](selected, {})
    rows = sorted((str(path), identity)
                  for book in selected.values() for entries in book for path, identity in entries.items())
    digest = hashlib.sha256(json.dumps(rows, separators=(",", ":")).encode()).hexdigest()
    print(json.dumps({
        "plan": digest,
        "roots": [str(root) for root in selected],
        "files": sum(len(files) for _, files in selected.values()),
        "allocated_file_bytes": sum(item[6] * 512 for _, files in selected.values() for item in files.values()),
        "current_files": len(current[1]),
    }, sort_keys=True), flush=True)

    if arguments.apply_plan is None:
        return
    require(digest == arguments.apply_plan, "render inventory differs from the reviewed plan")
    require(shutil.rmtree.avoids_symlink_attacks, "this runtime lacks confined tree removal")
    for root, book in selected.items():
        require(inventory(root) == book, f"render changed: {root}")
        shutil.rmtree(root)
    require(not any(os.path.lexists(root) for root in selected), "obsolete render residue")
    require(inventory(CURRENT) == current, "current render changed")
    print("Removed only the reviewed roots. Current render identities are unchanged.")


if __name__ == "__main__":
    main()
