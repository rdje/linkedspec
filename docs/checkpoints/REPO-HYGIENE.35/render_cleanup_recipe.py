"""Generate the December 9 cleanup using the reviewed render guard."""

from contextlib import redirect_stdout
import hashlib
from io import StringIO
from pathlib import Path
import runpy
import sys


RECIPE = Path("docs/checkpoints/REPO-HYGIENE.32/render_cleanup_recipe.py")
GUARD = Path("docs/checkpoints/REPO-HYGIENE.27/prune.py")
CURRENT = "session22-rule-call-intake/book"
REVIEW_ROOT = "dart-shape-recurrence-21685"
REVIEW_RENDERS = (
    "book-dart-ordered-maximum",
    "book-dart-repeat-limit",
    "book-julia-ordered-maximum",
    "book-julia-repeat-limit",
    "book-lua-repeat-limit",
    "book-maximum-admission",
    "book-perl-and-adjacent-end",
    "book-perl-and-finalization-policy",
    "book-perl-and-repeat-adjacent-it",
    "book-perl-and-repeat-end",
    "book-perl-and-repeat-slot-phases",
    "book-perl-default-empty",
    "book-perl-default-entry-only",
    "book-perl-default-finalization-policy",
    "book-perl-default-local",
    "book-perl-or-legacy-evidence",
    "book-perl-or-repeat-end",
    "book-perl-or-repeat-exhaustion",
    "book-perl-or-single-end",
    "child-return-authority/julia-book",
    "child-return-authority/perl-repeated-empty-book",
    "dart-repeated-child-entry/book",
    "julia-call-action-source-book",
    "lua-ordered-maximum-book",
    "perl-bare-default/book",
    "perl-default-finalization-book",
    "perl-emitted-sparse-choice/book",
    "perl-gap-child-entry/book",
    "perl-lifecycle-book",
    "perl-ordered-finalization-book",
    "perl-repeated-and-lx/book",
    "perl-repeated-child-entry/book",
    "perl-single-child-entry/book",
    "perl-single-finalization-book",
    "rust-choice-maximum/book",
    "rust-ordered-maximum-book",
)
CANDIDATES = tuple(f"{REVIEW_ROOT}/{render}" for render in REVIEW_RENDERS) + (
    "repo-hygiene-34/book",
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
    sys.stdout.write(source.getvalue().replace("December 6", "December 9", 1))


if __name__ == "__main__":
    main()
