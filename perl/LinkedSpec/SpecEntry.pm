#------------------------------------------------------------------------------
# Package: LinkedSpec::SpecEntry
# Purpose: Compile one parsed rule entry into runtime-ready handler structures
#          and generated handler source.
#------------------------------------------------------------------------------
package LinkedSpec::SpecEntry;

use 5.010;
BEGIN {
 require File::Basename;
 my $module_dir = (File::Basename::fileparse(__FILE__))[1];
 my $perl_root = File::Basename::dirname($module_dir);
 unshift @INC, $perl_root unless grep { defined($_) && $_ eq $perl_root } @INC;
}

use LinkedSpec::OwnerDispatch ();
use LinkedSpec::HandlerVariantEmitter ();
use LinkedSpec::PerlRuleLabel ();
use LinkedSpec::RuntimeDiagnosticOutput ();
use LinkedSpec::RuntimeSemanticObservation ();
use LinkedSpec::RecognitionTransactionRuntime ();
use LinkedSpec::InterMatchGapRuntime ();
use LinkedSpec::ProgressiveSpanDispatchRuntime ();

our $BACKEND;
our $__ls_recognition_handler_shapes;

use constant {
 DUMP_NONE   => 0,
 DUMP_LOW    => 100,
 DUMP_MEDIUM => 200,
 DUMP_HIGH   => 300,
 DUMP_DEBUG  => 500,
};

sub _trace_enter {
 my @args = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::Trace');
  return LinkedSpec::Trace::trace_enter(@args)
 })
}

sub _trace_exit {
 my @args = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::Trace');
  return LinkedSpec::Trace::trace_exit(@args)
 })
}

sub _trace_decision {
 my @args = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::Trace');
  return LinkedSpec::Trace::trace_decision(@args)
 })
}

sub _trace_log_dump {
 my @args = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::Trace');
  return LinkedSpec::Trace::log_dump(@args)
 })
}

sub _trace_should_dump {
 my @args = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  return 0 unless exists $INC{'LinkedSpec/Trace.pm'};
  return LinkedSpec::Trace::should_dump(@args)
 })
}

sub _dump_value {
 my ($value) = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'Data::Dumper');
  return Data::Dumper::Dumper($value)
 })
}

sub _call_runtime_ctx {
 my ($subname, @args) = @_;
 return LinkedSpec::OwnerDispatch::dispatch_owner_call(__PACKAGE__, 'LinkedSpec::RuntimeContext', $subname, @args)
}

sub _trace_runtime_mark_event {
 my (%args) = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  return undef unless exists $INC{'LinkedSpec/Trace.pm'};
  return undef unless LinkedSpec::Trace::should_dump(DUMP_HIGH);
  return LinkedSpec::Trace::trace_mark_event(%args, caller_depth => 3);
 })
}

sub _quote_source_label_for_line_directive {
 my ($source_label) = @_;
 $source_label = '' unless defined $source_label;
 $source_label =~ s/\\/\\\\/g;
 $source_label =~ s/"/\\"/g;
 $source_label =~ s/[\r\n]+/ /g;
 return $source_label
}

sub _build_handler_preamble {
 my ($label, $actual_icode, $capture_gaps, $storage_name) = @_;
 my $gap_activation = $capture_gaps
  ? 'LinkedSpec::InterMatchGapRuntime::activate($descr, $STRING, $info, "'.$label.'");' . "\n"
  : '';
 # An entry endpoint belongs to this invocation, even when the caller reuses $info.
 return
'my ($descr, $STRING, $info) = @_;
$info = {} unless ref($info) eq "HASH";
require LinkedSpec::SourceLocation;
LinkedSpec::SourceLocation::Runtime::ensure_authority($info, $STRING);
local $$info{__linkedspec_selected_match_end} = $$info{__linkedspec_selected_match_end};
my $IMATCH      = $$info{match};
my @IMATCH_LIST = @{$$info{match_list} // []};
my %IMATCH_HASH = %{$$info{match_hash} // {}};
my $IINDEX      = $$info{index};
# I and blind handlers have no selected local match. Bind their registers here
# so they cannot resolve to package globals outside a matching branch.
my ($LMATCH, $LINDEX, $LSPOS);
my (@LMATCH_LIST, %LMATCH_HASH);
my $IPOS        = LinkedSpec::SourceLocation::Runtime::capture_boundary_write_position(
 $info, $STRING, pos $$STRING, "handler_entry"
);
$$info{marks} = {} unless ref($$info{marks}) eq "HASH";
my $__ls_recognition_invocation = LinkedSpec::RecognitionTransactionRuntime::enter_invocation(
 $descr, $STRING, $info, \$IPOS, "'.$label.'"
);
' . $gap_activation . '

my @'.($storage_name // $label).';

'.$actual_icode;
}


sub _build_handler_variants {
 my (%args) = @_;
 my $label = $args{label};
 my $node_type = $args{node_type} // '';
 my $acodes_ref = $args{acodes_ref};
 my $bcodes_ref = $args{bcodes_ref};
 my $bcalls_ref = $args{bcalls_ref};

 my $isAND = $node_type =~ /AND/o;
 my $isOR  = $node_type =~ /OR/o;
 my $isREP = $node_type =~ /REP_/o;
 my $isREP_AND = $node_type =~ /REP_AND/o;
 my $has_acodes = ref($acodes_ref) eq 'ARRAY' && @$acodes_ref;
 my $has_bcodes = ref($bcodes_ref) eq 'HASH' && keys %$bcodes_ref && ref($bcalls_ref) eq 'ARRAY' && @$bcalls_ref;
 my $isDEFAULT_BCODE_REP = !$isAND && !$isOR && !$isREP && $has_bcodes;

 # Map caller arg names (actual_*) to HandlerIR field names
 my %ir_args = (
  label      => $label,
  storage_name => $args{storage_name},
  cursor_policy => $args{cursor_policy} // 'seek',
  preamble   => $args{actual_icode} // '',
  lxcode     => $args{actual_lxcode} // '',
  lscode     => $args{actual_lscode} // '',
  lecode     => $args{actual_lecode} // '',
  ecode      => $args{actual_ecode}  // '',
  excode     => $args{actual_excode} // '',
  itcode     => $args{actual_itcode} // '',
  node_type  => $node_type,
  rep_min    => $args{rep_min},
  rep_max    => $args{rep_max},
  capture_gaps => $args{capture_gaps} ? 1 : 0,
  structural_and_lifecycle => $isAND && $args{structural_lifecycle},
 );

 my %handlers;
	 my $backend = $args{backend} // $BACKEND;
	 my $emit_handler = sub {
	  my ($ir, $variant) = @_;
	  return undef unless defined $ir;
	  $args{recognition_shapes}{$variant} = $ir
	   if ref($args{recognition_shapes}) eq 'HASH';
	  my %emit_options = defined($backend) ? (backend => $backend) : ();
	  $emit_options{source_preamble} = $args{source_preamble}
	   if defined($args{source_preamble});
	  return LinkedSpec::HandlerVariantEmitter::_emit_handler($ir, %emit_options);
	 };
 my $ir = LinkedSpec::HandlerVariantEmitter::_build_default_handler_variant(
  %ir_args, acodes_ref => $acodes_ref,
  lifecycle_only_body => $args{lifecycle_only_body},
  local_regexes => $args{local_regexes},
 );
 $handlers{_default} = $emit_handler->($ir, '_default') if defined $ir;

 if ($isAND && $has_bcodes) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_and_bcode_variant(
   %ir_args, bcodes_ref => $bcodes_ref, bcalls_ref => $bcalls_ref,
  );
  $handlers{AND_BCODE} = $emit_handler->($ir_v, 'AND_BCODE') if defined $ir_v;
 }
	# AND single-regex handlers also serve structural lifecycle blocks.
	# The and_icode (per-regex I-block, extracted from ACODEs by the caller)
	# runs after the regex match with return->assignment applied.
	my $and_icode_arg = $args{and_icode};
	my $regex_count = $args{regex_count} // 0;
	my $has_structural_lifecycle = defined($and_icode_arg) || $ir_args{structural_and_lifecycle};
	my $sole_and_lifecycle = $isAND && !$isREP && !$has_acodes && !$has_bcodes
	 && $has_structural_lifecycle;
	if ($isAND && $regex_count == 1 && ($has_acodes || $has_structural_lifecycle)) {
	 my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_and_single_acode_variant(
	  %ir_args, acodes_ref => $acodes_ref,
	  defined($and_icode_arg) ? (and_icode => $and_icode_arg) : (),
	  $sole_and_lifecycle ? (required_slot_mode => 'local_structural') : (),
	 );
	 $handlers{AND_SINGLE_ACODE} = $emit_handler->($ir_v, 'AND_SINGLE_ACODE') if defined $ir_v;
	}
 # AND action sequences are driven by compiled dependency slots.  Same-rule
 # edges contribute local regexes; cross-target indexed edges do not, but they
 # still form the same ordered structural-slot sequence.
 my $dependency_count = ref($args{dependency_refs}) eq 'ARRAY'
  ? scalar(@{$args{dependency_refs}})
  : 0;
 my @local_action_indices;
 my $local_structural_sequence = $dependency_count == @$acodes_ref
  && $regex_count > $dependency_count;
 if ($local_structural_sequence) {
  my $prior_index = -1;
  foreach my $dependency_ref (@{$args{dependency_refs}}) {
   my $index = ref($dependency_ref) eq 'HASH' ? $dependency_ref->{idx} : undef;
   if (ref($dependency_ref) ne 'HASH'
    || !defined($dependency_ref->{label})
    || $dependency_ref->{label} ne $label
    || !defined($index)
    || $index !~ /\A\d+\z/
    || $index <= $prior_index
    || $index >= $regex_count) {
    $local_structural_sequence = 0;
    last
   }
   push @local_action_indices, 0 + $index;
   $prior_index = $index;
  }
 }
 my %ordered_slot_args = $local_structural_sequence
  ? (
     required_slot_mode => 'local_structural',
     required_slot_count => $regex_count,
     acode_dispatch_indices => \@local_action_indices,
    )
  : ();
 # A single sparse action still needs the complete local structural walk.
 # Non-local/dependency-only sequences retain their existing eligibility.
 if ($isAND && ($has_acodes || ($sole_and_lifecycle && $regex_count > 1))
  && ((@$acodes_ref > 1 && $dependency_count > 1) || $local_structural_sequence)) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_and_acode_variant(
   %ir_args, %ordered_slot_args,
   acodes_ref => $acodes_ref, acode_count => scalar(@$acodes_ref),
   and_icode_slots => $args{and_icode_slots},
  );
  $handlers{AND_ACODE} = $emit_handler->($ir_v, 'AND_ACODE') if defined $ir_v;
 }
 if ($isOR && ($has_acodes || $args{or_local_regexes})) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_or_acode_variant(
   %ir_args, acodes_ref => $acodes_ref,
   local_regexes => $args{or_local_regexes}, has_rule_end => $args{or_rule_end},
   entry_regexes => $args{choice_entry_regexes}, dependency_refs => $args{dependency_refs},
   entry_only_acode_indices => $args{entry_only_acode_indices},
  );
  $handlers{OR_ACODE} = $emit_handler->($ir_v, 'OR_ACODE') if defined $ir_v;
 }
 if ($isOR && $has_bcodes) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_or_bcode_variant(
   %ir_args, bcodes_ref => $bcodes_ref, bcalls_ref => $bcalls_ref,
  );
  $handlers{OR_BCODE} = $emit_handler->($ir_v, 'OR_BCODE') if defined $ir_v;
 }
 if (($isREP || $isDEFAULT_BCODE_REP) && $has_bcodes) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_rep_bcode_variant(
   %ir_args, bcodes_ref => $bcodes_ref, bcalls_ref => $bcalls_ref,
  );
  $handlers{REP_BCODE} = $emit_handler->($ir_v, 'REP_BCODE') if defined $ir_v;
 }
 if ($isREP_AND && $has_bcodes) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_rep_and_bcode_variant(
   %ir_args, bcodes_ref => $bcodes_ref, bcalls_ref => $bcalls_ref,
  );
  $handlers{REP_AND_BCODE} = $emit_handler->($ir_v, 'REP_AND_BCODE') if defined $ir_v;
 }
 if ($isREP && ($has_acodes || $args{rep_local_regexes})) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_rep_acode_variant(
   %ir_args, acodes_ref => $acodes_ref, local_regexes => $args{rep_local_regexes},
   entry_regexes => $args{choice_entry_regexes}, dependency_refs => $args{dependency_refs},
   entry_only_acode_indices => $args{entry_only_acode_indices},
  );
  $handlers{REP_ACODE} = $emit_handler->($ir_v, 'REP_ACODE') if defined $ir_v;
 }
 if ($isREP_AND && ($has_acodes || $args{structural_lifecycle})) {
  my $ir_v = LinkedSpec::HandlerVariantEmitter::_build_rep_and_acode_variant(
   %ir_args, %ordered_slot_args, acodes_ref => $acodes_ref,
  );
  $handlers{REP_AND_ACODE} = $emit_handler->($ir_v, 'REP_AND_ACODE') if defined $ir_v;
 }
 return \%handlers
}

sub _select_handler_variant {
 my ($rule_meta, $handlers) = @_;
 return undef unless ref($rule_meta) eq 'HASH';
 return undef unless ref($handlers) eq 'HASH';
 return $rule_meta->{handler_variant} if exists $handlers->{$rule_meta->{handler_variant}};
 return '_default' if exists $handlers->{_default};
 return undef
}

sub _build_runtime_handler {
 my (%args) = @_;
 my $label = $args{label};
 my $handler = $args{handler};
 my $rule_meta = $args{rule_meta};
 my $runtime_ctx = $args{runtime_ctx};
 my $handler_variant = (ref($rule_meta) eq 'HASH') ? $rule_meta->{selected_handler_variant} : undef;
 my $handler_source_label = _call_runtime_ctx(
  'build_rule_meta_handler_source_label',
  label => $label,
  rule_meta => $rule_meta,
 );
 my $handler_source_directive_label = _quote_source_label_for_line_directive($handler_source_label);
 my $handler_source = qq{#line 1 "$handler_source_directive_label"\nsub {\n$handler\n}};
 my $compiled_handler;
 my $compile_warning = '';
 {
  local $SIG{__WARN__} = sub { $compile_warning .= join('', @_); };
  $compiled_handler = eval $handler_source;
 }
 _trace_decision("rule_handler_compile:$label", 1, "compiled with warnings: $compile_warning", DUMP_NONE)
  if ref($compiled_handler) eq 'CODE' && length($compile_warning);
 my $compile_error = ref($compiled_handler) eq 'CODE'
  ? undef
  : ((length($compile_warning) ? $compile_warning : '') . ($@ || 'Unknown rule handler compilation failure'));

 if (defined $compile_error) {
  _trace_decision("rule_handler_compile:$label", 0, $compile_error, DUMP_NONE);
  die {
   type => 'compiler_pipeline',
   stage => 'rule_handler_compile',
   summary => 'Rule handler compilation failed',
   detail => $compile_error,
   rule_label => $label,
   handler_variant => $handler_variant,
   handler_source_label => $handler_source_label,
  };
 }

 return sub {
  my ($descr, $STRING, $info, $entry_only_call) = @_;
  my $runtime_scope = _trace_enter(
  "LinkedSpec::rule_handler:$label",
   {
    handler_variant => $handler_variant,
    cursor_policy => (ref($rule_meta) eq 'HASH') ? $rule_meta->{cursor_policy} : undef,
    index => (ref($info) eq 'HASH') ? $info->{index} : undef,
    match => (ref($info) eq 'HASH') ? $info->{match} : undef,
   },
   DUMP_HIGH
  );
  my $progress_guard = LinkedSpec::RecognitionTransactionRuntime::enter_rule_progress(
   $descr, $STRING, $label,
  );
  unless (defined $progress_guard) {
   _trace_exit($runtime_scope, { returned_defined => 0, return_ref => '', return_size => undef }, DUMP_HIGH);
   return undef;
  }

  my $retv;
  my $eval_ok = eval {
   $retv = $compiled_handler->($descr, $STRING, $info, $entry_only_call);
   1
  };
  my $eval_error = $@;
  $progress_guard->finish();
  unless ($eval_ok) {
   die $eval_error if LinkedSpec::RecognitionTransactionRuntime::is_error($eval_error)
    || LinkedSpec::InterMatchGapRuntime::is_error($eval_error)
    || LinkedSpec::ProgressiveSpanDispatchRuntime::is_error($eval_error)
    || LinkedSpec::RecognitionTransactionRuntime::is_recursive_observation_error($eval_error);
   if (LinkedSpec::RuntimeDiagnosticOutput::is_marked_control_error($descr, $eval_error)
    || LinkedSpec::RuntimeSemanticObservation::is_marked_control_error($descr, $eval_error)) {
    _trace_decision("rule_handler_control:$label", 1, $eval_error, DUMP_DEBUG);
    _trace_exit(
     $runtime_scope,
     {
      status => 'control',
      returned_defined => 0,
      return_ref => ref($eval_error) || '',
      return_size => undef,
     },
     DUMP_HIGH
    );
    die $eval_error
   }
   _call_runtime_ctx(
    'set_runtime_ctx_handler_failure',
    $runtime_ctx,
    stage => 'rule_handler_eval',
    summary => 'Rule handler execution failed',
    detail => $eval_error,
    rule_label => $label,
    handler_variant => $handler_variant,
    handler_source_label => $handler_source_label,
   );
   _trace_decision("rule_handler_eval:$label", 0, $eval_error, DUMP_NONE);
  } else {
   _trace_decision("rule_handler_eval:$label", 1, 'handler eval completed', DUMP_DEBUG);
  }
  _trace_exit(
   $runtime_scope,
   {
    returned_defined => defined($retv) ? 1 : 0,
    return_ref => ref($retv) || '',
    return_size => (ref($retv) eq 'ARRAY') ? scalar(@$retv) : undef,
   },
   DUMP_HIGH
  );
  return $retv
 }
}

#------------------------------------------------------------------------------
# Function: compile_spec_entry
# Purpose : Compile one parsed rule entry through staged RuleIR flow and return
#           a final (label, rule_info_hashref, top_rule?) tuple.
# Args    : ($einfo, $deps)
# Returns : ($label, $rule_info_hashref, $top_rule?) | empty on failure
#------------------------------------------------------------------------------
sub compile_spec_entry {
 my ($einfo, $deps) = @_;
 $deps = {} unless ref($deps) eq 'HASH';
 local $BACKEND = $deps->{backend};
 my $runtime_ctx = ref($deps->{runtime_ctx}) eq 'HASH' ? $deps->{runtime_ctx} : undef;
 LinkedSpec::OwnerDispatch::require_pkg_cb(__PACKAGE__, 'LinkedSpec::RuleIR', '_collect_rule_ir');

 my $trace_scope = _trace_enter('LinkedSpec::spec_entry', {
  token_count => (ref($einfo) eq 'ARRAY') ? scalar(@$einfo) : undef,
 }, DUMP_HIGH);

 my %info;
 my %handlers;
 my %recognition_shapes;

 if (_trace_should_dump(DUMP_HIGH)) {
  _trace_log_dump("=== SPEC ENTRY DUMP ===\n");
  _trace_log_dump(_dump_value($einfo));
  _trace_log_dump("=== END SPEC ENTRY DUMP ===\n");
 }

 my $rule_ir = LinkedSpec::RuleIR::_collect_rule_ir($einfo);
 $rule_ir->{source_id} = $deps->{source_id} if defined $deps->{source_id};
 LinkedSpec::RuleIR::_normalize_rule_ir_edges(
  $rule_ir,
  declared_rule_labels => $deps->{declared_rule_labels},
  declared_rule_slots => $deps->{declared_rule_slots},
 );
 my $rule_meta = LinkedSpec::RuleIR::_plan_rule_ir_meta($rule_ir);
 unless (LinkedSpec::RuleIR::_validate_rule_ir_or_exit($rule_ir, $rule_meta)) {
  _trace_exit($trace_scope, { status => 'error', stage => 'validate_rule_ir', label => $rule_ir->{label} }, DUMP_HIGH);
  return
 }
 $rule_ir->{function_registry} = $deps->{function_registry}
  if ref($deps->{function_registry}) eq 'HASH';

 LinkedSpec::OwnerDispatch::require_pkg_cb(__PACKAGE__, 'LinkedSpec::RuleIR::EmitContext', 'build_rule_ir_emit_context');
 my $emit_ctx = LinkedSpec::RuleIR::EmitContext::build_rule_ir_emit_context($rule_ir);
 $rule_meta->{action_rewriter} = $emit_ctx->{action_rewriter_meta};
 my $label = $emit_ctx->{label};
 # Malformed observation forms deliberately retain their source in lowering.
 # Validate their canonical events before eval can replace a portable policy
 # diagnostic with a generated-Perl syntax error. Real compile failures below
 # remain fatal, including failures in rules that are never invoked.
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::RecursiveObservationPolicy');
 my $observation_diagnostic = LinkedSpec::RecursiveObservationPolicy::validate_rule_metadata(
  $label, $rule_meta, $deps->{declared_rule_labels},
 );
 if (ref($observation_diagnostic) eq 'HASH') {
  _trace_exit($trace_scope, {status=>'error', stage=>'recursive_observation_policy', label=>$label}, DUMP_HIGH);
  die {
   type => 'compiler_pipeline',
   stage => 'recursive_observation_policy',
   summary => 'Recursive observation policy rejected the compiled rule table',
   detail => $observation_diagnostic->{code},
   rule_label => $label,
   %$observation_diagnostic,
  };
 }
 my $node_type = $emit_ctx->{node_type};
 my @REs = @{$emit_ctx->{REs}};
 my @ACODEs = @{$emit_ctx->{ACODEs}};
 my %BCODEs = %{$emit_ctx->{BCODEs}};
 my @BCALLs = @{$emit_ctx->{BCALLs}};
 my @dependency_refs = @{$emit_ctx->{DEPENDENCY_REFS}};
 my %ab_count = %{$emit_ctx->{ab_count}};

 # For AND rules: per-regex I-blocks are routed to and_icode_entries by RuleIR
 # (not acode_entries, to avoid MIXED_ACTIONS with bcode edges).  The emit context
 # preserves their structural slots alongside the legacy single-block handoff.
 my $and_icode = $emit_ctx->{and_icode};

 my $icode = $emit_ctx->{icode};
 my $ecode = $emit_ctx->{ecode};
 my $excode = $emit_ctx->{excode};
 my $itcode = $emit_ctx->{itcode};
 my $lxcode = $emit_ctx->{lxcode};
 my $lscode = $emit_ctx->{lscode};
 my $lecode = $emit_ctx->{lecode};

 # SPEC-FORMAT-TERSE.1.1.1 — auto-existing working variables: the emit context supplies
 # one `my $NAME`/`@NAME`/`%NAME` per wrapper-referenced working variable that is not
 # already declared (deduped against the lowered code + the @<label> accumulator). Inject
 # it into the preamble (after `my @<label>;`, before the I-code) so the variable is a
 # per-invocation lexical visible to every edge and lifecycle block — NOT inline per edge,
 # which would re-run each dispatch iteration and reset an accumulator. Empty for any spec
 # that already declares its working vars (declare path stays byte-identical).
 my $auto_var_decls = $emit_ctx->{auto_var_decls};
 my $auto_var_decl_code = (ref($auto_var_decls) eq 'ARRAY' && @$auto_var_decls)
  ? join("\n", @$auto_var_decls) . "\n"
  : '';
 my $actual_icode = $auto_var_decl_code . ($icode && "$icode;" || "");
 my $actual_ecode = $ecode && "$ecode;" || "";
 my $actual_excode = $excode && "$excode;" || "";
 my $actual_itcode = $itcode && "$itcode;" || "";

 my $capture_gaps = ref($rule_meta->{capture_gaps}) eq 'HASH'
  && $rule_meta->{capture_gaps}{enabled} ? 1 : 0;
 my $storage_name = $emit_ctx->{storage_name};
 my $handler_preamble = _build_handler_preamble($label, $actual_icode, $capture_gaps, $storage_name);
 my $handler = $handler_preamble;

 my $notvalid_lcodes = qr/^\s*$/o;
 my $default_without_edges = $node_type eq 'default' && !$ab_count{ACODE} && !$ab_count{BCODE};
 my $lifecycle_only_body = $default_without_edges && !@REs
  && ($lscode !~ $notvalid_lcodes || length($actual_excode)
   || $lxcode !~ $notvalid_lcodes || length($actual_ecode));
 my $local_regexes = $default_without_edges && @REs ? \@REs : undef;
 my $structural_lifecycle = LinkedSpec::RuleIR::_has_structural_lifecycle($rule_ir);
 my $or_rule_end = $node_type eq 'OR' && @{$rule_ir->{code_blocks}{ECODE}};
 my $repeated_choice = LinkedSpec::RuleIR::_is_repeated_choice_mode($node_type);
 my $rep_local_regexes = $rule_meta->{handler_variant} eq 'REP_ACODE'
  && @REs && !$ab_count{ACODE} && !$ab_count{BCODE} ? \@REs : undef;
 if ($lifecycle_only_body || $local_regexes || $structural_lifecycle || $rep_local_regexes
     || $ab_count{ACODE} || $ab_count{BCODE} || defined($and_icode)
     || $lxcode !~ $notvalid_lcodes || $lscode !~ $notvalid_lcodes || $lecode !~ $notvalid_lcodes) {
  my $actual_lxcode = $lxcode && "$lxcode;" || "";
  my $actual_lscode = $lscode && "$lscode;" || "";
  my $actual_lecode = $lecode && "$lecode;" || "";
  my %variant_args = (
   label          => $label,
   storage_name   => $storage_name,
   node_type      => $node_type,
   rep_min        => $rule_meta->{rep_min},
   rep_max        => $rule_meta->{rep_max},
   acodes_ref     => \@ACODEs,
   bcodes_ref     => \%BCODEs,
   bcalls_ref     => \@BCALLs,
   ab_count_ref   => \%ab_count,
   dependency_refs => \@dependency_refs,
   entry_only_acode_indices => [
    grep { $rule_ir->{acode_entries}[$_]{entry_only_call} }
     0 .. $#{$rule_ir->{acode_entries}}
   ],
   regex_count    => $rule_meta->{regex_count},
   and_icode      => $and_icode,
   and_icode_slots => $emit_ctx->{and_icode_slots},
   source_preamble => $actual_icode,
   actual_lxcode  => $actual_lxcode,
   actual_lscode  => $actual_lscode,
   actual_lecode  => $actual_lecode,
   actual_ecode   => $actual_ecode,
   actual_excode  => $actual_excode,
   actual_itcode  => $actual_itcode,
   capture_gaps   => $capture_gaps,
   lifecycle_only_body => $lifecycle_only_body,
   local_regexes => $local_regexes,
   structural_lifecycle => $structural_lifecycle,
   or_rule_end => $or_rule_end,
   or_local_regexes => $structural_lifecycle && $or_rule_end ? \@REs : undef,
   rep_local_regexes => $rep_local_regexes,
   choice_entry_regexes => ($node_type eq 'OR' || $repeated_choice) && @REs > 1 ? \@REs : undef,
   recognition_shapes => \%recognition_shapes,
  );
  my $variants = _build_handler_variants(
   %variant_args,
   cursor_policy => $rule_meta->{cursor_policy} // 'seek',
  );
  %handlers = %$variants if ref($variants) eq 'HASH';
 }

 if(@REs) {
  $info{re}      = [@REs];
 }

 my $selected_handler_variant = _select_handler_variant($rule_meta, \%handlers);
 if (defined $selected_handler_variant) {
  $handler .= $handlers{$selected_handler_variant} || '';
 } elsif ($default_without_edges && !@REs && @{$rule_ir->{code_blocks}{ICODE}}) {
  # Entry statements leave the rule value unset when they fall through.
  $handler .= "\n return undef;\n";
 }
 $rule_meta->{selected_handler_variant} = $selected_handler_variant // '<none>';
 if (ref($__ls_recognition_handler_shapes) eq 'HASH') {
  my $shape = {kind => 'none'};
  $shape = $recognition_shapes{$selected_handler_variant} if defined $selected_handler_variant;
  $__ls_recognition_handler_shapes->{$label} = $shape;
 }

 if ($BACKEND && $BACKEND eq 'json') {
  $info{handler_json} = $handler;
 } else {
  my $external_handler = $handler;
  $external_handler =~ s/&\{\$\$descr\{spec\}\{(\w+)\}\{handler\}\}/&{\$\$descr{spec}{$1}}/g;
  my $key = LinkedSpec::PerlRuleLabel::source_key($label);
  _call_runtime_ctx('emit_runtime_ctx_parser_source_line', $runtime_ctx, "\n $key => sub {\n$external_handler\n },\n");

  $info{handler} = _build_runtime_handler(
   label => $label,
   handler => $handler,
   rule_meta => $rule_meta,
   runtime_ctx => $runtime_ctx,
  );
 }
 $info{dependency_refs} = [@dependency_refs];
 $info{meta} = $rule_meta;

 if (_trace_should_dump(DUMP_HIGH)) {
  _trace_log_dump("\n=== RULE INFO DUMP for $label ===\n");
  _trace_log_dump(_dump_value(\%info));
  _trace_log_dump("=== END RULE INFO DUMP for $label ===\n");
  _trace_log_dump("=== HANDLER DUMP for $label ===\n");
 _trace_log_dump("{\n$handler\n}\n");
 _trace_log_dump("=== END HANDLER DUMP for $label ===\n");
 }
 if (defined $rule_ir->{top_rule}) {
  _call_runtime_ctx('set_runtime_ctx_top_rule', $runtime_ctx, $rule_ir->{top_rule});
 }
 _trace_exit($trace_scope, { status => 'ok', label => $label, handler_variant => $rule_meta->{selected_handler_variant} }, DUMP_HIGH);

 return ($label, \%info, $rule_ir->{top_rule})
}

1;
