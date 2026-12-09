# Warm Cargo builds repeat after a missing PGEN generated input

Two successive Cargo test builds in an unchanged LinkedSpec checkout each
compiled PGEN, RGX, and two LinkedSpec crates. Cargo marked the PGEN
build-script fingerprint stale because `rgx/subs/pgen/generated/json_parser.rs`
was missing. The file was still absent after both successful builds.

RGX and PGEN maintainers, please confirm which published preparation should
supply this file or whether it should be removed from freshness tracking for
this build configuration. Please identify the owner and provide the published
revision when the repair is available.

## Affected build and impact

| Item | Observed value |
| --- | --- |
| LinkedSpec base | `79ac10b5ae2889511b30d130d9c3b2d762e6a1d1` |
| RGX gitlink | `bd49eab4bcedd40c051837fec8d673cc5e49978a` |
| Cargo lock Git blob | `fb12a86f563a629e86982e8317bf4f120ed0f1d3` |
| Host and tools | macOS 27.2.1 (`26B131`), Apple arm64, Rust and Cargo 1.95.0 |
| Build | Default features, `test` profile, `aarch64-apple-darwin`, existing `rust/target`, one worker |
| Selected targets | `semantic_index_runtime_observation`, `semantic_introspection_rust_admission` |

The build succeeds, so CI can pass while recompiling dependencies on each
invocation. The run did not override `RUSTFLAGS`, `CARGO_ENCODED_RUSTFLAGS`,
`CARGO_BUILD_TARGET`, `CARGO_PROFILE_TEST_OPT_LEVEL`, or `CARGO_INCREMENTAL`.

## Reproduce

Use the listed LinkedSpec revision with its pinned RGX and the published RGX
preparation workflow. Start from the regular checkout-local Cargo target. A
fresh target can require an initial compilation, so the important control is
the second invocation with the same target and inputs. From LinkedSpec's root,
run the reproducer in this directory. [Pinned RGX integration guide](https://github.com/rdje/rgx/blob/bd49eab4bcedd40c051837fec8d673cc5e49978a/docs/INTEGRATION.md)

```bash
bash docs/upstream/rgx/repeated-cargo-build-missing-pgen-json-parser/reproduce.sh
```

The reproducer runs this command twice with `CARGO_TERM_COLOR=never` and the
same fingerprint log filter. It saves logs under ignored checkout-local
storage. It does not prepare or clean the dependency between invocations.

```bash
CARGO_LOG=cargo::core::compiler::fingerprint=info \
  bash tools/run_cargo_local.sh test -j1 --locked --offline \
  --manifest-path rust/Cargo.toml -p linkedspec-runtime \
  --test semantic_index_runtime_observation \
  --test semantic_introspection_rust_admission --no-run
```

## Expected and observed results

The first build may compile when Cargo finds a legitimately stale input.
The second should reuse the artifacts from the first once all build inputs
exist and remain unchanged. In the observed pair, both invocations returned
`0` and Cargo recompiled `pgen`, `rgx-core`, `linkedspec-core`, and
`linkedspec-runtime` both times. On both runs it reported `MissingFile` for
`rgx/subs/pgen/rust/../generated/json_parser.rs` on the PGEN custom-build
fingerprint. A path-existence check after the pair found the target file absent.

The reproducer exits `1` when the second build reports the same missing
input and recompiles PGEN. It exits `0` when the second build reuses PGEN and
`2` for a build failure or a different PGEN invalidation. The pair measures
only the listed checkout and target. The mechanism behind older rebuild
observations and the reason this output is absent are open questions.

## Verify a vendor repair

For an initial or missing preparation, use the public RGX bootstrap from the
LinkedSpec root, `make -C rgx bootstrap`. Reuse compatible prepared outputs
and Cargo artifacts for subsequent builds. After a transitive PGEN revision
change, follow RGX's documented fresh generation and rebuild procedure because
its bootstrap checks for existing outputs. RGX owns transitive preparation.
[RGX integration guide at public main on December 9](https://github.com/rdje/rgx/blob/5f12a38132a50ec9a78350139759fffb1c46a11d/docs/INTEGRATION.md)

Use the published fixed RGX revision and its documented preparation. Warm
the same two LinkedSpec test targets and repeat them with unchanged inputs.
The second invocation should complete without this `MissingFile` diagnostic
and reuse the PGEN and RGX artifacts. Run both test targets after verifying
the build behavior to check downstream execution.

## Tracking

| Field | Status |
| --- | --- |
| Observation and report | `SESSION-STARTUP-READING.80.1.1` |
| Vendor determination and follow-up | `SESSION-STARTUP-READING.80.2.1` |
| Delivery | Private ReasonBraid reports queued to RGX (`msg_01a2579de99c7832816d46b7b20c5501`) and PGEN (`msg_01a2579decab7902bc77b4bc2e56e671`) on December 8 at 21:44 UTC. RGX received a follow-up request for the pushed adoption hash in `msg_01a257a1305578f1a89c63d887d5d543`. |
| PGEN acknowledgement | PGEN accepted ownership on December 8 at 21:46 UTC in `msg_01a2579f87cf77d2a5cf6a66335bb075` and supplied the full fix identity in `msg_01a257a1a59170719ef10752a811c2cb`. The maintainer confirms the regex consumer omits the JSON parser. |
| PGEN publication | `git ls-remote` found `f1da06079a1841603e6ebd6333cf0d3ecd5704dc` at public `main`. GitHub comparison metadata confirms `f04f5b8070666253d4905cdc9b97d5bd7d137b28` is its ancestor. [Published PGEN repair](https://github.com/rdje/pgen/commit/f04f5b8070666253d4905cdc9b97d5bd7d137b28) |
| RGX acknowledgement | RGX confirmed inclusion of the PGEN repair in its 1.1.116 candidate (`msg_01a258f833967bd39e33b21a0027cec1`). It committed to a paired warm-build check and compatibility gate before sharing the full pushed hash and verified commands (`msg_01a258faff2d7c73af1f276d37387b3b`). |
| RGX publication | Public `main` was `5f12a38132a50ec9a78350139759fffb1c46a11d` at 10:21 UTC on December 9. Its PGEN pin is `d9d41c28dca86dd9ec4a6f3668c3a8c71cecf97d`, an ancestor of the published PGEN repair. LinkedSpec still pins `bd49eab4bcedd40c051837fec8d673cc5e49978a`. |
| Follow-up | LinkedSpec requested the published hash and commands again at 08:58 UTC on December 9 (`msg_01a25a064f1277319cd6f62a1381a7eb`). RGX missed its third host-window clearance at 09:46 UTC (`msg_01a25a32719f78a1a780eac028f371e2`). The compatibility check is queued. |
| Director notification | December 8 initial report at 21:42 UTC and December 9 follow-up in the LinkedSpec session. Director confirmed PGEN is offline. Report acknowledgement remains pending. |
| Next follow-up | Check upon RGX release evidence or by December 9 at 14:00 UTC. LinkedSpec owns reachability, Git adoption and downstream replay. |
