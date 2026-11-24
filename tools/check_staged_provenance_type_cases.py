"""Check authored schema cases against the neutral oracle and original inputs.

The historical authored Dart probe is extracted unchanged into ignored local
storage. Its current execution observes the real private API, not a replacement
materializer. --known-pre-repair accepts exactly the six named historical
mismatches for a RED control; ordinary verification permits none.
"""

import argparse
import json
from pathlib import Path
import re
import subprocess

from check_staged_ast_enrichment_contract import materialize_provenance

ROOT = Path(__file__).resolve().parent.parent
CAPTURE = "cc88321c85e358013515e3c7482f6c37628c056a"
CARD = "docs/knowledge/dart-staged-provenance-type-validation-gap.md"
PROBE = ROOT / ".linkedspec-data/dart-staged-provenance-types/original17.dart"
FIXTURE = ROOT / "tests/fixtures/staged_provenance_type_cases.json"
ORIGINAL_IDS = [
    "valid_direct", "valid_derived", "null_provenance", "numeric_provenance",
    "object_provenance", "null_source_without_alias", "null_source_with_alias",
    "numeric_source_with_alias", "derived_null_provenance", "empty_provenance",
    "missing_provenance", "extra_key", "string_start", "unknown_source",
    "reversed_span", "empty_derived", "literal_placeholders",
]
KNOWN = {"null_provenance", "numeric_provenance", "object_provenance",
         "null_source_with_alias", "numeric_source_with_alias", "derived_null_provenance"}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepare", action="store_true")
    parser.add_argument("--original-output", type=Path)
    parser.add_argument("--known-pre-repair", action="store_true")
    args = parser.parse_args()
    fixture = json.loads(FIXTURE.read_text())
    cases = fixture["cases"]
    assert fixture["origin"] == "dart127:provenance"
    assert fixture["original_count"] == 17 and len(cases) == 26
    assert [row["id"] for row in cases[:17]] == ORIGINAL_IDS
    assert len({row["id"] for row in cases}) == len(cases)
    for row in cases:
        expected = materialize_provenance({"provenance": row["record"]}, row["sources"])
        assert expected == ((True, row["text"], None) if row["accepted"] else
                            (False, None, "staged_source_provenance_invalid")), row["id"]
    if args.prepare:
        source = subprocess.check_output(["git", "-C", str(ROOT), "show", f"{CAPTURE}:{CARD}"]).decode()
        match = re.search(r"program = r'''\n(.*?)\n'''", source, re.S)
        assert match
        PROBE.parent.mkdir(parents=True, exist_ok=True)
        PROBE.write_text(match[1].lstrip("\n") + "\n")
        print("Prepared unchanged authored original17 probe in ignored repository storage")
    if args.original_output:
        rows = json.loads(args.original_output.read_text())
        assert len(rows) == 17
        mismatches = set()
        for row, expected in zip(rows, cases[:17]):
            assert row["id"] == expected["id"]
            assert row["record"] == expected["record"]
            assert row["alias"] == ("<runtime>" in expected["sources"])
            if row["accepted"] != expected["accepted"]:
                mismatches.add(row["id"])
                continue
            if expected["accepted"]:
                assert row["result"] == {"text": expected["text"], "provenance": expected["record"]}
            else:
                assert row["error"] == {
                    "code": "staged_source_provenance_invalid", "phase": "declare",
                    "origin": fixture["origin"], "source_id": expected["error_source_id"],
                    "provenance": expected["error_provenance"],
                }
        assert mismatches == (KNOWN if args.known_pre_repair else set()), mismatches
        print(f"PASS original17 input identities; observed neutral mismatches: {len(mismatches)}")
    else:
        assert not args.known_pre_repair
    print("PASS all26 authored fixture expectations against the independent neutral evaluator")


if __name__ == "__main__":
    main()
