"""Exercise maintained-reference admission and the generated-ledger migration."""
from hashlib import sha256
import importlib.util
import json
from pathlib import Path

from reference_scope import (
    ADMISSIONS, AUTHORITY, INDEX, LEGACY_DIRECTORY, MIGRATION_OWNER,
    canonical, proposals, verify,
)

OWNER = "REPAIR.1"
OTHER = "OTHER.1"
ROLE = "knowledge_cards"
FACT = "docs/knowledge/fact.md"
SOURCE = ADMISSIONS + ROLE + "-000.tsv"
PAGE = LEGACY_DIRECTORY + ROLE + "-000.jsonl"
ROUTES = "doctrine/readme_stability/routes.jsonl"


class Memory:
    def __init__(self, current, old, selected=OWNER):
        self.current = current
        self.old = old
        self.paths = set(current)
        self.selected = selected

    def read(self, path):
        return self.current[path]

    def head(self, path):
        return self.old.get(path)

    def head_paths(self, directory):
        return [path for path in self.old if path.startswith(directory)]

    def selected_owner(self):
        return self.selected

    def owner_exists(self, owner):
        return owner in (OWNER, OTHER, MIGRATION_OWNER)


def rejected(snapshot, reason):
    try:
        verify(snapshot)
    except ValueError as error:
        assert reason in str(error), (reason, error)
    else:
        raise AssertionError("accepted invalid scope: " + reason)


def row(member, owner, content):
    return f"{member}\t{owner}\t{sha256(content).hexdigest()}\n".encode()


def legacy(content):
    page = canonical({"type": "reference_scope_page", "schema_version": 1,
                      "surface": ROLE, "member_count": 1}) + canonical({
        "type": "member", "path": FACT, "sha256": sha256(content).hexdigest(),
        "bytes": len(content), "lines": 1, "owner": OTHER,
    })
    index = canonical({
        "type": "reference_scope_index", "schema_version": 1, "authority": AUTHORITY,
        "baseline_commit": "a" * 40, "update_owner": OTHER,
        "surfaces": [ROLE], "page_count": 1, "member_count": 1,
    }) + canonical({
        "type": "scope_page", "surface": ROLE, "path": PAGE, "sha256": sha256(page).hexdigest(),
        "bytes": len(page), "members": 1,
    })
    return {INDEX: index, PAGE: page}


def mdbook_size_controls(files):
    root = Path(__file__).resolve().parents[1]
    registry = [json.loads(line) for line in (root / ROUTES).read_bytes().splitlines()]
    public = next(item for item in registry if item.get("id") == "public_reference")
    diagnostics = next(item for item in registry if item.get("id") == "diagnostics")
    route = next(item for item in registry if item.get("id") == "policy.author.016")
    chapter = route["marker"]
    assert route["target_surface"] == "public_reference"
    assert diagnostics["members"] == ["TOOLBOX.md"]

    small = b"text\n"
    source = ADMISSIONS + "public_reference-000.tsv"
    guide = "USER_GUIDE.md"
    oversized = (b"x" * 104 + b"\n") * 5001
    public_files = {name: small for name in public["member_limits"]}
    public_files.update({"docs/linkedspec-book/src/SUMMARY.md": small, chapter: oversized})

    def admission(contents):
        return b"".join(row(name, OWNER, body) for name, body in sorted(contents.items()))

    candidate = files | public_files | {ROUTES: files[ROUTES] + canonical(public),
                                        source: admission(public_files)}
    member_count = len(public_files) + 1
    assert verify(Memory(candidate, candidate)) == (member_count, 2)
    rejected(Memory(candidate | {chapter: oversized + b"\n"}, candidate), "stale maintained-reference")
    for over_limit in (b"x\n" * 5001, b"x" * 524289):
        changed_guide = public_files | {guide: over_limit}
        rejected(Memory(candidate | changed_guide | {source: admission(changed_guide)}, candidate),
                 "maintained reference exceeds per-file bound: " + guide)

    with_pages = candidate.copy()
    for index in range(1000, 1512):
        new_chapter = f"docs/linkedspec-book/src/appendix/fixture-{index}.md"
        with_pages[new_chapter] = small
        with_pages[ADMISSIONS + f"public_reference-{index}.tsv"] = row(new_chapter, OWNER, small)
    assert verify(Memory(with_pages, candidate)) == (member_count + 512, 514)


def historical_source_controls():
    root = Path(__file__).resolve().parents[1]
    spec = importlib.util.spec_from_file_location(
        "reference_scope_objectives", root / "tests/language-readiness/verify_objectives.py")
    audit = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(audit)
    factory = audit.owned_factory_source_stage()
    hosted = audit.owned_hosted_ci_doctrine_stage()
    for name in hosted.SOURCES:
        assert hosted.read_before(name) == audit.git("show", f"7abcb59f9:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_hosted_ci_doctrine_stage)) == 4
    artifact = audit.owned_bare_edge_artifact_stage()
    for name in artifact.SOURCES:
        assert artifact.read_before(name) == audit.git("show", f"7186055aa^:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_bare_edge_artifact_stage)) == 8
    task_index = audit.owned_hosted_task_index_stage()
    for name in task_index.SOURCES:
        assert task_index.read_before(name) == audit.git("show", f"cd28087bd:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_hosted_task_index_stage)) == 4
    narrative = audit.owned_hosted_task_narrative_stage()
    for name in narrative.SOURCES:
        assert narrative.read_before(name) == audit.git("show", f"5f37d0821:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_hosted_task_narrative_stage)) == 4
    root_entry_fixture = audit.owned_perl_root_entry_fixture_stage()
    for name in root_entry_fixture.SOURCES:
        assert root_entry_fixture.read_before(name) == audit.git("show", f"259b61521:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_perl_root_entry_fixture_stage)) == 4
    phase0_entry_fixture = audit.owned_phase0_entry_fixture_stage()
    for name in phase0_entry_fixture.SOURCES:
        assert phase0_entry_fixture.read_before(name) == audit.git("show", f"400a1f97e:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_phase0_entry_fixture_stage)) == 4
    strict_ci = audit.owned_lispish_strict_ci_stage()
    for name in strict_ci.SOURCES:
        assert strict_ci.read_before(name) == audit.git("show", f"400a1f97e:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_lispish_strict_ci_stage)) == 8
    string_fixture = audit.owned_perl_string_fixture_stage()
    for name in string_fixture.SOURCES:
        assert string_fixture.read_before(name) == audit.git("show", f"845ff51da:{name}")
    assert len(audit.falsify_current_source_stage(audit.owned_perl_string_fixture_stage)) == 4
    gap_directive_fixture = audit.owned_perl_gap_directive_fixture_stage()
    for name in gap_directive_fixture.SOURCES:
        assert gap_directive_fixture.read_before(name) == audit.git("show", f"b821596e5:{name}")
        assert factory.read_before(name) == gap_directive_fixture.read_before(name)
    assert len(audit.falsify_current_source_stage(audit.owned_perl_gap_directive_fixture_stage)) == 4
    task_store = audit.owned_unbounded_task_store_stage(task_index.read_before)
    for name in task_store.SOURCES:
        assert task_store.read_before(name) == audit.git("show", f"6900504ff:{name}")
    assert len(audit.falsify_current_source_stage(
        audit.owned_unbounded_task_store_stage, task_index.read_before)) == 16
    mdbook = audit.owned_mdbook_reference_scope_stage(task_store.read_before)
    for name in mdbook.SOURCES:
        assert mdbook.read_before(name) == audit.git("show", f"ce6c65b3a:{name}")
    assert len(audit.falsify_current_source_stage(
        audit.owned_mdbook_reference_scope_stage, task_store.read_before)) == 8
    compiler = "perl/LinkedSpec/Compiler.pm"
    before = audit.git("show", f"487f2c868^:{compiler}")
    assert factory.read_before(compiler) == before
    current = audit.read_relative(compiler)
    for candidate in (before, current + b"\n"):
        try:
            audit.perl_entry_compiler_predecessor(
                lambda path: candidate if path == compiler else audit.read_relative(path))
        except ValueError as error:
            assert str(error) == "unreviewed Perl entry compiler successor: " + compiler
        else:
            raise AssertionError("admitted changed Perl entry compiler source")
    scope = factory.reference_scope_migration
    for name in scope.SOURCES:
        assert scope.read_before(name) == audit.git("show", f"cee27d9f7:{name}")
        altered = scope.read(name) + b"\n"
        try:
            audit.owned_reference_scope_migration_stage(
                lambda path: altered if path == name else audit.read_relative(path))
        except ValueError as error:
            assert str(error) == "unreviewed artifact CI source: " + name
        else:
            raise AssertionError("admitted changed historical source: " + name)
    assert len(audit.falsify_owned_factory_source()) == 6
    audit.ram_ci_inverse()
    for compiler, parent in (("dart/lib/src/compiler/compiled_spec.dart", "0e87d8c0e"),
                             ("julia/src/compiler/CompiledSpec.jl", "6ee2dc735")):
        old = factory.read_before(compiler)
        assert old == audit.git("show", f"{parent}:{compiler}")
        for changed in (old, audit.read_relative(compiler) + b"\n"):
            try:
                audit.named_selector_predecessor(
                    lambda path: changed if path == compiler else audit.read_relative(path))
            except ValueError as error:
                assert str(error) == "unreviewed named selector successor: " + compiler
            else:
                raise AssertionError("Named selector successor corruption admitted")


def main():
    content = b"original\n"
    files = {
        ROUTES: canonical({"type": "surface", "id": ROLE, "control": "scoped_reference",
                           "members": ["docs/knowledge/*.md"],
                           "limits": {"max_bytes_per_file": 65536, "max_lines_per_file": 512}}),
        AUTHORITY: (f"- Status: accepted\n- Scope migration owner: `{MIGRATION_OWNER}`\n").encode(),
        FACT: content,
        SOURCE: row(FACT, OTHER, content),
    }
    old = legacy(content)
    assert verify(Memory(files, old, MIGRATION_OWNER)) == (1, 1)
    assert verify(Memory(files, files)) == (1, 1)
    assert proposals(Memory(files, files), OWNER) == []
    rejected(Memory(files, old), "lack an accepted predecessor")
    rejected(Memory(files | {AUTHORITY: b"- Status: proposed\n"}, old, MIGRATION_OWNER),
             "migration lacks accepted authority")
    rejected(Memory(files, old | {PAGE: old[PAGE] + b"corruption"}, MIGRATION_OWNER), "page digest/count")
    rejected(Memory(files | {SOURCE: row(FACT, MIGRATION_OWNER, content)}, old, MIGRATION_OWNER),
             "unchanged reference provenance was reassigned")

    new_file = "docs/knowledge/new.md"
    changed = b"updated\n"
    new_content = b"new\n"
    candidate = files | {FACT: changed, new_file: new_content}
    rejected(Memory(candidate, files), "missing or unindexed")
    assert proposals(Memory(candidate, files), OWNER) == [
        (ROLE, FACT, OWNER, sha256(changed).hexdigest()),
        (ROLE, new_file, OWNER, sha256(new_content).hexdigest()),
    ]
    admitted = row(FACT, OWNER, changed) + row(new_file, OWNER, new_content)
    assert verify(Memory(candidate | {SOURCE: admitted}, files)) == (2, 1)
    rejected(Memory(files | {FACT: changed}, files), "stale maintained-reference")
    rejected(Memory(candidate | {SOURCE: admitted}, files, OTHER), "foreign scope owner")
    rejected(Memory(files | {SOURCE: row(FACT, OWNER, content)}, files), "unchanged reference provenance")
    rejected(Memory(files | {SOURCE: row(FACT, "MISSING.1", content)}, files), "not current and unique")

    retired = {name: data for name, data in candidate.items() if name != FACT}
    retired[SOURCE] = row(new_file, OWNER, new_content)
    rejected(Memory(retired, files), "retirement requires")
    rejected(Memory(files | {PAGE: old[PAGE]}, files), "generated reference scope")
    rejected(Memory(files | {SOURCE: files[SOURCE] * 2}, files), "invalid or duplicate admission")
    rejected(Memory(files | {SOURCE: b"foreign\n"}, files), "requires path, owner and fingerprint")
    rejected(Memory(files | {SOURCE: row("docs/knowledge/../fact.md", OTHER, content)}, files), "unsafe scope path")
    rejected(Memory(files | {SOURCE: files[SOURCE] * 129}, files), "admission source row bound")
    large = b"x\n" * 513
    rejected(Memory(files | {FACT: large, SOURCE: row(FACT, OWNER, large)}, files), "per-file bound")
    mdbook_size_controls(files)
    historical_source_controls()
    print("reference-scope controls: PASS migration, stable provenance, owners, limits and mdBook growth")


if __name__ == "__main__":
    main()
