"""Review or retire the completed, standalone RGX repro build package."""

import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import runpy
import stat
import subprocess


DEBUG = Path("rust/target/debug")
REPORT = Path("docs/upstream/rgx/class-before-recursive-body")
REPLAY = Path(".linkedspec-data/vendor-issues/rgx-recursive-body/cargo-replay.F484OA")
GUARD = Path("docs/checkpoints/REPO-HYGIENE.27/prune.py")
CLEAN = ["bash", "tools/run_cargo_local.sh", "clean", "--offline", "--manifest-path",
         str(REPLAY / "Cargo.toml"), "--package", "rgx-recursive-body-repro"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply-plan", metavar="SHA256")
    arguments = parser.parse_args()
    guard = runpy.run_path(str(GUARD))
    require = guard["require"]
    checked_stat = guard["checked_stat"]
    repo = subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip()
    require(Path.cwd().resolve() == Path(repo).resolve(), "run from LinkedSpec root")
    for name in ("Cargo.toml", "main.rs"):
        require((REPLAY / name).read_bytes() == (REPORT / name).read_bytes(),
                f"repro package differs from the report: {name}")
    require((REPLAY / "vendor/rgx").resolve(strict=True) == Path("rgx").resolve(strict=True),
            "repro dependency is outside the configured checkout")
    dependency_file = DEBUG / "reproduce.d"
    require(str(Path.cwd() / REPLAY / "main.rs") in dependency_file.read_text(),
            "binary does not belong to this repro run")

    candidates = [DEBUG / "reproduce", DEBUG / "reproduce.d",
                  *DEBUG.glob("deps/reproduce-*"),
                  *DEBUG.glob(".fingerprint/rgx-recursive-body-repro-*"),
                  *DEBUG.glob("incremental/reproduce-*")]
    candidates = sorted(path for path in candidates if os.path.lexists(path))
    require(bool(candidates), "no repro package outputs remain")
    entries = {}
    for path in candidates:
        require(path.resolve(strict=True) == Path.cwd() / path, f"unsafe root {path}")
        subtree = [path, *path.rglob("*")] if path.is_dir() else [path]
        for entry in subtree:
            info = checked_stat(entry)
            require(entry.resolve(strict=True) == Path.cwd() / entry
                    and (stat.S_ISDIR(info[0]) or stat.S_ISREG(info[0])), f"unsafe entry {entry}")
            require(entry.name not in {".git", ".hg", ".svn"}, f"repository boundary {entry}")
            entries[entry] = info
    require(not subprocess.check_output(["git", "ls-files", "-z", "--", *map(str, candidates)]),
            "repro package contains tracked files")
    subprocess.run(["git", "check-ignore", "-q", "--", str(DEBUG)], check=True)
    files = {path: info for path, info in entries.items() if stat.S_ISREG(info[0])}
    identities = {(info[1], info[2]): info for info in files.values()}
    links = Counter((info[1], info[2]) for info in files.values())
    require(all(links[key] == info[4] for key, info in identities.items()),
            "repro package has links outside the selected paths")

    environment = dict(os.environ, CARGO_TARGET_DIR=str(DEBUG.parent.resolve(strict=True)))
    preview = subprocess.check_output([*CLEAN, "--dry-run", "--verbose"], env=environment,
                                      text=True, stderr=subprocess.STDOUT)
    for line in preview.splitlines():
        if line.startswith("/"):
            require(Path(line).relative_to(Path.cwd()) in entries, "Cargo selected another package")
    require("no files deleted due to --dry-run" in preview, "missing Cargo dry-run confirmation")
    watched = {DEBUG: ({DEBUG: checked_stat(DEBUG)}, {})}
    guard["liveness"](watched, {path: ("repro build", info) for path, info in files.items()})
    rows = sorted((str(path), info) for path, info in entries.items())
    plan = hashlib.sha256(json.dumps(rows, separators=(",", ":")).encode()).hexdigest()
    print(json.dumps({"plan": plan, "files": len(files), "allocated_file_bytes":
                      sum(info[6] * 512 for info in identities.values())}), flush=True)
    if arguments.apply_plan is None:
        return
    require(arguments.apply_plan == plan, "repro output identities differ from the reviewed plan")
    require(all(checked_stat(path) == info for path, info in entries.items()), "repro output changed")
    subprocess.run(CLEAN, env=environment, check=True)
    require(all(not path.exists() and not path.is_symlink() for path in candidates), "repro output residue")


if __name__ == "__main__":
    main()
