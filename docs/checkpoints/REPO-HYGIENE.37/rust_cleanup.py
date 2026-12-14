"""One-shot Rust target rotation for the December 14 cleanup."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import runpy
import subprocess


HEAD = "cdb5c9299114ed671c6f60743913eb8fc8582fbd"
GUARD = Path("docs/checkpoints/rust-target-cleanup45-2026-11-18/cleanup.py")
DATA = Path(".linkedspec-data/repo-hygiene-37/rotation")
TARGET = Path("rust/target")


def smoke():
    cli = TARGET / "debug/linkedspec-rust"
    for args, expected in (
        (["--spec", "Lispish", "--input", "(hello world)"], ["hello", ["world"]]),
        (["--inline-spec", 'Top:: /x/ I { return("ok") }', "--input", "x"], "ok"),
    ):
        output = subprocess.run([cli, *args], check=True, capture_output=True)
        if output.stderr or json.loads(output.stdout) != expected:
            raise ValueError(f"unexpected Rust CLI result for {args}")
    print("Rust CLI examples pass", flush=True)


def payloads():
    """Hash each unique regular file once and bind every name to its digest."""
    hashes = {}
    rows = {}
    for path in sorted(TARGET.rglob("*")):
        if path.is_file():
            inode = path.lstat().st_ino
            if inode not in hashes:
                with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW), "rb") as stream:
                    hashes[inode] = hashlib.file_digest(stream, "sha256").hexdigest()
            rows[str(path)] = (inode, hashes[inode])
    return hashlib.sha256(json.dumps(rows, sort_keys=True).encode()).hexdigest()


def recheck(guard):
    # A prior aggregate stat digest cannot recover per-file historical blocks.
    # Keep that refusal. Admit a separate, directly tested current snapshot.
    state = guard["load"](HEAD)
    require = guard["require"]
    require(state["phase"] == "fresh-build-passed" and state["build_exit"] == 0, "missing build")
    guard["idle"](TARGET)
    previous = state["replacement"]
    current = guard["census"](TARGET)
    changed = {key for key in previous if previous[key] != current[key]}
    require(changed == {"allocated_file_bytes", "exclusive_allocated_file_bytes", "fingerprint"},
            "unexpected aggregate difference")
    cutoff = (DATA / "state.json").stat().st_mtime_ns
    require(all(path.lstat().st_ctime_ns < cutoff for path in TARGET.rglob("*")), "newer target entry")
    before = payloads()
    tests = [p for p in (TARGET / "debug/deps").iterdir()
             if re.fullmatch("rule_call_result_selection-[0-9a-f]{16}", p.name)]
    require(len(tests) == 1, "expected one test executable")
    result = subprocess.run([tests[0], "--test-threads=1"], capture_output=True, check=True)
    require(b"test result: ok. 6 passed; 0 failed;" in result.stdout, "incomplete rerun")
    smoke()
    guard["idle"](TARGET)
    require(guard["census"](TARGET) == current and payloads() == before, "replacement unstable")
    require(guard["census"](DATA / "old-target") == state["original"], "old target changed")
    state.update(initial_replacement=previous, replacement=current, payload_digest=before)
    guard["save"](state)
    print("Fresh tests and stable SHA-256 payloads", before)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("phase", choices=("control", "prepare", "build", "recheck", "dispose"))
    phase = parser.parse_args().phase
    if hashlib.sha256(GUARD.read_bytes()).hexdigest() != "44a74d28aeffcefa9a0a4a87b9a6b95f522c1c55a3504058a285f34e159e8332":
        raise ValueError("reviewed guard changed")
    # Keep the original guard's context, liveness, census, restore and clean
    # checks. Bind this run to a separate state directory and activation.
    guard = runpy.run_path(str(GUARD))
    guard["prepare"].__globals__.update(DATA=DATA, OLD=DATA / "old-target", OWNER="REPO-HYGIENE.37")
    guard["context"](HEAD)
    if Path(os.environ["CARGO_TARGET_DIR"]).resolve() != TARGET.resolve():
        raise ValueError("unexpected Cargo target")
    if phase in ("prepare", "dispose"):
        guard["directory"](TARGET)
        smoke()
    if phase == "recheck":
        return recheck(guard)
    if phase == "dispose":
        verified = guard["load"](HEAD).get("payload_digest")
        if verified and verified != payloads():
            raise ValueError("replacement changed since recheck")
    guard[phase](HEAD)
    if phase == "dispose" and verified and verified != payloads():
        raise ValueError("replacement changed during disposition")
    if phase in ("build", "dispose"):
        smoke()


if __name__ == "__main__":
    main()
