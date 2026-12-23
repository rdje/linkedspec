"""Verify the November staged patch without modifying the checkout or Git index."""

import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
from tempfile import TemporaryDirectory


PACKET = Path(__file__).resolve().parent.relative_to(Path.cwd())
ARCHIVE = Path(".linkedspec-data/historical-artifacts") / PACKET
PARENT = "d0465873b761dbaa1412fcfb5355d79b662435ee^1"
PREIMAGES = {
    "KNOWLEDGE_MAP.md": "866cfdae394eff6c75c5cc5f4e1982b08b8c2eb0",
    "MEMORY.md": "28b73e46784e940762f0dc7c4825d1ffd9a5fc66",
}
INDEX_HEADER = re.compile(rb"index [0-9a-f]{40}\.\.([0-9a-f]{40})(?: [0-7]{6})?")


def git(*args, env=None, body=None):
    return subprocess.run(
        ["git", *args], env=env, input=body, stdout=subprocess.PIPE, check=True
    ).stdout


def replacement_blobs(patch):
    paths = {}
    for line in io.BytesIO(patch):
        if line.startswith(b"diff --git "):
            path = shlex.split(line.decode("utf-8"))[-1].removeprefix("b/")
        match = INDEX_HEADER.fullmatch(line.rstrip(b"\n"))
        if match:
            paths[os.fsencode(path)] = match[1]
    return paths


def replay(archive, scratch):
    receipt = json.loads((PACKET / "channel-representation.json").read_bytes())
    with gzip.open(archive / "channel-staged-before.patch.gz", "rb") as stream:
        patch = stream.read()
    if hashlib.sha256(patch).hexdigest() != receipt["staged_before_patch_sha256"]:
        raise ValueError("staged patch digest differs from the original capture")

    source_objects = Path(os.fsdecode(git("rev-parse", "--git-path", "objects")).rstrip("\n")).resolve()
    relative_objects = os.path.relpath(source_objects, scratch / "objects")
    if source_objects.stat().st_dev != scratch.stat().st_dev or "\n" in relative_objects:
        raise ValueError("the source object store must be on the repository volume with a single-line path")
    objects = scratch / "objects"
    (objects / "info").mkdir(parents=True)
    (objects / "info" / "alternates").write_text(relative_objects + "\n")
    env = dict(
        os.environ, GIT_INDEX_FILE=str(scratch / "index"), GIT_OBJECT_DIRECTORY=str(objects),
        GIT_OPTIONAL_LOCKS="0", GIT_NO_LAZY_FETCH="1",
    )
    env.pop("GIT_ALTERNATE_OBJECT_DIRECTORIES", None)
    git("read-tree", PARENT, env=env)
    for path, oid in PREIMAGES.items():
        body = (archive / "staged-before-preimages" / path).read_bytes()
        if git("hash-object", "-w", "--stdin", env=env, body=body).strip() != oid.encode():
            raise ValueError(f"{path} differs from the original staged patch preimage")
        git("update-index", "--add", "--cacheinfo", f"100644,{oid},{path}", env=env)

    git("apply", "--cached", "--binary", "--whitespace=nowarn", "-", env=env, body=patch)
    actual = {}
    for entry in git("ls-files", "--stage", "-z", env=env).split(b"\0"):
        if entry:
            metadata, path = entry.split(b"\t", 1)
            actual[path] = metadata.split()[1]
    expected = replacement_blobs(patch)
    if not expected:
        raise ValueError("staged patch does not declare replacement blobs")
    for path, oid in expected.items():
        result = actual.get(path) or b"0" * 40
        if result != oid:
            raise ValueError(f"replayed blob differs for {os.fsdecode(path)}")
    return len(expected)


if __name__ == "__main__":
    with TemporaryDirectory(prefix="staged-patch-", dir=os.environ["LINKEDSPEC_RUN_DIR"]) as scratch:
        verified = replay(ARCHIVE, Path(scratch))
    print(f"Verified the staged recovery patch and {verified} declared blob identities in isolation.")
