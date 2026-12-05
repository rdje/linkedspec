"""Regenerate the December 5 render selector from the accepted cleanup tool."""

import hashlib
import re
import sys
from pathlib import Path


TEMPLATE = Path("docs/checkpoints/REPO-HYGIENE.30/prune_renders.py")
TEMPLATE_SHA256 = "f03ddbf958c733840e72a10aceb55f62e3be16f2dc68f658faea93b4e3931305"
CURRENT = "supporting-function-verification-23/long-string-intake/book"
OWNERS = (
    "self-hosted-lifecycle-indent-25",
    "self-hosted-regex-body-27",
    "function-slash-role-214",
    "perl-grouped-regex-215",
    "rust-comparison-bodies-29",
    "supporting-function-verification-23",
)


def main():
    template = TEMPLATE.read_bytes()
    if hashlib.sha256(template).hexdigest() != TEMPLATE_SHA256:
        raise ValueError("the reviewed cleanup template has changed")
    source = template.decode("utf-8").replace("December 4", "December 5", 1)
    owner_lines = "".join(f'    "{owner}",\n' for owner in OWNERS)
    configuration = f'CURRENT = DATA / "{CURRENT}"\nRENDER_OWNERS = (\n{owner_lines})'
    source, sections = re.subn(
        r"^CURRENT = DATA / [^\n]+\nRENDER_OWNERS = \(\n.*?^\)",
        lambda _match: configuration,
        source,
        flags=re.MULTILINE | re.DOTALL,
    )
    if sections != 1:
        raise ValueError("the reviewed cleanup configuration was not found exactly once")
    sys.stdout.write(source)


if __name__ == "__main__":
    main()
