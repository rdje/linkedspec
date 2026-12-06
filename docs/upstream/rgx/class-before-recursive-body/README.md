# RGX loses valid recursive matches after a character class

`rgx_core::Regex::compile` accepts a pattern that puts a character class before
a named recursive brace group. `find_first` then returns no match for a balanced
nested subject. Changing only that prefix to a literal makes the full match
succeed. Two reduced examples exercise the same observable boundary with a
space class and an identifier-start class.

Maintainers, please acknowledge the report, confirm whether these two forms
share a cause, and identify the intended fix or owning maintainer.

## Affected build and impact

| Item | Observed value |
| --- | --- |
| RGX integration revision | `f6e5acdc99720349d1e3ecef9f821f365c4db19c` |
| API | Rust `rgx-core`, default features, `Regex::compile` and `Regex::find_first` |
| Host | macOS 27.2.1 (`26B131`), Apple arm64 |
| Toolchain | Rust 1.95.0 (`59807616e`), Cargo 1.95.0 (`f2d3ce0bd`) |

In LinkedSpec, this showed up in the Rust self-hosted grammar comparison. Valid
nested fluent edges disappeared from the parsed structure, and some function
bodies were omitted or shortened. Other backend outputs and the isolated body
match confirmed the authored nesting. A downstream parser can silently lose a
valid construct if it treats the RGX result as absence of the construct.

LinkedSpec temporarily matches the exact authored header and recursive body
separately, then combines their captures and absolute UTF-8 byte positions.
Using `\w+` in place of `[A-Za-z_]\w*` is an experimental control and would
broaden the allowed identifier syntax. The reproducer exercises only the
public API and leaves the internal RGX cause for the maintainer to establish.

## Reproduce

Run the following from the directory containing `Cargo.toml` and `main.rs`.
Use Rust and Cargo 1.95 or later and the normal RGX bootstrap prerequisites.
The commands create a fresh run directory and use RGX's documented downstream
path dependency and bootstrap. [RGX integration guide](https://github.com/rdje/rgx/blob/f6e5acdc99720349d1e3ecef9f821f365c4db19c/docs/INTEGRATION.md)

```bash
set -eu
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P)
mkdir -p "$root/.linkedspec-data/vendor-issues"
work=$(mktemp -d "$root/.linkedspec-data/vendor-issues/rgx-recursive.XXXXXX")
cp Cargo.toml main.rs "$work/"
cd "$work"
mkdir -p vendor build/cargo-home build/target build/tmp
git clone --no-checkout https://github.com/rdje/rgx.git vendor/rgx
git -C vendor/rgx checkout --detach f6e5acdc99720349d1e3ecef9f821f365c4db19c
export CARGO_HOME="$PWD/build/cargo-home"
export CARGO_TARGET_DIR="$PWD/build/target"
export TMPDIR="$PWD/build/tmp"
make -C vendor/rgx bootstrap
cargo run --quiet --bin reproduce
```

For a prepared RGX checkout, the same package accepts it at `vendor/rgx`.
The reproducer exits `1` when any match differs from the expected full byte
span or expected absence. It exits `0` when all cases agree.

The nested edge input is `Child { if (1) { return(1) } return(2) }`.

```regex
\AChild[ ]*(?<block>\{(?:[^{}]++|(?&block))*\})\z
```

The nested function input is `collect{{value}}`.

```regex
\A[A-Za-z_]\w*(?<body>\{(?:[^{}]++|(?&body))*+\})\z
```

The program compares end-exclusive byte spans.

## Expected and observed results

Every pattern compiled. The two class-plus-nesting cases returned no match.
All seven controls returned their expected results.

| Case | Expected | Observed |
| --- | --- | --- |
| `edge/class-nested` | `Some((0, 40))` | `None` |
| `edge/literal-space` | `Some((0, 40))` | `Some((0, 40))` |
| `edge/whitespace` | `Some((0, 40))` | `Some((0, 40))` |
| `function/class-flat` | `Some((0, 14))` | `Some((0, 14))` |
| `function/class-nested` | `Some((0, 16))` | `None` |
| `function/literal-nested` | `Some((0, 16))` | `Some((0, 16))` |
| `function/word-nested` | `Some((0, 16))` | `Some((0, 16))` |
| `function/invalid-label` | `None` | `None` |
| `function/unclosed-body` | `None` | `None` |

Two local RGX builds and a standalone Cargo replay with the prepared RGX
checkout produced identical results with exit status `1`.
To verify a fix, run the same program against the corrected RGX revision.
Both nested class cases should match the entire input, the seven controls
should keep their expected results, and the process should exit `0`.

## LinkedSpec tracking

| Field | Status |
| --- | --- |
| Report owner | `SUPPORTING-SOURCE-READING.2.16.1` |
| Follow-up and workaround removal | `SUPPORTING-SOURCE-READING.2.16.2` |
| Delivery | Private ReasonBraid report `msg_01a24a31535070809276e79d7830544d` to `rgx-codex-pnt-20261206` at 07:11 UTC on December 6. The director chose private delivery and LinkedSpec retention. |
| Vendor acknowledgement and repair commitment | RGX accepted ownership at 07:12 UTC in `msg_01a24a3208ce7762becd4b3ad56cbc10`. |
| Vendor publication | RGX confirmed publication in `msg_01a24a7de29473d184051910bc0b4748`. The remote `main` ref independently returned `bd49eab4bcedd40c051837fec8d673cc5e49978a` at 08:34:56 UTC on December 6. |
| Independent verification | The exact published revision passed public bootstrap and the locked standalone replay. Both previously missing full spans and all seven controls matched, with exit `0`. |
| Director acknowledgement | Received in the December 6 session. |
| LinkedSpec adoption | `741eb7240a7d7d6bed70d19b3af60d1408199d78` on local `main` pins the exact published fix and restores whole-expression matching. The canonical gate passed, including all 1,035 Phase 0 tests. |
| Return delivery | ReasonBraid queued `msg_01a24c2fbf407b30b86672ec6d190a72` to RGX at 16:28 UTC on December 6. The private reply contains the adoption commit and both standalone and downstream results. |
| Temporary workaround | `SUPPORTING-SOURCE-READING.2.9`, retired after downstream verification. |

The isolated verification used a fresh clone at the exact fix hash and the
same Cargo lockfile as the original failed run. On December 6 the director
confirmed that Git-managed dependency updates are within the LinkedSpec
scope. The retired workaround's Rust function and regex-engine tests, five
primary CLI comparisons and canonical gate verified the downstream adoption.
