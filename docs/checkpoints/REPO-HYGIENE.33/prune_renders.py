"""Review and retire superseded December 7 LinkedSpec book renders."""

import hashlib
from pathlib import Path
import runpy


TEMPLATE = Path("docs/checkpoints/REPO-HYGIENE.30/prune_renders.py")
TEMPLATE_SHA256 = "f03ddbf958c733840e72a10aceb55f62e3be16f2dc68f658faea93b4e3931305"
CURRENT = Path(".linkedspec-data/and-completion-21693/book")
RENDER_OWNERS = (
    "dart-and-miss-21695",
    "dart-native-rejection-2211",
    "julia-and-miss-2169",
    "julia-callable-selectors-211",
    "julia-input-slice-2111",
    "julia-lifecycle-shapes-2167",
    "julia-mcp-patterns-241",
    "julia-observed-shapes-2165",
    "julia-observed-slots-2164",
    "julia-observer-actions-261",
    "julia-progressive-identities-251",
    "julia-progressive-literals-253",
    "julia-recognition-preflight-271",
    "julia-regex-slots-2161",
    "julia-rule-shapes-2166",
    "julia-same-line-slots-2163",
    "julia-slice-bounds-2101",
    "julia-slot-mode-2121",
    "julia-staged-identities-2131",
    "julia-staged-literals-2133",
    "julia-switch-221",
    "lua-and-miss-21692",
    "rust-and-miss-21696",
)


def main():
    if hashlib.sha256(TEMPLATE.read_bytes()).hexdigest() != TEMPLATE_SHA256:
        raise ValueError("the reviewed cleanup template has changed")
    prune = runpy.run_path(str(TEMPLATE))["main"]
    prune.__globals__.update(
        CURRENT=CURRENT,
        RENDER_OWNERS=RENDER_OWNERS,
        __file__=__file__,
        __doc__=__doc__,
    )
    prune()


if __name__ == "__main__":
    main()
