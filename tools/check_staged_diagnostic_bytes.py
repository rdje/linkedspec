"""Check staged diagnostic hard caps with independent compact UTF-8 accounting.

The default checks ADR0143 on the fixed original11 population across six runtimes.
--known-pre-repair checks captured historical overruns with the unchanged old
oracle. Neither mode claims fresh production-carrier or whole-response bounds.
No runtime-reported byte size is trusted. Outputs stay ignored.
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
    """Check the fixed original11 population against ADR0143 on six runtimes."""
    fixture = json.loads(fixture_path.read_text())
    contract = json.loads(contract_path.read_text())
    cases = fixture["cases"]
    original = [(0, 1), (1, 1), (64, 1), (256, 1), (4096, 1), (64, 2), (4096, 2)]
    assert [(row["caller_bytes"], row["markers"]) for row in cases[:7]] == original, "original seven inputs"
    assert len(cases) == 11 and len({row["id"] for row in cases}) == 11, "original eleven inputs"
    contexts = {row["code"]: row["required_context"] for row in contract["diagnostics"]}
    fallback_keys = {"code", "phase", "stage_chain", "job_id", "maximum_bytes"}
    assert set(contexts["staged_diagnostic_truncated"]) == fallback_keys, "fallback vocabulary"
    assert contexts["staged_diagnostic_limit_exceeded"] == ["code", "phase"], "terminal vocabulary"
    policy = contract["policy"]["diagnostic_bytes"]
    terminal = {"code": "staged_diagnostic_limit_exceeded", "phase": "execute"}
    assert policy["terminal_record"] == terminal, "terminal policy"
    assert policy["terminal_transport_max_bytes"] == 128 and size(terminal) == 61, "terminal transport policy"
    assert policy["remeasure_fallback"] is True and policy["terminal_charged"] is False, "fallback policy"
    assert policy["terminal_overrides_failure_policy"] is True, "terminal failure policy"
    assert policy["publish_partial_outcome"] is False, "atomic outcome policy"
    assert size("é") == 4 and size("é") > len(json.dumps("é", ensure_ascii=False))
    assert size([{}]) == 4 and size({}) == 2 and fits([{}], 2) and not fits([{}], 1)
    registry_entry = next(entry for entry in contract["resolution_snapshot"]["entries"]
                          if entry["resolved_spec_id"] == "registry:expr-v2")
    registry_cap = registry_entry["ceilings"]["max_diagnostic_bytes"]
    summaries, observed = [], {}
    terminals = rejections = fitting = 0
    for host in ("perl", "rust", "dart", "julia", "lua-puc", "lua-luajit"):
        records = [json.loads(line) for line in (directory / f"{host}.jsonl").read_text().splitlines()]
        assert [record["id"] for record in records] == [row["id"] for row in cases], "ordered observation identities"
        assert all(record["backend"] == host.split("-")[0] for record in records), "backend identities"
        observed[host] = records
        for row, record in zip(cases, records):
            identifier, maximum = row["id"], row["caller_bytes"]
            if maximum == 0:
                assert record["callbacks"] == 0 and record["requests"] == [], "zero grant invokes no callback"
                assert "result" not in record, "zero grant publishes no outcome"
                if host == "perl":
                    assert "caller_ceilings max_diagnostic_bytes must be a positive integer" in record["native_error"]
                    assert "error" not in record
                else:
                    error = record["error"]
                    assert error["code"] == "staged_registry_snapshot_invalid" and error["phase"] == "prepare"
                    assert error["snapshot_component"] in ("max_diagnostic_bytes", "caller_ceilings")
                rejections += 1
                summaries.append({"host": host, "id": identifier, "rejected_before_callback": True})
                continue
            entry_cap = row.get("entry_bytes", registry_cap)
            effective = min(maximum, entry_cap)
            # This instrument deliberately keeps the frozen original11 population.
            # Exact189/short188, Unicode and later-zero controls live in native tests.
            terminal_expected = effective < 256
            callbacks = 2 if row["mode"] == "lineage" else (1 if terminal_expected else row["markers"])
            assert record["callbacks"] == callbacks, "callback count"
            depths = [1, 2] if row["mode"] == "lineage" else [1] * callbacks
            assert [request["depth"] for request in record["requests"]] == depths, "request depth"
            if terminal_expected:
                assert "result" not in record, "terminal publishes no partial outcome"
                assert record.get("error") == terminal, "exact terminal record"
                assert "native_error" not in record, "terminal native record"
                assert size(record["error"]) <= policy["terminal_transport_max_bytes"], "terminal transport cap"
                terminals += 1
                summaries.append({"host": host, "id": identifier, "terminal_record_bytes": size(record["error"])})
                continue
            assert "error" not in record and "native_error" not in record, "fitting invocation succeeds"
            result = record["result"]
            diagnostics = result["diagnostics"]
            assert len(diagnostics) == row["markers"], "diagnostic count"
            remaining, sizes, grants = maximum, [], []
            expected_code = "staged_diagnostic_truncated" if maximum == 256 else "staged_child_failed"
            expected_bytes = 189 if maximum == 256 else (1674 if host == "perl" else 1671)
            for diagnostic in diagnostics:
                grant = min(entry_cap, remaining)
                if expected_code == "staged_diagnostic_truncated":
                    assert set(diagnostic) == fallback_keys, "complete fallback context"
                    assert diagnostic["maximum_bytes"] == grant, "fallback allowance"
                assert diagnostic["code"] == expected_code and diagnostic["phase"] == "execute", "fitting diagnostic code"
                count = size(diagnostic)
                assert count <= grant, "diagnostic byte grant"
                assert count == expected_bytes, "fitting diagnostic bytes"
                sizes.append(count)
                grants.append(grant)
                remaining -= count
            assert result["resources"]["remaining_diagnostic_bytes"] == remaining, "exact remaining diagnostic bytes"
            failed = [sidecar for sidecar in result["sidecars"] if "diagnostic" in sidecar]
            assert [sidecar["diagnostic"] for sidecar in failed] == diagnostics, "diagnostic sidecar copies"
            assert all(sidecar["effective"]["max_diagnostic_bytes"] == effective for sidecar in failed), "effective diagnostic allowance"
            assert all(sidecar["state"] == "failed_" + row["failure_policy"] for sidecar in failed), "failure policy settlement"
            copies = 3 if row["failure_policy"] == "diagnostic_node" else 2
            assert all(occurrences(result, diagnostic) == copies for diagnostic in diagnostics), "uncharged presentation copies"
            if row["failure_policy"] == "diagnostic_node":
                expected_ast = {"nodes": [{"kind": "staged_parse_diagnostic", "diagnostic": diagnostics[0]}]}
            else:
                expected_ast = {"nodes": ["x"] * row["markers"]}
            assert result["ast"] == expected_ast, "parent settlement"
            fitting += 1
            summaries.append({"host": host, "id": identifier, "logical_record_bytes": sizes,
                              "effective_grants": grants, "remaining_diagnostic_bytes": remaining,
                              "record_copies": copies})
    # The fitting flat cases agree completely on the logical-marker hosts.
    # The old lineage node-charge difference is not retested or hidden by this
    # target cohort: its tiny grant now terminates before publishing an outcome.
    for host in ("rust", "julia", "lua-puc", "lua-luajit"):
        for actual, reference in zip(observed[host][1:], observed["dart"][1:]):
            assert actual.get("result") == reference.get("result"), (host, actual["id"], "fitting agreement")
            assert actual.get("error") == reference.get("error"), (host, actual["id"], "terminal agreement")
    assert (terminals, rejections, fitting) == (42, 6, 18), "complete original11 target population"
    print(json.dumps({"observations": len(summaries), "terminal_records": terminals,
                      "initial_rejections": rejections, "fitting_outcomes": fitting,
                      "rows": summaries}, ensure_ascii=False, indent=2))


def check_known_pre_repair(directory, fixture_path, contract_path):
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
    parser.add_argument("--known-pre-repair", action="store_true",
                        help="check captured historical overruns; requires pre-repair producer outputs")
    options = parser.parse_args()
    checker = check_known_pre_repair if options.known_pre_repair else check
    checker(options.directory, options.fixture, options.contract)
