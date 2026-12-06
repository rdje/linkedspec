"""Regenerate the December 6 selector from the accepted render guard."""

import hashlib
import re
import sys
from pathlib import Path


TEMPLATE = Path("docs/checkpoints/REPO-HYGIENE.30/prune_renders.py")
TEMPLATE_SHA256 = "f03ddbf958c733840e72a10aceb55f62e3be16f2dc68f658faea93b4e3931305"
CURRENT = "vendor-issues/rgx-recursive-body/book"
CANDIDATES = (
    "repo-hygiene-29/book",
    "perl-bare-array-98/book",
    "repo-hygiene-30/book",
    "perl-numeric-result-95/book",
    "perl-numeric-input-99/book",
    "legacy-pathsearch-96/book",
    "perl-grouped-expressions-874/book",
    "perl-trace-unicode-sink/book",
    "perl-compiler-brace-warning/book",
    "self-hosted-typed-codeblock-21/book",
    "self-hosted-bare-fluent-22/book",
    "self-hosted-bare-fluent-231/book",
    "self-hosted-zero-fn-232/book",
    "perl-conditional-returns-210/book",
    "self-hosted-rest-fn-233/book",
    "perl-edge-with-28/book",
    "rust-edge-body-2121/book",
    "dart-edge-body-2122/book",
    "rust-edge-continuation-2123/book",
    "perl-standalone-with-211/book",
    "perl-standalone-with-callable-213/book",
    "supporting-function-verification-23/long-string-intake/book",
    "repo-hygiene-31/book",
    "supporting-edge-verification-2124/book",
    "sexpr-long-strings-3/book",
    "sexpr-long-strings-3/canonical-book",
)


def main():
    template = TEMPLATE.read_bytes()
    if hashlib.sha256(template).hexdigest() != TEMPLATE_SHA256:
        raise ValueError("the reviewed cleanup template has changed")
    source = template.decode("utf-8").replace("December 4", "December 6", 1)
    candidate_lines = "".join(f'    "{candidate}",\n' for candidate in CANDIDATES)
    configuration = f'CURRENT = DATA / "{CURRENT}"\nRENDER_OWNERS = (\n{candidate_lines})'
    source, sections = re.subn(
        r"^CURRENT = DATA / [^\n]+\nRENDER_OWNERS = \(\n.*?^\)",
        lambda _match: configuration,
        source,
        flags=re.MULTILINE | re.DOTALL,
    )
    old_selector = 'roots = [DATA / owner / "book" for owner in RENDER_OWNERS]'
    if sections != 1 or source.count(old_selector) != 1:
        raise ValueError("the reviewed cleanup selector was not found exactly once")
    sys.stdout.write(source.replace(old_selector, "roots = [DATA / path for path in RENDER_OWNERS]", 1))


if __name__ == "__main__":
    main()
