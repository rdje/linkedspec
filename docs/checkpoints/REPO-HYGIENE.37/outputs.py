"""Plan or retire idle, superseded LinkedSpec outputs at the December 14 boundary."""
import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import re
import runpy
import shutil
import stat
import subprocess

BASE = Path(".linkedspec-data")
SCRATCH = BASE / "scratch"
CURRENT = BASE / "session34-helper-comment/book"
GUARD = Path("docs/checkpoints/REPO-HYGIENE.27/prune.py")
HEAD = "cdb5c9299114ed671c6f60743913eb8fc8582fbd"
if hashlib.sha256(GUARD.read_bytes()).hexdigest() != "364fb6029214a000ec4eca82d0ba982afaface35527d02ee3418c2574212ac75":
    raise ValueError("reviewed guard changed")
guard = runpy.run_path(str(GUARD))
require = guard["require"]
safe_directory = guard["safe_directory"]
safe_file = guard["safe_file"]
validate = guard["validate_file"]
inventory = guard["book_inventory"]


def children(parent):
    """Descend only inside the selected project, without following aliases."""
    safe_directory(parent)
    for path in sorted(parent.iterdir()):
        info = path.lstat()
        if stat.S_ISDIR(info.st_mode) and info.st_dev == guard["DEVICE"] and info.st_uid == guard["UID"]:
            if not any(os.path.lexists(path / m) for m in guard["REPOSITORIES"]):
                yield path


def render_roots():
    for parent in (BASE, SCRATCH):
        for path in children(parent):
            if path.name in {"cache", "runs", "repo-hygiene-37", "push-monitor", "push-monitor-v2",
                             "book-native-payload-version"}:
                continue
            if (path / "index.html").is_file():
                yield path
            for child in children(path):
                if child.name.startswith("book") or child.name.endswith("-book"):
                    if (child / "index.html").is_file():
                        yield child
                    elif parent == SCRATCH and child.name.startswith("book-"):
                        # The historical source fixture beside the render is retained.
                        book = child / "docs/linkedspec-book/book"
                        try:
                            safe_directory(book)
                        except (OSError, ValueError):
                            continue
                        yield book


def compiler_files(builds):
    for build in builds:
        safe_directory(build)
        safe_file(build / ".cargo-lock")
        deps = build / "deps"
        safe_directory(deps)
        for file in sorted(deps.iterdir()):
            if re.fullmatch(r"lib\w+-[a-f0-9]{16}\.(rlib|rmeta)", file.name):
                yield file, b"!<arch>\n" if file.suffix == ".rlib" else b"rust\0\0\0"
            elif file.name.endswith(".rcgu.o"):
                # 64-bit little-endian Mach-O, arm64, MH_OBJECT.
                yield file, bytes.fromhex("cffaedfe0c0000010000000001000000")
        for crate in children(build / "incremental"):
            for session in children(crate):
                for name in guard["RUST_CACHE_FILES"]:
                    file = session / name
                    if os.path.lexists(file):
                        yield file, b"RSIC"


def log_candidates():
    roots = [BASE, BASE / "logs", BASE / "verification", BASE / "normal-hook-restoration",
             BASE / "rgx-adoption-2162", SCRATCH]
    roots.extend(path for path in children(SCRATCH) if path.name not in {"runs", "tmp"})
    roots.append(SCRATCH / "backend-integration83/public-interface")
    signatures = (b"[ci] repo root: ", b"Compiling ", b"Blocking waiting for file lock",
                  b"[rgx] ", b"[memory-pointer] ok: ", b"[mdbook] building LinkedSpec book",
                  b"t/phase0_regression.t .. ", b"Finished ", b"Running unittests ")
    for root in roots:
        safe_directory(root)
        for path in root.iterdir():
            if path.suffix not in {".log", ".stderr", ".tap"}:
                continue
            info = path.lstat()
            if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1 or info.st_mode & 0o111:
                continue
            if not info.st_blocks or info.st_mtime_ns >= CURRENT.stat().st_mtime_ns:
                continue
            with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW), "rb") as stream:
                start = stream.read(256)
            if start.lstrip().startswith(signatures):
                yield path, start


def reader_references(paths):
    # Protect canonical paths, tracked reader basenames and claim bindings.
    # Limit reader scanning to project sources, never submodules.
    # The archived consumer reports name adopted-bootstrap.log and a
    # different bootstrap.log. Preserve those exact paths and keep looking
    # for the complete December adoption path instead of a suffix match.
    named_logs = {p for p in paths if p.suffix in {".log", ".stderr", ".tap"}
                  and p != BASE / "rgx-adoption-2162/bootstrap.log"}
    names = {p.name for p in named_logs}
    keys = sorted({str(p) for p in paths} | names)
    require(all("\n" not in key for key in keys), "unexpected newline in candidate")
    command = ["rg", "--no-config", "-j1", "--no-filename", "-F", "-o", "-f", "-",
               "-g", "!docs/checkpoints/REPO-HYGIENE.37/**",
               "docs", "scripts", "tools", "doctrine", "t", "tests", "perl", "rust", "dart",
               "julia", "lua", "bin", *sorted(str(path) for path in Path(".").glob("*.md"))]
    result = subprocess.run(command, input="\n".join(keys) + "\n", text=True, capture_output=True)
    require(result.returncode in (0, 1) and not result.stderr, "incomplete reader search")
    hits = set(result.stdout.splitlines())
    return {p for p in paths if str(p) in hits or (p in named_logs and p.name in hits)}


def plan():
    current = inventory(CURRENT)
    books, files = {}, {}
    for root in render_roots():
        if root == CURRENT:
            continue
        try:
            book = inventory(root)
        except (ValueError, OSError):
            continue
        if book[0][root][7] < current[0][CURRENT][7]:
            books[root] = book
    builds = [SCRATCH / name / ".app-data/target/debug" for name in guard["INTEGRATION_ROOTS"]]
    builds.append(BASE / "rgx-adoption-2162/probe-target/debug")
    for path, magic in compiler_files(builds):
        record = guard["checked_stat"](path)
        if not stat.S_ISREG(record[0]) or record[4] != 1 or record[0] & 0o111:
            continue
        if record[7] >= current[0][CURRENT][7]:
            continue
        validate(path, record, magic)
        files[path] = ("compiler", record, magic, None)
    for path, prefix in log_candidates():
        files[path] = ("log", safe_file(path), prefix, None)

    # The other remaining packs have named recovery or diagnostic consumers.
    stamp = "20261118T103037.956259Z"
    base = BASE / "push-monitor" / stamp
    safe_directory(base)
    pack = base / "outgoing-estimate.pack"
    if pack.exists():
        receipt = base / "result.json"
        latest = BASE / "push-monitor-v2/latest.json"
        safe_file(receipt)
        safe_file(latest)
        result = json.loads(receipt.read_bytes())
        require(result["evidence"] == str(base) and json.loads(latest.read_bytes()).get("raw_pack_path") != str(pack),
                "pack is current or receipt is unrelated")
        for field in ("head", "cached_origin_main"):
            subprocess.run(["git", "cat-file", "-e", result[field] + "^{commit}"], check=True)
        record = safe_file(pack)
        require(record[5] == result["estimated_non_thin_pack_bytes"], "pack size changed")
        validate(pack, record, b"PACK", result["pack_sha256"])
        files[pack] = ("estimate", record, b"PACK", result["pack_sha256"])

    # The task-capacity telemetry references the receipt directory. It uses
    # result.json, which stays in place. Check the actual pack path separately.
    referenced = reader_references(set(books) | set(files))
    for path in referenced:
        books.pop(path, None)
        files.pop(path, None)
    require(books and files, "empty selection")
    watched = {build: ({build: guard["checked_stat"](build)}, {}) for build in builds}
    return books, files, watched, current


def run():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply-plan", metavar="SHA256")
    mode.add_argument("--check-held-file", action="store_true")
    args = parser.parse_args()
    require(Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip()) == Path.cwd(),
            "run from the project root")
    require(subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip() == HEAD, "activation changed")
    require(not subprocess.check_output(["git", "ls-files", "--", str(BASE)]), "tracked project storage")
    books, files, watched, current = plan()
    selected = {path: (kind, info) for path, (kind, info, _, _) in files.items()}
    for root, (_, entries) in books.items():
        require(not selected.keys() & entries.keys(), "overlapping selection")
        selected.update({p: ("render", info) for p, info in entries.items()})
    names = {os.fsencode(p) for p in selected}
    ignored = subprocess.check_output(["git", "check-ignore", "-z", "--stdin"], input=b"\0".join(names) + b"\0")
    require(set(ignored.rstrip(b"\0").split(b"\0")) == names, "unignored candidate")
    counts, sizes = Counter(), Counter()
    for kind, info in selected.values():
        counts[kind] += 1
        sizes[kind] += info[6] * 512
    rows = sorted((str(p), kind, info) for p, (kind, info) in selected.items())
    digest = hashlib.sha256(json.dumps(rows, separators=(",", ":")).encode()).hexdigest()
    if args.check_held_file:
        held = next(iter(files))
        with held.open("rb"):
            try:
                guard["liveness"]({**watched, **books}, files)
            except ValueError as error:
                require("active project artifact" in str(error) and str(held) in str(error), "wrong refusal")
            else:
                raise ValueError("held file accepted")
        print("Refused held file", held)
    guard["liveness"]({**watched, **books}, files)
    print(json.dumps(dict(plan=digest, renders=len(books), files=counts, allocated=sizes)), flush=True)
    if not args.apply_plan:
        for path, kind, info in rows:
            print(kind, info[6] * 512, path, sep="\t")
        return
    require(digest == args.apply_plan, "reviewed candidates changed")
    require(shutil.rmtree.avoids_symlink_attacks, "unconfined render removal")
    for path, (_, expected, magic, sha) in files.items():
        require(safe_file(path) == expected, f"changed: {path}")
        validate(path, expected, magic, sha)
        require(safe_file(path) == expected, f"replaced: {path}")
        path.unlink()
    for root, expected in books.items():
        require(inventory(root) == expected, f"render changed: {root}")
        shutil.rmtree(root)
    require(not any(os.path.lexists(p) for p in [*books, *selected]), "residue")
    require(inventory(CURRENT) == current, "current reader changed")
    print("Selected outputs absent. Current book unchanged.")


if __name__ == "__main__":
    run()
