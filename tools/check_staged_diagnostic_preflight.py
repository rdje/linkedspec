"""Check fatal-preflight hard-cap controls independently of native accounting."""
import argparse
import json
from pathlib import Path


def encoded(value):
    return json.dumps(
        value, ensure_ascii=False, sort_keys=True, separators=(",", ":")
    ).encode("utf-8")


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("output", type=Path)
parser.add_argument("--known-pre-repair", action="store_true")
parser.add_argument("--one-depth-output", type=Path)
args = parser.parse_args()
rows = [json.loads(line) for line in args.output.read_text().splitlines()]
assert len(rows) == 2 and [row["maximum"] for row in rows] == [64, 4096]
for row in rows:
    assert row["callbacks"] == 1 and "result" not in row
    assert row["error"]["phase"] == "execute"
small, large = rows
assert large["error"]["code"] == "staged_cycle"
assert len(encoded(large["error"])) <= large["maximum"]
if args.known_pre_repair:
    assert small["error"] == large["error"]
    assert len(encoded(small["error"])) > small["maximum"]
    print("PASS known pre-repair cap violation and fitting preflight control")
else:
    assert small["error"] == {
        "code": "staged_diagnostic_limit_exceeded", "phase": "execute"
    }, "tiny preflight must terminate with the bounded resource error"
    assert len(encoded(small["error"])) <= 128
    print("PASS terminal resource error and fitting preflight control")

if args.one_depth_output:
    one_depth = [
        json.loads(line) for line in args.one_depth_output.read_text().splitlines()
    ]
    assert [row["id"] for row in one_depth] == [
        "caller_64_markers_1", "diagnostic_node_64", "fail_64"
    ]
    for row in one_depth:
        assert row["callbacks"] == 1
        if args.known_pre_repair:
            record = row["error"] if "error" in row else row["result"]["diagnostics"][0]
            assert record["code"] == "staged_child_failed"
            assert len(encoded(record)) > 64
        else:
            assert "result" not in row
            assert row["error"] == {
                "code": "staged_diagnostic_limit_exceeded", "phase": "execute"
            }
            assert len(encoded(row["error"])) <= 128
    print("PASS three one-depth failure-policy controls in the selected mode")
