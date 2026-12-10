"""Generate the December 10 selector for superseded review books."""

from contextlib import redirect_stdout
from io import StringIO
import hashlib
from pathlib import Path
import runpy
import sys


RECIPE = Path("docs/checkpoints/REPO-HYGIENE.32/render_cleanup_recipe.py")
GUARD = Path("docs/checkpoints/REPO-HYGIENE.27/prune.py")
CURRENT = "scratch/mdbook-inline-lifecycles-20261210"
CANDIDATES = (
    "scratch/mdbook-perl-mode-precedence-20261210",
    "scratch/mdbook-phase0-utilities-20261210",
    "scratch/mdbook-perl-input-boundaries-20261210",
    "scratch/mdbook-ptchange-output-20261209",
    "scratch/mdbook-ptchange-install-20261209",
    "scratch/mdbook-ptchange-portable-20261209",
    "repo-hygiene-35/book",
    "session22-rule-only-plan/book-plan",
    "session22-rule-only-plan/book-mcp",
    "session22-rule-only-plan/book-repeat",
    "session22-rule-call-repair/book",
    "session23-failure-evidence/book",
    "session24-trace-warnings/book",
    "session25-gdcheck/book",
    "session25-gdcheck/book-default",
    "session25-gdcheck/book-duplicates",
    "session26-ptchange/book-input",
)


def main():
    for path, digest in (
        (RECIPE, "1ae147293d8121106b54c64300f15c7cb96b9cafe577d31aba24a4b3468b84ad"),
        (GUARD, "364fb6029214a000ec4eca82d0ba982afaface35527d02ee3418c2574212ac75"),
    ):
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(f"reviewed render input has changed: {path}")

    generate = runpy.run_path(str(RECIPE))["main"]
    generate.__globals__.update(CURRENT=CURRENT, CANDIDATES=CANDIDATES)
    source = StringIO()
    with redirect_stdout(source):
        generate()
    # Check individual render paths in shared scratch and session directories.
    # A reader of the shared parent may be using a different render.
    replacements = (
        ("December 6", "December 10"),
        ('guard["references"](root.parent for root in roots)', 'guard["references"](roots)'),
        ("root.parent in reader_paths", "root in reader_paths"),
    )
    planner = source.getvalue()
    for original, replacement in replacements:
        if planner.count(original) != 1:
            raise ValueError(f"expected one selector occurrence: {original}")
        planner = planner.replace(original, replacement, 1)
    sys.stdout.write(planner)


if __name__ == "__main__":
    main()
