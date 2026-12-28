---
id: perl-root-choice-entry-match
title: Perl choice actions preserve the root's first selected entry match
answers:
  - "how does a root Perl choice action get its entry match"
  - "why did Perl root entry_text return null after a successful choice match"
  - "does a repeated Perl root choice update its entry text on later matches"
  - "why can a Perl pipe action lose the match it passes to a child"
date: 2026-12-28
status: current
tags: [perl, matching, captures, entry-match, generated-source]
evidence: "SESSION-STARTUP-READING.14.4 repairs root choice entry capture. .14.6 owns the separate pipe child handoff. Dot BUG-005 reproduces on published e9151ecae08afa3e303ccbf24f07b83904822a36 and 2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t t/repeated_action_result_perl_contract.t"
---

A root Perl choice invocation enters without a dispatch match. The emitted
handler initializes its entry text, numbered and named groups, match index
and end boundary from its first selected local match. The invocation guard
identifies the root by its absent parent, so an explicitly selected unmarked
rule follows the same path. Definedness distinguishes a participating empty
match from an absent match. A repeated action advances the local match while
the entry registers stay on the first selection.

Default, pipe and repeated-action native routes exercise the initializer.
The focused fixtures check Unicode coordinates, an empty capture, a miss and
the separate child-entry controls. Native and standalone Perl share the
emitted handler path.

The pipe child handoff has a separate owner. The emitted matcher declares
`$minfo` in a `do` block, and the subsequent child call uses `$minfo` outside
that lexical scope. A default caller passes `A` to the child's entry reader
in the corresponding two-match fixture. The pipe caller returns null for
that child entry while the child's local matches are `b` and `c`.
