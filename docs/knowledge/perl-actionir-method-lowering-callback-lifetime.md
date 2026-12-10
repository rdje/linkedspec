---
id: perl-actionir-method-lowering-callback-lifetime
title: Perl action value lowering releases recursive compiler callbacks
answers:
  - why did repeated Perl action compilation retain memory
  - did unloading emitted test packages bound the Perl scalar numeric suite
  - when does Perl method lowering release the dependency bundle
date: 2026-12-10
status: current
tags: [perl, actionir, compiler, memory]
evidence: "SESSION-STARTUP-READING.55.3.2. The dependency bundle survived typed success, an absent expression, and a callback exception. All three are direct RED/GREEN cases in t/actionir_method_value_capture.t."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/actionir_method_value_capture.t t/scalar_numeric_contract.t"
---

`LinkedSpec::call_spec_handler_subst` repeatedly created typed method-lowering
callbacks that remained live after it returned. A weak-reference probe
observed retention in the closure graph of `_lower_method_value_expr`.
Unloading the generated test packages released their `Execute` functions
but did little to the memory growth in the same numeric cases.

Value, fluent, and source-serialization callbacks were mutually recursive.
The same function also had recursive shape and container classifiers.
The lowerer now holds strong callback references for the invocation and
weakens the cyclic slots the callbacks capture. The dependency bundle is
released after a typed result, an absent expression, or an exception.
Emitted Perl text survives independently of those compile-time callbacks.
