"""Validate paged admissions and configured limits for maintained references."""
from collections import Counter
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import subprocess
from task_tree_index import immutable_histories

ROOT = Path(__file__).resolve().parent.parent
INDEX = "doctrine/readme_stability/reference-scope/index.jsonl"
LEGACY_DIRECTORY = INDEX.rsplit("/", 1)[0] + "/"
ADMISSIONS = "doctrine/readme_stability/reference-admissions/"
AUTHORITY = "docs/decisions/0139-approved-archive-reference-contracts.md"
MIGRATION_OWNER = "JULIA-STARTUP-READING.2.29"
OWNER = re.compile(r"[A-Z][A-Z0-9-]*(?:\.[0-9]+)+\Z")
FINGERPRINT = re.compile(r"[0-9a-f]{64}\Z")
PAGE_ROWS = 128
FILE_BYTES = 65536


def require(test, message):
    if not test:
        raise ValueError(message)


def canonical(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode() + b"\n"


def path(value):
    require(isinstance(value, str) and value and "\\" not in value
            and not any(c in value for c in "\0\t\r\n"),
            "invalid scope path")
    parsed = PurePosixPath(value)
    require(not parsed.is_absolute() and str(parsed) == value
            and not any(part in (".", "..", ".git") for part in parsed.parts), "unsafe scope path")
    return value


def strict_json(raw):
    def pairs(items):
        result = {}
        for key, value in items:
            require(key not in result, "duplicate scope JSON key")
            result[key] = value
        return result
    return json.loads(raw, object_pairs_hook=pairs,
                      parse_constant=lambda value: (_ for _ in ()).throw(ValueError("nonfinite scope JSON")))


def lines(raw):
    require(isinstance(raw, bytes) and len(raw) <= FILE_BYTES and raw.endswith(b"\n"), "scope file byte/newline bound")
    rows = raw.splitlines()
    require(rows and len(rows) <= 512, "scope file row bound")
    result = []
    for raw_line in rows:
        row = strict_json(raw_line)
        require(isinstance(row, dict) and canonical(row) == raw_line + b"\n", "noncanonical scope row")
        result.append(row)
    return result


def keys(row, expected):
    require(isinstance(row, dict) and set(row) == set(expected), "scope row schema mismatch")


def integer(value):
    return type(value) is int and value >= 0


def count_lines(raw):
    return raw.count(b"\n") + (1 if raw and not raw.endswith(b"\n") else 0)


def pattern(pattern_, value):
    # The same path-glob language as the routing checker, including zero-depth **/.
    expression = ""
    index = 0
    while index < len(pattern_):
        if pattern_.startswith("**/", index):
            expression += "(?:.*/)?"
            index += 3
        elif pattern_.startswith("**", index):
            expression += ".*"
            index += 2
        elif pattern_[index] == "*":
            expression += "[^/]*"
            index += 1
        elif pattern_[index] == "?":
            expression += "[^/]"
            index += 1
        else:
            expression += re.escape(pattern_[index])
            index += 1
    return re.fullmatch(expression, value) is not None


class Snapshot:
    def __init__(self):
        self.before = self.git("ls-files", "--stage", "-z")
        self.index = {}
        for row in self.before.split(b"\0"):
            if row:
                header, name = row.split(b"\t", 1)
                mode, blob, stage = header.decode().split()
                require(stage == "0", "unmerged scope input")
                self.index[name.decode()] = (mode, blob)
        self.staged = bool(self.git("diff", "--cached", "--name-only", "-z"))
        self.paths = set(self.index)
        if not self.staged:
            self.paths.update(self.git("ls-files", "--others", "--exclude-standard", "-z").decode().split("\0"))
            self.paths.discard("")
            self.paths = {p for p in self.paths if (ROOT / p).exists() or (ROOT / p).is_symlink()}
        self.base = self.git("rev-parse", "HEAD").decode().strip()
        self.batch = None
        self.cache = {}
        self.cached_bytes = 0
        self.owner_counts = None

    @staticmethod
    def git(*args, allow_missing=False):
        result = subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True)
        if allow_missing and result.returncode:
            return None
        require(result.returncode == 0, "scope Git read failed: " + result.stderr.decode(errors="replace"))
        return result.stdout

    def read(self, name):
        path(name)
        require(name in self.paths, "scope input is missing: " + name)
        cursor = ROOT
        for part in PurePosixPath(name).parts:
            cursor /= part
            require(not cursor.is_symlink(), "scope input is symbolic: " + name)
        if name in self.cache:
            return self.cache[name]
        if self.staged:
            mode, blob = self.index[name]
            require(mode in ("100644", "100755"), "scope input is not a regular tracked file")
            if self.batch is None:
                self.batch = subprocess.Popen(["git", "-C", str(ROOT), "cat-file", "--batch"],
                                              stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                              stderr=subprocess.PIPE)
            self.batch.stdin.write(blob.encode() + b"\n")
            self.batch.stdin.flush()
            header = self.batch.stdout.readline().decode().strip().split()
            require(len(header) == 3 and header[:2] == [blob, "blob"], "invalid scope blob response")
            remaining = int(header[2])
            chunks = []
            while remaining:
                chunk = self.batch.stdout.read(remaining)
                require(bool(chunk), "truncated scope blob")
                chunks.append(chunk)
                remaining -= len(chunk)
            require(self.batch.stdout.read(1) == b"\n", "invalid scope blob terminator")
            raw = b"".join(chunks)
        else:
            raw = (ROOT / name).read_bytes()
        if self.cached_bytes + len(raw) <= 32 * 1024 * 1024:
            self.cache[name] = raw
            self.cached_bytes += len(raw)
        return raw

    def head(self, name):
        path(name)
        return self.git("show", self.base + ":" + name, allow_missing=True)

    def head_paths(self, directory):
        raw = self.git("ls-tree", "-r", "--name-only", "-z", self.base, "--", directory)
        return raw.decode().split("\0")[:-1]

    def selected_owner(self):
        if self.staged:
            result = subprocess.run(["perl", "tools/check_task_verification_fields.pl", "--owner"],
                                    cwd=ROOT, capture_output=True)
            require(result.returncode == 0, "scope owner selection failed: " + result.stderr.decode(errors="replace"))
            return result.stdout.decode().strip()
        match = re.search(rb"^- active_work_unit: " + bytes([96]) + rb"([^" + bytes([96]) + rb"]+)",
                          self.read("MEMORY.md"), re.M)
        return match[1].decode() if match else None

    def owner_exists(self, owner):
        if self.owner_counts is None:
            immutable = immutable_histories(self.read, self.paths)
            self.owner_counts = Counter()
            for name in sorted(self.paths):
                if name.startswith("docs/tasks/") and name.endswith(".md") and name not in immutable:
                    self.owner_counts.update(re.findall(rb"^- ID: " + bytes([96]) + rb"([^" + bytes([96]) +
                                                       rb"\n]+)" + bytes([96]) + rb"\n",
                                                       self.read(name), re.M))
        return self.owner_counts[owner.encode()] == 1

    def finish(self):
        if self.batch:
            self.batch.stdin.close()
            self.batch.stdin = None
            extra, error = self.batch.communicate()
            require(self.batch.returncode == 0 and not extra,
                    "scope blob reader failed: " + error.decode(errors="replace"))
            self.batch = None
        require(self.git("ls-files", "--stage", "-z") == self.before,
                "index changed during maintained-reference verification")
        require(self.git("rev-parse", "HEAD").decode().strip() == self.base,
                "HEAD changed during maintained-reference verification")

    def abort(self):
        if self.batch:
            self.batch.kill()
            self.batch.communicate()
            self.batch = None


def surfaces(snapshot):
    rows = [strict_json(line) for line in snapshot.read("doctrine/readme_stability/routes.jsonl").splitlines()]
    result = {r["id"]: r for r in rows if r.get("type") == "surface" and r.get("control") == "scoped_reference"}
    require(result, "no maintained-reference scope is declared")
    for value in result.values():
        defaults = value["limits"]
        overrides = value.get("member_limits", {})
        require((set(defaults) == {"max_lines_per_file", "max_bytes_per_file"} and not overrides)
                or (not defaults and overrides), "maintained-reference per-file controls are incomplete")
        for name, bounds in overrides.items():
            require(name in value["members"] and not any(mark in name for mark in "*?")
                    and set(bounds) == {"max_lines", "max_bytes"},
                    "maintained-reference limits require an exact member path: " + name)
        for bounds in (defaults, *overrides.values()):
            require(all(type(x) is int and x > 0 for x in bounds.values()),
                    "maintained-reference bounds must be JSON integers")
    return result


def members(snapshot, declared):
    result = {}
    for role, surface in sorted(declared.items()):
        defaults = {key.removesuffix("_per_file"): value for key, value in surface["limits"].items()}
        overrides = surface.get("member_limits", {})
        selected = set()
        for glob in surface["members"]:
            matches = {name for name in snapshot.paths if pattern(glob, name)}
            require(matches, "scope member pattern has no input: " + glob)
            selected.update(matches)
        for name in sorted(selected):
            raw = snapshot.read(name)
            require(b"\0" not in raw, "maintained reference is not text: " + name)
            bounds = overrides.get(name, defaults)
            require(not bounds or (len(raw) <= bounds["max_bytes"] and count_lines(raw) <= bounds["max_lines"]),
                    "maintained reference exceeds per-file bound: " + name)
            result[role, name] = hashlib.sha256(raw).hexdigest()
    return result


def load_legacy(read):
    """Read the predecessor's accepted scope during the one-way migration."""
    root_rows = lines(read(INDEX))
    root = root_rows.pop(0)
    keys(root, ("type", "schema_version", "authority", "baseline_commit", "update_owner",
                "surfaces", "page_count", "member_count"))
    require(root["type"] == "reference_scope_index" and type(root["schema_version"]) is int
            and root["schema_version"] == 1 and root["authority"] == AUTHORITY, "scope index contract mismatch")
    require(isinstance(root["baseline_commit"], str) and isinstance(root["update_owner"], str)
            and re.fullmatch(r"[0-9a-f]{40}", root["baseline_commit"]) and OWNER.fullmatch(root["update_owner"]),
            "scope provenance mismatch")
    require(isinstance(root["surfaces"], list) and root["surfaces"]
            and all(isinstance(role, str) and re.fullmatch(r"[a-z][a-z0-9_]*", role)
                    for role in root["surfaces"]), "invalid scope surface set")
    require(all(integer(root[x]) for x in ("page_count", "member_count"))
            and root["page_count"] == len(root_rows) and root_rows, "scope index counts mismatch")
    entries, page_paths, ordinals = {}, [], Counter()
    for descriptor in root_rows:
        keys(descriptor, ("type", "surface", "path", "sha256", "bytes", "members"))
        role, name = descriptor["surface"], path(descriptor["path"])
        require(descriptor["type"] == "scope_page" and isinstance(role, str) and role in root["surfaces"]
                and name == f"doctrine/readme_stability/reference-scope/{role}-{ordinals[role]:03d}.jsonl",
                "scope page identity mismatch")
        ordinals[role] += 1
        require(name not in page_paths, "duplicate scope page")
        page_paths.append(name)
        raw = read(name)
        require(integer(descriptor["bytes"]) and integer(descriptor["members"])
                and len(raw) == descriptor["bytes"] and hashlib.sha256(raw).hexdigest() == descriptor["sha256"],
                "scope page digest/count mismatch")
        rows = lines(raw)
        header = rows.pop(0)
        keys(header, ("type", "schema_version", "surface", "member_count"))
        require(header == {"type": "reference_scope_page", "schema_version": 1, "surface": role,
                           "member_count": len(rows)} and type(header["schema_version"]) is int
                and integer(header["member_count"]) and 0 < len(rows) <= PAGE_ROWS
                and len(rows) == descriptor["members"], "scope page schema/count mismatch")
        for item in rows:
            keys(item, ("type", "path", "sha256", "bytes", "lines", "owner"))
            key = role, path(item["path"])
            require(item["type"] == "member" and key not in entries
                    and isinstance(item["sha256"], str) and re.fullmatch(r"[0-9a-f]{64}", item["sha256"])
                    and integer(item["bytes"]) and integer(item["lines"])
                    and isinstance(item["owner"], str) and OWNER.fullmatch(item["owner"]),
                    "scope member schema/identity mismatch")
            entries[key] = item
    require(root["member_count"] == len(entries) and root["surfaces"] == sorted(set(root["surfaces"])),
            "scope root member/surface count mismatch")
    require(list(entries) == sorted(entries), "scope members are not canonically ordered")
    return root, entries, page_paths


def admission_sources(read, paths):
    entries = {}
    files = sorted(name for name in paths if name.startswith(ADMISSIONS))
    require(files, "admission sources are empty")
    require(sum(not name.startswith(ADMISSIONS + "public_reference-") for name in files) < 512,
            "admission source count exceeds its bound")
    for name in files:
        shard = re.fullmatch(r"([a-z][a-z0-9_]*)-([0-9]{3}|[1-9][0-9]{3,})\.tsv", name[len(ADMISSIONS):])
        require(shard and (shard[1] == "public_reference" or len(shard[2]) == 3),
                "invalid reference admission source: " + name)
        role = shard[1]
        raw = read(name)
        require(len(raw) <= FILE_BYTES and raw.endswith(b"\n"), "admission source byte/newline bound: " + name)
        rows = raw[:-1].decode().split("\n")
        require(0 < len(rows) <= PAGE_ROWS, "admission source row bound: " + name)
        previous = ""
        for row in rows:
            fields = row.split("\t")
            require(len(fields) == 3, "admission source requires path, owner and fingerprint: " + name)
            member, owner, fingerprint = fields
            key = role, path(member)
            require(member > previous and key not in entries and OWNER.fullmatch(owner)
                    and FINGERPRINT.fullmatch(fingerprint), "invalid or duplicate admission: " + member)
            entries[key] = owner, fingerprint
            previous = member
    return entries, len(files)


def previous(snapshot):
    files = snapshot.head_paths(ADMISSIONS)
    if files:
        return admission_sources(snapshot.head, files)[0], False
    require(snapshot.selected_owner() == MIGRATION_OWNER and snapshot.head(INDEX) is not None,
            "reference admissions lack an accepted predecessor")
    _, entries, pages = load_legacy(snapshot.head)
    require(set(snapshot.head_paths(LEGACY_DIRECTORY)) == {*pages, INDEX},
            "unexpected predecessor scope store")
    return {key: (item["owner"], item["sha256"]) for key, item in entries.items()}, True


def verify(snapshot):
    require(not any(name.startswith(LEGACY_DIRECTORY) for name in snapshot.paths),
            "generated reference scope must be removed from Git")
    entries, source_count = admission_sources(snapshot.read, snapshot.paths)
    actual = members(snapshot, surfaces(snapshot))
    require(set(entries) == set(actual), "maintained reference is missing or unindexed")
    old, migration = previous(snapshot)
    require(not (set(old) - set(entries)), "scope retirement requires an explicit preservation migration")
    changed = [key for key in entries if entries[key] != old.get(key)]
    selected = snapshot.selected_owner() if changed or migration else None
    if migration:
        authority = snapshot.read(AUTHORITY).decode()
        require(len(re.findall(r"^- Status: accepted(?:[ ;].*)?$", authority, re.M)) == 1
                and f"- Scope migration owner: `{MIGRATION_OWNER}`" in authority.splitlines(),
                "reference scope migration lacks accepted authority")
    for key, (owner, fingerprint) in entries.items():
        require(fingerprint == actual[key], "stale maintained-reference scope: " + key[1])
        require(snapshot.owner_exists(owner), "scope member owner is not current and unique: " + key[1])
    for key in changed:
        owner, fingerprint = entries[key]
        require(owner == selected, "changed member has a foreign scope owner: " + key[1])
        require(key not in old or fingerprint != old[key][1],
                "unchanged reference provenance was reassigned: " + key[1])
    return len(entries), source_count


def proposals(snapshot, owner):
    require(OWNER.fullmatch(owner) and owner == snapshot.selected_owner() and snapshot.owner_exists(owner),
            "scope update requires its selected unique owning leaf")
    actual = members(snapshot, surfaces(snapshot))
    old, _ = previous(snapshot)
    require(not (set(old) - set(actual)), "scope retirement requires an explicit preservation migration")
    return [(role, member, owner, fingerprint) for (role, member), fingerprint in actual.items()
            if (role, member) not in old or fingerprint != old[role, member][1]]
