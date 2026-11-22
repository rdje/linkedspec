"""Compare the authored Dart route probe with literal and neutral byte oracles.

known-defects is diagnostic inventory, not repair admission. After implementation,
repaired requires every observed production route to agree with the same oracles.
"""
import argparse
import hashlib
import json
from pathlib import Path

from check_mcp_semantic_transport_contract import canonical_bytes

ROOT = Path(__file__).resolve().parents[1]
LOW, HIGH = chr(0xE000), chr(0x10000)
VALUES = {
    "ascii": {"z": 1, "a": 2},
    "bmp": {LOW: 1, chr(0xD7FF): 2},
    "supplementary": {chr(0x10001): 2, HIGH: 1},
    "cross": {LOW: 1, HIGH: 2},
    "nested": {"outer": [{HIGH: 2, LOW: 1}, {"z": 3, "a": 4}]},
    "normalization": {"é": "composed", "e\u0301": "decomposed"},
}
TEXTS = {
    "ascii": '{"a":2,"z":1}',
    "bmp": '{"' + chr(0xD7FF) + '":2,"' + LOW + '":1}',
    "supplementary": '{"' + HIGH + '":1,"' + chr(0x10001) + '":2}',
    "cross": '{"' + LOW + '":1,"' + HIGH + '":2}',
    "nested": '{"outer":[{"' + LOW + '":1,"' + HIGH + '":2},{"a":4,"z":3}]}',
    "normalization": '{"e\u0301":"decomposed","é":"composed"}',
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def same_value(left, right):
    return canonical_bytes(left) == canonical_bytes(right)


def verify(input_path, expected_state):
    require(not input_path.is_absolute() and ".." not in input_path.parts,
            "input must be repository-relative")
    source = (ROOT / input_path).resolve(strict=True)
    require(source.is_relative_to(ROOT), "input escapes repository storage")
    for name, value in VALUES.items():
        require(canonical_bytes(value) == TEXTS[name].encode(), name + " literal oracle")
    require(TEXTS["cross"].encode() ==
            b'{"\xee\x80\x80":1,"\xf0\x90\x80\x80":2}', "explicit UTF-8 scalar order")
    rows = [json.loads(line) for line in source.read_text(encoding="utf-8").splitlines()]
    require(not source.with_suffix(".stderr").read_bytes(), "probe stderr is not empty")
    indexed = {(row["route"], row["case"]): row for row in rows}
    require(len(rows) == len(indexed) == 28, "route count or identity drift")
    routes = ("helper", "primary_cli", "injected_dispatch", "injected_wire", "corpus_diagnostic")
    mismatches = {route: [] for route in routes}
    native_row = indexed["native_payload", "unicode_values"]
    native = native_row["payload"]
    logical_name = "graph-é-e\u0301-" + LOW + "-" + HIGH + ".spec"
    require(native_row["logical_name"] == logical_name, "native source identity")
    require(bytes(native_row["source_utf8"]) ==
            (ROOT / "capability_conformance/semantic_introspection/graph.spec").read_bytes(),
            "native source bytes")
    require(logical_name in json.dumps(native, ensure_ascii=False), "native Unicode values absent")

    def response_matches(response, name, native_route=False):
        result = response["result"]
        require(result["isError"] is False, "unexpected MCP tool error")
        payload = result["structuredContent"]
        text = result["content"][0]["text"]
        require(same_value(json.loads(text), payload), "text/structured values diverge")
        if native_route:
            require(same_value(payload, native), "native payload changed")
        else:
            require(same_value(payload["diagnostics"][0]["fields"],
                               {"reason": "operation_combination", **VALUES[name]}),
                    "injected fields changed")
        return text.encode() == canonical_bytes(payload)

    for name, value in VALUES.items():
        row = indexed["helper", name]
        require(same_value(row["value"], value) and same_value(json.loads(row["text"]), value),
                name + " helper values")
        if row["text"].encode() != TEXTS[name].encode():
            mismatches["helper"].append(name)
        row = indexed["primary_cli", name]
        require(row["exit_code"] == 0 and row["stderr_bytes"] == [], name + " CLI failure")
        actual = bytes(row["stdout_bytes"])
        require(actual.endswith(b"\n") and same_value(json.loads(actual), value), name + " CLI values")
        if actual != TEXTS[name].encode() + b"\n":
            mismatches["primary_cli"].append(name)
        if not response_matches(indexed["injected_dispatch", name]["response"], name):
            mismatches["injected_dispatch"].append(name)

    for route, names in (("injected", list(VALUES)), ("native", ["unicode_values"])):
        for name in names:
            row = indexed[route + "_wire", name]
            require(row["log_bytes"] == [] and row["output_closed"] is False and
                    row["log_closed"] is False and row["handles_after_eof"] == 0,
                    name + " wire ownership/EOF")
            lines = bytes(row["bytes"]).splitlines(keepends=True)
            require(len(lines) == 2, name + " repeated wire response count")
            correct = True
            for request_id, line in zip((71, 72), lines):
                response = json.loads(line)
                require(response["id"] == request_id and line.endswith(b"\n"),
                        name + " wire id/LF")
                text_correct = response_matches(response, name, route == "native")
                correct &= text_correct and line == canonical_bytes(response) + b"\n"
            if route == "injected" and not correct:
                mismatches["injected_wire"].append(name)
            if route == "native":
                require(correct, "native Unicode-value wire identity")
    require(response_matches(indexed["native_dispatch", "unicode_values"]["response"],
                             "unicode_values", True), "native decoded identity")
    row = indexed["corpus_diagnostic", "unicode_diagnostic"]
    require(same_value(row["actual_value"], VALUES["nested"]) and
            same_value(row["actual_output"], [VALUES["nested"]]), "corpus runtime values")
    require("expected (reference, wrapped): [0]" in row["failure"], "corpus setup drift")
    rendered = row["failure"].split("actual   (engine.execute)    : ", 1)[1]
    require(same_value(json.loads(rendered), row["actual_output"]), "corpus rendered values")
    if rendered.encode() != canonical_bytes(row["actual_output"]):
        mismatches["corpus_diagnostic"].append("unicode_diagnostic")
    expected = {route: [] for route in routes}
    if expected_state == "known-defects":
        expected.update({route: ["cross", "nested"] for route in routes[:-1]})
        expected["corpus_diagnostic"] = ["unicode_diagnostic"]
    require(mismatches == expected, "unexpected mismatches: " + json.dumps(mismatches))
    return {
        "state": expected_state,
        "rows": len(rows),
        "mismatches": mismatches,
        "expected_sha256": {name: hashlib.sha256(text.encode()).hexdigest()
                            for name, text in TEXTS.items()},
        "limits": "Native Unicode values pass; native-produced Unicode keys are unproven. "
                  "The corpus value mismatch is intentional setup; only formatting order is judged.",
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path)
    parser.add_argument("--expect", choices=("known-defects", "repaired"), default="known-defects")
    args = parser.parse_args()
    try:
        print(json.dumps(verify(args.input, args.expect), ensure_ascii=True))
    except (OSError, ValueError, KeyError, TypeError, IndexError) as error:
        parser.exit(1, "canonical-unicode: FAIL: " + str(error) + "\n")
