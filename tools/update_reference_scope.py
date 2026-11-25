"""Print candidate admission rows for the selected task leaf."""
import argparse
from reference_scope import Snapshot, proposals

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--owner", required=True)
args = parser.parse_args()
snapshot = Snapshot()
try:
    if snapshot.staged:
        raise ValueError("review reference admission proposals before staging the candidate")
    rows = proposals(snapshot, args.owner)
    snapshot.finish()
except Exception as error:
    snapshot.abort()
    parser.exit(1, f"reference-scope-update: FAIL: {error}\n")
for role, member, owner, fingerprint in rows:
    print(f"{role}\t{member}\t{owner}\t{fingerprint}")
