"""Review authored numeric expectations through the actual public probes.

No reports, fixtures, or snapshots are written. --pre-repair identifies the
bounded intake epoch; omit it after the runtime repair. --perl also rechecks
the original eleven and two qualified peer values/source lowerings.
"""
from __future__ import annotations

import argparse
import ast
import copy
import json
import math
from decimal import Decimal
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parents[1]
FIXTURE = "dart/test/fixtures/finite_numeric_boundary_contract.json"
PROBE = "tools/probe_dart_numeric_boundaries.dart"
ORIGINAL_SOURCE = (
    "0a9cfa1e7d85b4d37ef2a950b964a834692d3e48:"
    "docs/knowledge/dart-large-number-helper-corruption.md"
)
PRE_REPAIR_RED = {
    "large_positive_add", "large_negative_add", "large_positive_text",
    "large_negative_text", "int_add_boundary", "int_abs_boundary",
    "double_at_upper_bound", "double_above_upper_bound", "double_below_lower_bound",
    "subtract_below_signed64", "multiply_above_signed64", "multiply_min_by_negative_one",
    "floor_large_finite", "ceil_large_negative_finite", "round_large_finite",
    "modulo_max_integer", "modulo_min_integer", "modulo_min_negative_one",
    "modulo_large_finite", "modulo_large_negative_divisor", "sum_integer_overflow",
    "average_max_integers", "median_max_integers", "range_integer_overflow",
    "array_min_large_finite", "array_max_large_finite", "sum_large_finite",
    "average_large_finite", "median_large_finite",
    "clamp_large_finite", "scalar_min_large_finite", "scalar_max_large_negative_finite",
}


def run_dart(fixture=None):
    command = ["bash", "tools/run_dart_project_data.sh", "run", PROBE, "--check"]
    command.append(FIXTURE if fixture is None else "-")
    result = subprocess.run(
        command, cwd=ROOT, input=None if fixture is None else json.dumps(fixture),
        text=True, capture_output=True, check=False,
    )
    assert result.returncode in (0, 1), (command, result.returncode, result.stderr)
    assert result.stderr == "", result.stderr
    return result.returncode, json.loads(result.stdout)


def negative_zero(value):
    return type(value) is float and value == 0 and math.copysign(1, value) < 0


def kind(value):
    return {
        type(None): "null", bool: "boolean", int: "integer",
        float: "number", str: "string", list: "array", dict: "harray",
    }[type(value)]


def matches(observed, expected, carrier):
    assert set(observed) == {"value", "kind", "negative_zero", "matched", "cursor"}, observed
    value = observed["value"]
    assert observed["kind"] == kind(value), observed
    assert observed["negative_zero"] is negative_zero(value), observed
    assert observed["matched"] is carrier["matched"], observed
    assert observed["cursor"] == carrier["cursor"], observed
    return (
        kind(value) == expected["kind"] and value == expected["value"]
        and negative_zero(value) is expected.get("negative_zero", False)
    )


def review_rows(fixture, rows):
    assert len(rows) == len(fixture["cases"])
    failed = set()
    for entry, row in zip(fixture["cases"], rows):
        assert set(row) == {"id", "expression", "diagnostics", "native", "spec_json", "matches_contract"}, row
        assert (row["id"], row["expression"]) == (entry["id"], entry["expression"])
        assert row["diagnostics"] == [], row
        routes = [matches(row[name], entry["expected"], fixture["carrier"])
                  for name in ("native", "spec_json")]
        assert row["native"] == row["spec_json"], row
        correct = all(routes)
        assert row["matches_contract"] is correct, row
        if not correct:
            failed.add(entry["id"])
    return failed


def original_inputs():
    # Read the retained authored recipe, never execute its historical capture writer.
    try:
        source = subprocess.check_output(
            ["git", "show", ORIGINAL_SOURCE], cwd=ROOT, text=True,
        )
    except subprocess.CalledProcessError as error:
        raise AssertionError("original authored recipe unavailable; full Git history is required") from error
    code = source.split("<<'DART_NUMBER_BOUNDARY'\n", 1)[1].split("\nDART_NUMBER_BOUNDARY", 1)[0]
    literals = [
        node.args[0].value for node in ast.walk(ast.parse(code))
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute)
        and node.func.attr == "write_text" and node.args
        and isinstance(node.args[0], ast.Constant)
        and isinstance(node.args[0].value, str) and node.args[0].value.startswith("[[")
    ]
    assert len(literals) == 1
    return json.loads(literals[0])


def review_controls(fixture):
    control = copy.deepcopy(fixture)
    control["cases"] = [copy.deepcopy(fixture["cases"][0])]
    assert control["cases"][0]["expression"] == "42"
    assert control["cases"][0]["expected"] == {"kind": "integer", "value": 42}
    status, rows = run_dart(control)
    assert status == 0 and review_rows(control, rows) == set()
    for mode in ("source", "oracle"):
        mutant = copy.deepcopy(control)
        if mode == "source":
            mutant["cases"][0]["expression"] = "43"
        else:
            mutant["cases"][0]["expected"]["value"] = 43
        status, rows = run_dart(mutant)
        assert status == 1 and review_rows(mutant, rows) == {"small_literal"}, mode
        value = 43 if mode == "source" else 42
        assert all(rows[0][name]["value"] == value for name in ("native", "spec_json")), mode


def exact_number(value):
    assert type(value) in (int, float), value
    return Decimal.from_float(value) if type(value) is float else Decimal(value)


def review_perl(fixture):
    result = subprocess.run(
        ["bash", "tools/project_data_run.sh", "perl", "-Iperl",
         "tools/probe_perl_numeric_boundaries.pl", "--check", "--include-qualified", FIXTURE],
        cwd=ROOT, text=True, capture_output=True, check=False,
    )
    assert result.returncode == 0 and result.stderr == "", (result.returncode, result.stderr)
    rows = json.loads(result.stdout)
    entries = [entry for entry in fixture["cases"]
               if entry["origin"] in ("original11", "qualified_reference")]
    assert len(rows) == len(entries) == 13
    for entry, row in zip(entries, rows):
        assert (row["id"], row["expression"]) == (entry["id"], entry["expression"])
        assert row["lowering_present"] is True and row["matches_finite_value"] is True, row
        assert row["context_error"] is None and "error" not in row, row
        expected, actual = entry["expected"], row["value"]
        if expected["kind"] == "null":
            assert actual is None
        elif expected["kind"] == "string":
            assert type(actual) is str, row
            assert Decimal(actual) == Decimal(expected["value"]), row
        else:
            assert exact_number(actual) == exact_number(expected["value"]), row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pre-repair", action="store_true")
    parser.add_argument("--perl", action="store_true")
    args = parser.parse_args()
    fixture = json.loads((ROOT / FIXTURE).read_text())
    assert fixture["schema"] == "authored-dart-finite-numeric-contract-v1"
    assert fixture["carrier"] == {
        "prefix": "Top::\n -> Done { return(", "suffix": ") }\n\nDone:\n /x/\n",
        "input": "x", "matched": True, "cursor": 1,
    }
    entries = fixture["cases"]
    assert len(entries) == len({entry["id"] for entry in entries}) == 61
    original = [entry for entry in entries if entry["origin"] == "original11"]
    assert original == entries[:11]
    assert [[entry["id"], entry["expression"]] for entry in original] == original_inputs()
    qualified = [entry for entry in entries if entry["origin"] == "qualified_reference"]
    assert [(entry["id"], entry["expected"]["value"]) for entry in qualified] == [
        ("mixed_upper_equality_reference", 1), ("mixed_upper_less_reference", 0),
    ]
    for entry in entries:
        expected = entry["expected"]
        assert kind(expected["value"]) == expected["kind"], entry
        assert negative_zero(expected["value"]) is expected.get("negative_zero", False), entry
        if expected["kind"] == "integer":
            assert -(2**63) <= expected["value"] < 2**63, entry
        elif expected["kind"] == "number":
            assert math.isfinite(expected["value"]), entry
    status, rows = run_dart()
    failed = review_rows(fixture, rows)
    assert status == (1 if args.pre_repair else 0), status
    assert failed == (PRE_REPAIR_RED if args.pre_repair else set()), sorted(failed)
    review_controls(fixture)
    if args.perl:
        review_perl(fixture)
    print(f"numeric-contract-review: PASS61 ordered native/SpecFile cases; "
          f"{len(failed)} RED/{61-len(failed)} healthy; original11 preserved; "
          f"two actual input controls reject; qualified reference2 retained; "
          f"Perl11+2 {'PASS' if args.perl else 'not selected'}")


if __name__ == "__main__":
    main()
