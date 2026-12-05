---
id: perl-native-trace-unicode-sink
title: Perl native trace encodes text at byte sinks
answers:
  - "why did routed Perl traces report Wide character in print"
  - "could routed Perl trace files mix Latin bytes and UTF-8"
  - "how does Perl native trace preserve a configured console encoding"
  - "why did SpecEntry warn about unescaped regex braces with Perl -w"
date: 2026-12-05
status: native trace sink repaired in PERL-TRACE-UNICODE-SINK.1
tags: [perl, trace, unicode, utf8, diagnostics]
evidence: "The public configure_trace and log_output matrix fails against 5f8d75516 and passes after .1. It compares exact file/console bytes and captured warnings."
reverify: "bash tools/project_data_run.sh prove -Iperl t/trace_cli.t t/trace_emit_context_bridge.t"
---

Perl's native trace writer previously wrote character scalars directly to
plain handles. Output with wide characters warned while writing UTF-8. A
separate decoded Latin character could appear as a single byte in the same
file. An existing console encoding layer could give different mirror bytes.

`LinkedSpec::Trace::_trace_write_raw` encodes character payloads before writing
to the raw append file or a byte-oriented selected console. It delegates
character encoding to an existing text layer on the selected console. The
writer copies byte payloads directly to the file. The focused regression covers
route, mirror, a configured UTF-8 console, an emoji, byte append and quiet reset.
See [[canonical-primary-cli-trace-protocol]] for the separate CLI event stream.

At `f5dde95e1`, loading `LinkedSpec::SpecEntry` with `perl -w` warned about
literal regex braces before trace configuration. Trace task .2 escapes those
braces in the generated-handler reference rewrite. The warning-enabled load
regression passes, and emitted source for the `flat-public-captures` fixture
in `t/generated_source_contract.t` matches the preimage byte for byte.
