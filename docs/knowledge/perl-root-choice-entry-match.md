---
id: perl-root-choice-entry-match
title: Perl choice actions preserve the root's first selected entry match
answers:
  - "how does a root Perl choice action get its entry match"
  - "why did Perl root entry_text return null after a successful choice match"
  - "does a repeated Perl root choice update its entry text on later matches"
  - "why can a Perl pipe action lose the match it passes to a child"
  - "how does a Perl pipe action pass its selected match into call(Child)"
  - "how do Perl repeated-choice actions pass a fresh match to each child call"
  - "why can a later Perl child have the right named capture but the wrong entry span"
  - "why did the first legacy Perl move_pos slice lose its prefix after root entry selection"
date: 2026-12-29
status: current
tags: [perl, matching, captures, entry-match, generated-source]
evidence: "SESSION-STARTUP-READING.14.4 repairs root choice entry capture. .14.6 repairs the pipe child handoff, .14.7 repairs the repeated parent handoff, and .14.9 preserves the later child entry span. Dot BUG-005 reproduces on published e9151ecae08afa3e303ccbf24f07b83904822a36 and 2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t t/generated_source_contract.t"
---

A root Perl choice invocation enters without a dispatch match. The emitted
handler initializes its entry text, numbered and named groups, match index
and end boundary from its first selected local match. The invocation guard
identifies the root by its absent parent, so an explicitly selected unmarked
rule follows the same path. Definedness distinguishes a participating empty
match from an absent match. A repeated action advances the local match while
the entry registers stay on the first selection.

The selected endpoint is scoped to the invocation, even when a caller reuses
its match-info hash. Commit `767fa2c6404d53f865a34e628347eb987666a5ff` initially
wrote the selected endpoint into `$IPOS`, the anonymous capture boundary. That
made the first `capture_slice()` on `preHgapSmoreFtail` return `undef` instead
of `pre`. `SEXPR-DOCUMENT-INTEGRATION.4` keeps the selected endpoint for entry
helpers and leaves the rolling prefix and gap checks to the independent
capture boundary. Recheck `t/inter_match_gap_capture_perl_contract.t`.

Default, pipe and repeated-action native routes exercise the initializer.
The focused fixtures check Unicode coordinates, an empty capture, a miss and
the separate child-entry controls. Native and standalone Perl share the
emitted handler path.

The generated-source regression compares the absent entry in the root `I`
block with the selected `/x/` span in a root edge action. The same selection
after `\n# β\n` starts at scalar offset 5, line 3, column 1 and ends at offset
6, column 2. Rewinding restores the selected start in both native and
independently loaded Perl.

The pipe's selected match record stays in lexical scope from the matcher
through action dispatch. Previously the matcher declared `$minfo` inside its
`do` block, where the generated child call could not reach it. A pipe caller
now passes the same `A` entry and capture positions as the default caller
while the child locally matches `b` and `c`.

In `_emit_rep_acode_handler`, the matcher, action, `LS`, `LE` and `IT` code
share the iteration's match lexical. The generated handler keeps a private
reference to the result scalar for a parent named `minfo` so return capture
and collection use that scalar while child calls use the match record.

The Perl emitter records the selected match's end offset with its captures.
The later child uses that endpoint for the entry span, entry marks and
`rewind_entry_start()`. When the first child consumes `x` and an `LE` child
receives the original `A` match, the second child still reads `A` over
`[0,1)`. Anonymous capture slices continue to use `$IPOS` at rule entry and
as their operations advance it.
