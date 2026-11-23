"""Independently review authored lexical inputs through real public probes.

The tools write only stdout. --pre-repair requires the bounded intake failures;
omit it after implementation. --perl checks the selected reference facade and
actual generated source lowerings, without claiming standalone execution.
"""
from __future__ import annotations

import argparse
import ast
import copy
import json
import re
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parents[1]
FIXTURE = "dart/test/fixtures/lexical_order_contract.json"
PROBE = "tools/probe_dart_lexical_order.dart"
ORIGINAL = (
    "f4ef92322181427a1b3cf068f93e18c5f0e1dad7:"
    "docs/knowledge/dart-helper-unicode-order-gap.md"
)
PRE_REPAIR_RED = {
    "cross_sorted", "cross_sorted_keys", "cross_sorted_values", "cross_less",
    "cross_greater", "reversed_mixed_sort", "maximum_scalar_sort", "duplicate_sort",
    "receiver_sorted", "receiver_sorted_keys", "receiver_sorted_values",
    "nested_sorted_values", "raw_boolean_free", "raw_boolean_receiver",
    "walk_paths", "map_paths_and_scope", "reduce_paths", "bang_paths_and_copy",
    "sort_copy_and_once",
    *(f"{direction}_str_{relation}" for direction in ("forward", "reverse", "receiver")
      for relation in ("gt", "ge", "lt", "le")),
}


def equal(left, right):
    if type(left) is not type(right):
        return False
    if isinstance(left, list):
        return len(left) == len(right) and all(equal(a, b) for a, b in zip(left, right))
    if isinstance(left, dict):
        return left.keys() == right.keys() and all(equal(v, right[k]) for k, v in left.items())
    return left == right


def typed(value):
    if isinstance(value, list):
        return ["array", [typed(item) for item in value]]
    if isinstance(value, dict):
        return ["harray", {key: typed(item) for key, item in value.items()}]
    return [{type(None): "null", bool: "boolean", int: "integer", float: "number",
             str: "string"}[type(value)], value]


def intake_values(fixture):
    low, high, maximum = "\ue000", "\U00010000", "\U0010ffff"
    assert low < high and low.encode("utf-16-be") > high.encode("utf-16-be")
    values = {row["id"]: copy.deepcopy(row["expected"]) for row in fixture["cases"]}
    values.update({
        "cross_sorted": [high, low], "cross_sorted_keys": [high, low],
        "cross_sorted_values": [2, 1], "cross_less": 0, "cross_greater": 1,
        "reversed_mixed_sort": ["a", high, low],
        "maximum_scalar_sort": [high, maximum, low, "\uffff"],
        "duplicate_sort": [high, high, low, low],
        "receiver_sorted": [high, low], "receiver_sorted_keys": [high, low],
        "receiver_sorted_values": [2, 1],
        "nested_sorted_values": [{"tag": "H"}, {"tag": "L"}],
        "raw_boolean_free": False, "raw_boolean_receiver": True,
        "reduce_paths": high + ";" + low + "/a;" + low + "/b;",
    })
    for direction in ("forward", "reverse", "receiver"):
        for relation in ("gt", "ge", "lt", "le"):
            values[f"{direction}_str_{relation}"] = int(
                (relation in ("gt", "ge")) != (direction == "reverse"))
    for name in ("walk_paths", "map_paths_and_scope", "bang_paths_and_copy"):
        values[name][0] = [high, low + "/a", low + "/b"]
    values["sort_copy_and_once"][0] = [high, low]
    return values


def original_inputs():
    source = subprocess.check_output(["git", "show", ORIGINAL], cwd=ROOT, text=True)
    code = source.split("<<'DART_UNICODE_ORDER'\n", 1)[1].split("\nDART_UNICODE_ORDER", 1)[0]
    literals = [node.args[0].value for node in ast.walk(ast.parse(code))
                if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute)
                and node.func.attr == "write_text" and node.args
                and isinstance(node.args[0], ast.Constant)
                and isinstance(node.args[0].value, str) and node.args[0].value.startswith("[[")]
    assert len(literals) == 1
    return json.loads(literals[0])


def run_dart(fixture=None):
    command = ["bash", "tools/run_dart_project_data.sh", "run", PROBE, "--check",
               FIXTURE if fixture is None else "-"]
    result = subprocess.run(command, cwd=ROOT, text=True, capture_output=True,
                            input=None if fixture is None else json.dumps(fixture), check=False)
    assert result.returncode in (0, 1), (result.returncode, result.stderr)
    assert result.stderr == "", result.stderr
    return result.returncode, json.loads(result.stdout)


def review(rows, fixture):
    cases = fixture["cases"]
    assert len(rows) == len(cases)
    red = set()
    for row, entry in zip(rows, cases):
        assert set(row) == {"id", "expression", "diagnostics", "native", "spec_json", "matches_contract"}, row
        assert row["id"] == entry["id"] and row["expression"] == entry["expression"]
        assert row["diagnostics"] == [], row
        assert equal(row["native"], row["spec_json"]), row
        matches = True
        for route in ("native", "spec_json"):
            observed = row[route]
            assert set(observed) == {"value", "typed", "matched", "cursor"}, observed
            assert observed["matched"] is fixture["carrier"]["matched"]
            assert type(observed["cursor"]) is int and observed["cursor"] == fixture["carrier"]["cursor"]
            assert equal(observed["typed"], typed(observed["value"])), observed
            matches &= equal(observed["value"], entry["expected"])
        assert row["matches_contract"] is matches, row
        if not matches:
            red.add(entry["id"])
    return red


def controls(fixture):
    healthy = copy.deepcopy(fixture)
    healthy["cases"] = [healthy["cases"][0]]
    status, rows = run_dart(healthy)
    assert status == 0 and not review(rows, healthy)
    changed_source = copy.deepcopy(healthy)
    changed_source["cases"][0]["expression"] = 'sorted(["b", "c"])'
    status, changed = run_dart(changed_source)
    assert status == 1 and review(changed, changed_source) == {"ascii_sorted"}
    assert equal(changed[0]["native"]["value"], ["b", "c"])
    changed_oracle = copy.deepcopy(healthy)
    changed_oracle["cases"][0]["expected"] = ["b", "a"]
    status, unchanged = run_dart(changed_oracle)
    assert status == 1 and review(unchanged, changed_oracle) == {"ascii_sorted"}
    assert equal(unchanged[0]["native"], rows[0]["native"])


def peer(fixture):
    result = subprocess.run(["bash", "tools/project_data_run.sh", "perl", "-Iperl",
                             "tools/probe_perl_lexical_order.pl", "--check", FIXTURE],
                            cwd=ROOT, text=True, capture_output=True, check=False)
    assert result.returncode == 0 and result.stderr == "", (result.returncode, result.stderr, result.stdout)
    rows = json.loads(result.stdout)
    cases = [entry for entry in fixture["cases"] if entry["peer"]]
    assert len(rows) == len(cases) == 43
    for row, entry in zip(rows, cases):
        assert set(row) == {"id", "expression", "value", "context_error", "lowering_present", "matches_value", "producer_output"}, row
        assert row["id"] == entry["id"] and row["expression"] == entry["expression"]
        assert row["context_error"] is None and row["lowering_present"] is True
        assert row["matches_value"] is True and equal(row["value"], entry["expected"]), row
        if entry.get("peer_warning"):
            assert entry["id"] == "maximum_scalar_sort"
            messages = []
            for line in row["producer_output"].splitlines():
                match = re.fullmatch(r"\[\d{4}-\d\d-\d\d \d\d:\d\d:\d\d\]\[NONE\]"
                                     r"\[SpecEntry.pm\]\[trace_decision:\d+\] (.*)", line)
                assert match, line
                messages.append(match[1])
            assert messages == [message for rule in ("user_function_definitions", "spec_file")
                                for message in (
                                    f"DECISION rule_handler_eval:{rule} => SKIPPED",
                                    "  Context: (LinkedSpec::SourceLocation) -E- decoded source 'input' is not strict Unicode text",
                                    "  Context: ")], messages
        else:
            assert row["producer_output"] == "", row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pre-repair", action="store_true")
    parser.add_argument("--perl", action="store_true")
    args = parser.parse_args()
    fixture = json.loads((ROOT / FIXTURE).read_text())
    assert fixture["schema"] == "authored-dart-lexical-order-contract-v1"
    assert len(fixture["cases"]) == 53
    assert len({row["id"] for row in fixture["cases"]}) == 53
    original = [row for row in fixture["cases"] if row["origin"] == "original8"]
    assert [[row["id"], row["expression"]] for row in original] == original_inputs()
    assert len(PRE_REPAIR_RED) == 31
    status, rows = run_dart()
    red = review(rows, fixture)
    assert red == (PRE_REPAIR_RED if args.pre_repair else set()), red
    assert status == (1 if red else 0), status
    if args.pre_repair:
        baseline = intake_values(fixture)
        for row in rows:
            assert equal(row["native"]["value"], baseline[row["id"]]), row
    controls(fixture)
    if args.perl:
        peer(fixture)
    print(f"lexical-contract-review: PASS53/native/actual SpecFile; {len(red)} RED/"
          f"{53-len(red)} controls; original8 exact; actual source/oracle REDs; "
          f"Perl43 values/source {'PASS (42 clean;1 diagnostic-qualified)' if args.perl else 'not selected'}")


if __name__ == "__main__":
    main()
