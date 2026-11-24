"""Audit private staged-API JSONL with independent compact UTF-8 accounting.

This is a diagnostic instrument, not an assertion that the current byte cap is
enforced. It asserts the observed overruns as RED controls and fitting cases as
GREEN controls. No runtime-reported byte size is used. Outputs stay ignored.
"""

import argparse
import json
from pathlib import Path


def encoded(value):
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode("utf-8")


def size(value):
    return len(encoded(value))


def occurrences(value, target):
    """Count separate serialized occurrences, including AST and sidecar copies."""
    if isinstance(value, dict):
        return int(value == target) + sum(occurrences(child, target) for child in value.values())
    if isinstance(value, list):
        return sum(occurrences(child, target) for child in value)
    return 0


def fits(diagnostics, maximum):
    return sum(map(size, diagnostics)) <= maximum


def check(directory, fixture_path, contract_path):
    fixture = json.loads(fixture_path.read_text())
    contract = json.loads(contract_path.read_text())
    cases = fixture["cases"]
    original = [(0, 1), (1, 1), (64, 1), (256, 1), (4096, 1), (64, 2), (4096, 2)]
    assert [(row["caller_bytes"], row["markers"]) for row in cases[:7]] == original
    assert len(cases) == 11 and len({row["id"] for row in cases}) == 11
    sentinel_keys = set(next(row for row in contract["diagnostics"]
                             if row["code"] == "staged_diagnostic_truncated")["required_context"])
    assert sentinel_keys == {"code", "phase", "job_id", "stage_chain", "maximum_bytes"}
    # Independent oracle controls: a byte is not a Unicode scalar, and a
    # container's punctuation is not part of its individual record charges.
    assert size("é") == 4 and size("é") > len(json.dumps("é", ensure_ascii=False))
    assert size([{}]) == 4 and size({}) == 2
    assert fits([{}], 2) and not fits([{}], 1)

    summaries = []
    observed = {}
    red_count = 0
    for host in ("perl", "rust", "dart", "julia", "lua-puc", "lua-luajit"):
        records = [json.loads(line) for line in (directory / f"{host}.jsonl").read_text().splitlines()]
        assert [record["id"] for record in records] == [row["id"] for row in cases], host
        assert all(record["backend"] == host.split("-")[0] for record in records)
        observed[host] = records
        full_bytes = 1674 if host == "perl" else 1671
        lineage_bytes = 376 if host == "perl" else 373
        expected_sizes = [None, [187], [188], [189], [full_bytes], [188, 187],
                          [full_bytes, full_bytes], [188], [188], None, [lineage_bytes]]
        for row, record, expected in zip(cases, records, expected_sizes):
            identifier = row["id"]
            if row["caller_bytes"] == 0:
                assert record["callbacks"] == 0 and record["requests"] == []
                assert "result" not in record
                if host == "perl":
                    assert "caller_ceilings max_diagnostic_bytes must be a positive integer" in record["native_error"]
                    assert "error" not in record
                else:
                    error = record["error"]
                    assert error["code"] == "staged_registry_snapshot_invalid"
                    assert error["phase"] == "prepare"
                    # The peers reject zero at different validation components.
                    assert error["snapshot_component"] in ("max_diagnostic_bytes", "caller_ceilings")
                summaries.append({"host": host, "id": identifier, "rejected_before_callback": True})
                continue
            assert record["callbacks"] == (2 if row["mode"] == "lineage" else row["markers"])
            assert [r["depth"] for r in record["requests"]] == (
                [1, 2] if row["mode"] == "lineage" else [1] * row["markers"])
            if row["failure_policy"] == "fail":
                assert "result" not in record
                error = record["error"]
                assert set(error) == sentinel_keys and error["maximum_bytes"] == 64
                assert error["code"] == "staged_diagnostic_truncated" and error["phase"] == "execute"
                assert error["stage_chain"] == [] and size(error) == 188
                assert not fits([error], 64)
                red_count += 1
                summaries.append({"host": host, "id": identifier, "thrown_record_bytes": size(error)})
                continue
            assert "error" not in record and "native_error" not in record
            result = record["result"]
            diagnostics = result["diagnostics"]
            sizes = list(map(size, diagnostics))
            assert sizes == expected, (host, identifier, sizes, expected)
            assert result["resources"]["remaining_diagnostic_bytes"] == max(
                0, row["caller_bytes"] - sum(sizes))
            failed = [sidecar for sidecar in result["sidecars"] if "diagnostic" in sidecar]
            assert [sidecar["diagnostic"] for sidecar in failed] == diagnostics
            copies = 3 if row["failure_policy"] == "diagnostic_node" else 2
            for diagnostic in diagnostics:
                assert occurrences(result, diagnostic) == copies
                if diagnostic["code"] == "staged_diagnostic_truncated":
                    assert set(diagnostic) == sentinel_keys
                    assert diagnostic["phase"] == "execute"
                    assert len(diagnostic["stage_chain"]) == int(row["mode"] == "lineage")
                else:
                    assert diagnostic["code"] == "staged_child_failed"
            expected_state = "failed_" + row["failure_policy"]
            assert all(sidecar["state"] == expected_state for sidecar in failed)
            if row["failure_policy"] == "diagnostic_node":
                assert result["ast"] == {"nodes": [{"kind": "staged_parse_diagnostic", "diagnostic": diagnostics[0]}]}
            else:
                assert result["ast"] == {"nodes": ["x"] * row["markers"]}
            entry_cap = row.get("entry_bytes", 4096)
            assert all(sidecar["effective"]["max_diagnostic_bytes"] == min(row["caller_bytes"], entry_cap)
                       for sidecar in failed)
            remaining = row["caller_bytes"]
            grants = []
            for diagnostic, byte_count in zip(diagnostics, sizes):
                grant = min(entry_cap, remaining)
                grants.append(grant)
                if diagnostic["code"] == "staged_diagnostic_truncated":
                    assert diagnostic["maximum_bytes"] == grant
                remaining = max(0, remaining - byte_count)
            overrun = any(count > grant for count, grant in zip(sizes, grants))
            expected_overrun = identifier in {
                "caller_1_markers_1", "caller_64_markers_1", "caller_64_markers_2",
                "entry_narrow_64", "diagnostic_node_64", "lineage_64"}
            assert overrun == expected_overrun
            if overrun:
                red_count += 1
            else:
                assert fits(diagnostics, row["caller_bytes"])
            summaries.append({"host": host, "id": identifier, "logical_record_bytes": sizes,
                              "effective_grants": grants, "record_copies": copies,
                              "diagnostic_occurrence_bytes": copies * sum(sizes),
                              "diagnostic_list_bytes": size(diagnostics), "overrun": overrun})
    # Same logical markers and callbacks agree on diagnostic data. The lineage
    # witness separately exposes Dart's deep marker-node charge (27 versus 1);
    # DART-STARTUP-READING.2.30 owns that difference, outside this byte audit.
    for host in ("rust", "julia", "lua-puc", "lua-luajit"):
        for actual, reference in zip(observed[host][1:], observed["dart"][1:]):
            if actual["id"] == "lineage_64":
                a, b = actual["result"], reference["result"]
                assert a["resources"]["remaining_result_nodes"] == 127
                assert b["resources"]["remaining_result_nodes"] == 101
                assert {k: v for k, v in a["resources"].items() if k != "remaining_result_nodes"} == {
                    k: v for k, v in b["resources"].items() if k != "remaining_result_nodes"}
                assert {k: v for k, v in a.items() if k != "resources"} == {
                    k: v for k, v in b.items() if k != "resources"}
            else:
                assert actual.get("result") == reference.get("result"), (host, actual["id"])
            assert actual.get("error") == reference.get("error")
    assert red_count == 42
    print(json.dumps({"observations": len(summaries), "byte_cap_red_controls": red_count,
                      "rows": summaries}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--fixture", type=Path, default=Path("tests/fixtures/staged_diagnostic_byte_cases.json"))
    parser.add_argument("--contract", type=Path, default=Path("capability_conformance/staged_ast_enrichment_contract.json"))
    options = parser.parse_args()
    check(options.directory, options.fixture, options.contract)
