"""Generate the December 8 cleanup using the reviewed render guard."""

from contextlib import redirect_stdout
import hashlib
from io import StringIO
from pathlib import Path
import runpy
import sys


RECIPE = Path("docs/checkpoints/REPO-HYGIENE.32/render_cleanup_recipe.py")
GUARD = Path("docs/checkpoints/REPO-HYGIENE.27/prune.py")
CURRENT = "dart-shape-recurrence-21685/perl-lifecycle-book"
CANDIDATES = (
    "and-completion-21693/book",
    "dart-shape-recurrence-21685/direct-book",
    "dart-shape-recurrence-21685/filtered-book",
    "dart-shape-recurrence-21685/grouped-book",
    "dart-shape-recurrence-21685/julia-authored-selector-book",
    "dart-shape-recurrence-21685/julia-grouped-selector-book",
    "dart-shape-recurrence-21685/mixed-slot-book",
    "dart-shape-recurrence-21685/named-after-book",
    "dart-shape-recurrence-21685/named-book",
    "dart-shape-recurrence-21685/observed-book",
    "dart-shape-recurrence-21685/static-book",
    "dart-shape-recurrence-21685/structural-book",
    "dart-structural-miss-21697/book",
    "lua-observed-shapes-21683/book-direct",
    "lua-observed-shapes-21683/book-filtered",
    "lua-observed-shapes-21683/book-observed",
    "lua-observed-shapes-21683/book-static",
    "lua-observed-shapes-21683/book-structural",
    "lua-structural-miss-21698/book",
    "perl-and-lx-21694/book",
    "perl-observed-shapes-21681/book",
    "perl-observed-shapes-21682/book",
    "perl-observed-shapes-21686/book",
    "perl-observed-shapes-21687/book",
    "perl-observed-shapes-21688/book",
    "perl-observed-shapes-21689/book",
    "repo-hygiene-29/book",
    "repo-hygiene-31/book",
    "repo-hygiene-32/book",
    "repo-hygiene-33/book",
    "rust-direct-observation-216844/book",
    "rust-filtered-matcher-216843/book",
    "rust-grouped-matchers-216846/book",
    "rust-named-selectors-216847/book",
    "rust-observed-shapes-21684/book-observed",
    "rust-observed-shapes-21684/book-static",
    "rust-structural-miss-21699/book",
    "rust-structural-observation-216845/book",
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
    sys.stdout.write(source.getvalue().replace("December 6", "December 8", 1))


if __name__ == "__main__":
    main()
