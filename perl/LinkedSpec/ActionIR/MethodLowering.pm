package LinkedSpec::ActionIR::MethodLowering;

use 5.010;
BEGIN {
 require File::Basename;
 my $module_dir = (File::Basename::fileparse(__FILE__))[1];
 my $linked_spec_dir = File::Basename::dirname($module_dir);
 my $perl_root = File::Basename::dirname($linked_spec_dir);
 unshift @INC, $perl_root unless grep { defined($_) && $_ eq $perl_root } @INC;
}
use LinkedSpec::OwnerDispatch ();
use LinkedSpec::ActionIR::Trace ();
use LinkedSpec::ActionIR::BoundaryLabels ();
use LinkedSpec::ActionIR::ValueExpr ();
use LinkedSpec::Numeric ();
use LinkedSpec::ScalarText ();
use LinkedSpec::UnicodeCaseMapping ();
use LinkedSpec::UnicodeXIDContinue ();

use constant ACTIONIR_TRACE_OWNER => 'method_lowering';

our $_set_value_input;

sub _trace_method_decision {
 my (%args) = @_;
 return LinkedSpec::ActionIR::Trace::decision(
  owner => ACTIONIR_TRACE_OWNER,
  phase => $args{phase},
  label => $args{label},
  decision => $args{decision},
  taken => $args{taken},
  context => $args{context},
 );
}

sub _trace_method_enter {
 my ($phase, $label, $details) = @_;
 return LinkedSpec::ActionIR::Trace::enter(
  package => __PACKAGE__,
  owner => ACTIONIR_TRACE_OWNER,
  phase => $phase,
  label => $label,
  details => $details,
 );
}

sub _trace_method_exit {
 my ($scope, $details) = @_;
 return LinkedSpec::ActionIR::Trace::exit_scope($scope, $details);
}

sub _trace_method_finish {
 my ($scope, $phase, $label, $result, $decision, $context) = @_;
 _trace_method_decision(
  phase => $phase,
  label => $label,
  decision => $decision,
  taken => defined($result) ? 1 : 0,
  context => $context,
 );
 _trace_method_exit($scope, { status => defined($result) ? 'ok' : 'undef', decision => $decision });
 return $result
}

sub _method_value_helper_family {
 my ($method) = @_;
 return 'unknown' unless defined($method) && length($method);
 return 'control' if $method eq 'if' || $method eq 'switch';
 return 'rule_call' if $method eq 'call';
 return 'inter_match_gap' if $method =~ /^(?:entry_slot|gap_span|gap_text|gap_kind)$/o;
 return 'input' if $method =~ /^input_/o || $method =~ /^cursor_/o;
 return 'entry_match' if $method =~ /^(?:entry_|match_)/o;
 return 'string' if $method =~ /^(?:trim|lowercase|uppercase|length|substr|replace_substr|rm_prefix|rm_suffix|cat|str_|starts_with|ends_with|contains_substr|matches|coalesce|coalesce_nonempty)$/o;
 return 'numeric' if defined(_numeric_word_alias_helper_name($method)) || $method =~ /^num_/o;
 return 'array' if $method =~ /^(?:array|copy|flat|flat_array|count|first|last|drop_front|take|slice|take_last|drop_back|concat_arrays|split|split_tagged_records|sorted|reversed|contains|index_of|split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match|join_values|entry_groups|match_groups)$/o;
 return 'hash' if $method =~ /^(?:hash|flat_hash|count_keys|sorted_keys|sorted_values|has_key|merge_hash|set_key|rename_key|drop_keys|pick_keys|entry_map|entry_named_map|match_map|match_named_map)$/o;
 return 'capture' if $method =~ /^(?:capture|start_capture|mark_|clear_mark)/o;
 return 'flow' if $method =~ /^(?:is_empty|is_nonempty|is_defined|is_undefined|and|or|not|eq|ne|gt|ge|lt|le)$/o;
 return 'unknown'
}

sub _runtime_logical_string_literal {
 my ($value) = @_;
 $value = '' unless defined $value;
 $value =~ s/\\/\\\\/g;
 $value =~ s/'/\\'/g;
 return "'$value'"
}

sub _runtime_helper_arity_expr {
 my ($helper, $actual, $expected, $deps) = @_;
 my $rule_label = ref($deps) eq 'HASH' ? ($deps->{rule_label} // '') : '';
 return 'do { require LinkedSpec::RuntimeDiagnosticOutput; '
  .'LinkedSpec::RuntimeDiagnosticOutput::helper_arity_mismatch('
  .'$descr, '
  ._runtime_logical_string_literal($rule_label).', '
  ._runtime_logical_string_literal($helper).', '
  .(0 + $actual).', '
  ._runtime_logical_string_literal($expected)
  .') }'
}

sub _runtime_logical_arity_expr {
 my ($helper, $actual, $deps) = @_;
 my $expected = ($helper eq 'not')
  ? 'exactly 1 positional argument'
  : 'at least 1 positional argument';
 return _runtime_helper_arity_expr($helper, $actual, $expected, $deps)
}

sub _input_slice_arity_error_expr {
 my ($args, $deps) = @_;
 my $positional = grep {
  my $source = ref($_) eq 'HASH' ? ($_->{source} // '') : $_;
  # Colon-keyword arguments are raw nodes in the current Perl AST.
  !defined($source) || $source !~ /\A\s*[A-Za-z_]\w*\s*:(?!:)/o;
 } @$args;
 return undef if @$args == 2 && $positional == 2;
 return _runtime_helper_arity_expr('input_slice', $positional,
  'exactly 2 positional arguments', $deps)
}

sub _runtime_logical_evaluate_expr {
 my ($helper, $value_exprs) = @_;
 my @evaluation = map {
  'push @{$__ls_logical_values}, scalar('.$_ .');'
 } @{$value_exprs || []};
 return 'do { require LinkedSpec::RuntimeLogical; '
  .'my $__ls_logical_values = []; '
  .join(' ', @evaluation).' '
  .'LinkedSpec::RuntimeLogical::evaluate('
  ._runtime_logical_string_literal($helper).', $__ls_logical_values) }'
}

sub _runtime_typed_truthiness_expr {
 my ($value_expr) = @_;
 return undef unless defined($value_expr) && length($value_expr);
 return 'do { require LinkedSpec::RuntimeLogical; '
  .'LinkedSpec::RuntimeLogical::truthy('.$value_expr.') }'
}

#------------------------------------------------------------------------------
# Package : LinkedSpec::ActionIR::MethodLowering
# Purpose : ActionIR owner for method/value/assignment/return lowering and the
#           default callback map that exposes those helpers to active callers.
#------------------------------------------------------------------------------

#------------------------------------------------------------------------------
# Function: default_deps_for_package
# Purpose : Build the default callback map exported by this owner for active
#           ActionIR lowering callers.
# Args    : ($pkg)
# Returns : hashref dependency map
#------------------------------------------------------------------------------
sub default_deps_for_package {
 my ($pkg) = @_;
 my $deps = LinkedSpec::OwnerDispatch::build_dep_map(
  __PACKAGE__,
  $pkg,
  [
   'trim_action_ir_value',
   'split_declare_symbol_names',
   'parse_declare_binding_entry',
   'lower_declare_initializer_expr',
   'parse_method_function_expr',
   'normalize_method_args_with_optional_scope',
   'lower_direct_nested_access_value_expr',
   'extract_array_symbol_name',
   'extract_hash_symbol_name',
   'extract_scalar_symbol_name',
   'lower_scalar_access_key_expr',
   'lower_primitive_literal_expr',
   'infer_scalar_container_kind',
   'split_top_level_csv',
   'split_action_ir_statements',
   'lower_array_pipeline_expr',
   'lower_assignment_source_expr',
   'lower_flow_composite_expr',
   'strip_literal_delimiters',
  ],
 );
 # Both the target and the actual definition-owned reference must match.
 # Keep public map/callback identities and cold require-only behavior intact.
 if (defined($pkg) && !ref($pkg) && $pkg eq 'LinkedSpec::RuleIR::EmitContext'
  && defined &LinkedSpec::RuleIR::EmitContext::_register_builtin_method_emission_callback) {
  LinkedSpec::RuleIR::EmitContext::_register_builtin_method_emission_callback($_)
   for values %$deps;
 }
 return $deps
}

# Keep caller maps and public callback fields intact. This private lexical
# binding forwards the retained callback with native argument aliases/context.
# Require-only callers stay lazy while the emission channel is absent.
sub _bind_emission_dependency {
 my ($callback) = @_;
 return sub {
  return LinkedSpec::ActionIR::SourceEmissions::_invoke_emission_dependency($callback, @_)
   if defined &LinkedSpec::ActionIR::SourceEmissions::_invoke_emission_dependency;
  return $callback->(@_)
 }
}

#------------------------------------------------------------------------------
# Function: _declare_sigil_for_type
# Purpose : Map canonical declaration type name to Perl declaration sigil.
# Args    : ($type, $deps)
# Returns : sigil scalar or undef
#------------------------------------------------------------------------------
sub _declare_sigil_for_type {
 my ($type, $deps) = @_;
 return '@' if defined($type) && $type eq 'array';
 return '$' if defined($type) && $type eq 'scalar';
 return '%' if defined($type) && $type eq 'hash';
 return undef
}

#------------------------------------------------------------------------------
# Function: _infer_direct_shape_literal_kind
# Purpose : Classify an accepted direct [] / {} DSL value literal as an array or
#           hash source. This delegates acceptance to _lower_method_value_expr so
#           target inference cannot drift from shape-literal value lowering.
# Args    : ($expr, $deps)
# Returns : 'array', 'hash', or undef
#------------------------------------------------------------------------------
sub _infer_direct_shape_literal_kind {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 return undef unless defined $expr;
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed) >= 2;

 my $open = substr($trimmed, 0, 1);
 my $close = $open eq '[' ? ']' : $open eq '{' ? '}' : undef;
 return undef unless defined($close) && substr($trimmed, -1, 1) eq $close;

 my $lowered = _lower_method_value_expr($trimmed, $deps);
 return undef unless defined($lowered) && length($lowered);
 return 'array' if $open eq '[' && $lowered =~ /^\[.*\]$/s;
 return 'hash'  if $open eq '{' && $lowered =~ /^\{.*\}$/s;
 return undef
}

sub _infer_assignment_source_container_kind {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');
 my $bare_symbol_kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
  ? $deps->{bare_symbol_kind}
  : sub { return undef };

 my $direct_kind = _infer_direct_shape_literal_kind($expr, $deps);
 return $direct_kind if defined($direct_kind);

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $call = $parse_method_function_expr->($trimmed);
 return undef unless $call;
 my $method = $call->{method} // '';
 return 'array' if $method =~ /^(?:array|flat_array|sorted|reversed|sorted_keys|sorted_values|drop_front|take|slice|take_last|drop_back|concat_arrays|split|split_tagged_records|split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match|entry_groups|match_groups)$/o;
 return 'hash' if $method =~ /^(?:hash|flat_hash|merge_hash|set_key|rename_key|drop_keys|pick_keys|entry_map|entry_named_map|match_map|match_named_map)$/o;

 if ($method eq 'flat') {
  my $args = $normalize_method_args_with_optional_scope->($call->{args} || [], 1, 1);
  return undef unless $args;
  return _infer_assignment_source_container_kind($args->[0], $deps);
 }

 if ($method eq 'copy') {
  my $args = $normalize_method_args_with_optional_scope->($call->{args} || [], 1, 1);
  return undef unless $args;
  my $inner = $trim_action_ir_value->($args->[0]);
  return undef unless defined($inner) && length($inner);
  return 'array' if $inner =~ /^array\s*\(/o;
  return 'hash' if $inner =~ /^hash\s*\(/o;
  if ($inner =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
   my $kind_callback = ref($bare_symbol_kind) eq 'CODE' ? $bare_symbol_kind : sub { return $bare_symbol_kind->(@_) };
   my $kind = _bind_emission_dependency($kind_callback)->($1);
   return $kind if defined($kind) && ($kind eq 'array' || $kind eq 'hash');
   return undef;
  }
  return _infer_assignment_source_container_kind($inner, $deps);
 }
 return undef
}

sub _lower_value_binding_source_expr {
 my ($expr, $deps, $value_ast) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $lower_assignment_source_expr = $require_dep->('lower_assignment_source_expr');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 # Retain the prior canonical raw fallback for malformed boundary RHS values.
 # Re-entering the bound assignment callback would lose the source guard.
 return $trimmed if ref($deps) eq 'HASH' && $deps->{__actionir_boundary_source_fallback};

 my $bare_scalar_read = _lower_source_slot_bare_scalar_read_expr($trimmed, $deps);
 return $bare_scalar_read if defined($bare_scalar_read) && length($bare_scalar_read);

 my $value_expr = _lower_method_value_expr($trimmed, $deps, $value_ast);
 if (defined($value_expr) && length($value_expr) && $value_expr ne $trimmed) {
  my $container_kind = _infer_assignment_source_container_kind($trimmed, $deps);
  return '['.$value_expr.']'
   if defined($container_kind) && $container_kind eq 'array' && $value_expr =~ /^\s*\@/s;
  return '{'.$value_expr.'}'
   if defined($container_kind) && $container_kind eq 'hash' && $value_expr =~ /^\s*\%/s;
  return $value_expr;
 }

 return $lower_assignment_source_expr->($trimmed)
}

sub _extract_outer_brace_payload {
 my ($expr, $trim_action_ir_value) = @_;
 return undef unless defined $expr;
 my $trimmed = _bind_emission_dependency(ref($trim_action_ir_value) eq 'CODE' ? $trim_action_ir_value : sub { return $trim_action_ir_value->(@_) })->($expr);
 return undef unless defined($trimmed) && length($trimmed) >= 2;
 return undef unless substr($trimmed, 0, 1) eq '{';

 my $depth = 0;
 my $in_single_quote = 0;
 my $in_double_quote = 0;
 my $escape_next = 0;
 my $len = length($trimmed);
 for (my $idx = 0; $idx < $len; ++$idx) {
  my $char = substr($trimmed, $idx, 1);
  if ($in_single_quote) {
   if ($escape_next) { $escape_next = 0; }
   elsif ($char eq '\\') { $escape_next = 1; }
   elsif ($char eq "'") { $in_single_quote = 0; }
   next;
  }
  if ($in_double_quote) {
   if ($escape_next) { $escape_next = 0; }
   elsif ($char eq '\\') { $escape_next = 1; }
   elsif ($char eq '"') { $in_double_quote = 0; }
   next;
  }
  if ($char eq "'") { $in_single_quote = 1; next; }
  if ($char eq '"') { $in_double_quote = 1; next; }
  if ($char eq '{') { ++$depth; next; }
  if ($char eq '}') {
   --$depth if $depth > 0;
   return undef if $depth == 0 && $idx != $len - 1;
  }
 }
 return undef unless $depth == 0 && substr($trimmed, -1, 1) eq '}';
 return substr($trimmed, 1, $len - 2)
}

sub _has_top_level_fat_arrow {
 my ($text) = @_;
 return 0 unless defined $text;

 my $paren_depth = 0;
 my $brace_depth = 0;
 my $bracket_depth = 0;
 my $in_single_quote = 0;
 my $in_double_quote = 0;
 my $escape_next = 0;
 my $len = length($text);
 for (my $idx = 0; $idx < $len; ++$idx) {
  my $char = substr($text, $idx, 1);
  if ($in_single_quote) {
   if ($escape_next) { $escape_next = 0; }
   elsif ($char eq '\\') { $escape_next = 1; }
   elsif ($char eq "'") { $in_single_quote = 0; }
   next;
  }
  if ($in_double_quote) {
   if ($escape_next) { $escape_next = 0; }
   elsif ($char eq '\\') { $escape_next = 1; }
   elsif ($char eq '"') { $in_double_quote = 0; }
   next;
  }
  if ($char eq "'") { $in_single_quote = 1; next; }
  if ($char eq '"') { $in_double_quote = 1; next; }
  if ($char eq '(') { ++$paren_depth; next; }
  if ($char eq ')') { --$paren_depth if $paren_depth > 0; next; }
  if ($char eq '{') { ++$brace_depth; next; }
  if ($char eq '}') { --$brace_depth if $brace_depth > 0; next; }
  if ($char eq '[') { ++$bracket_depth; next; }
  if ($char eq ']') { --$bracket_depth if $bracket_depth > 0; next; }
  next unless $paren_depth == 0 && $brace_depth == 0 && $bracket_depth == 0;
  return 1 if $char eq '=' && $idx + 1 < $len && substr($text, $idx + 1, 1) eq '>';
  if ($char eq ':') {
   my $prev = $idx > 0 ? substr($text, $idx - 1, 1) : '';
   my $next = $idx + 1 < $len ? substr($text, $idx + 1, 1) : '';
   return 1 unless $prev eq ':' || $next eq ':';
  }
 }
 return 0
}

#------------------------------------------------------------------------------
# Function: _lower_typed_declare_statement
# Purpose : Lower typed declaration methods into canonical Perl declaration
#           statements (`my @x`, `my $y`, `my %z`).
# Args    : ($type, $entries_or_names, $deps)
# Returns : lowered statement string or undef
#------------------------------------------------------------------------------
sub _lower_typed_declare_statement {
 my ($type, $entries_or_names, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $split_declare_symbol_names = $require_dep->('split_declare_symbol_names');
 my $parse_declare_binding_entry = $require_dep->('parse_declare_binding_entry');
 my $lower_declare_initializer_expr = $require_dep->('lower_declare_initializer_expr');

 my $sigil = _declare_sigil_for_type($type, $deps);
 return undef unless defined $sigil;
 my @entries;
 if (ref($entries_or_names) eq 'ARRAY') {
  @entries = @$entries_or_names;
 } else {
  my $names = $split_declare_symbol_names->($entries_or_names);
  return undef unless $names && @$names;
  @entries = @$names;
 }
 return undef unless @entries;

 my @decls;
 foreach my $entry (@entries) {
  my $binding = $parse_declare_binding_entry->($entry);
  return undef unless $binding && $binding->{name};

  my $decl = "my ${sigil}$binding->{name}";
  if (defined $binding->{init}) {
   my $init_expr = $lower_declare_initializer_expr->($type, $binding->{init});
   return undef unless defined($init_expr) && length($init_expr);
   $decl .= " = $init_expr";
  }
  push @decls, $decl;
 }
 return join '; ', @decls
}

#------------------------------------------------------------------------------
# Function: _normalize_method_tag_expr
# Purpose : Normalize method tag atoms into Perl string expressions.
# Args    : ($tag, $deps)
# Returns : Perl expression string or undef
#------------------------------------------------------------------------------
sub _normalize_method_tag_expr {
 my ($tag, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 return undef unless defined $tag;
 $tag = $trim_action_ir_value->($tag);
 return undef unless defined($tag) && length($tag);
 return $tag if $tag =~ /^\".*\"$/s || $tag =~ /^'.*'$/s;
 return "\"$tag\"" if $tag =~ /^\w+$/o;
 return $tag
}

# Both text split helpers use the same host boundary policy. Inputs here are
# already-lowered Perl expressions; regex literals retain their authored flags.
sub _emit_split_value_expr {
 my ($source_expr, $delimiter_expr, $is_regex_literal) = @_;
 if ($is_regex_literal) {
  return 'do { my $__ls_split_value = '.$source_expr.'; defined($__ls_split_value) ? [split '.$delimiter_expr.', $__ls_split_value, -1] : [] }';
 }
 return 'do { my $__ls_split_value = '.$source_expr.'; my $__ls_split_delimiter = '.$delimiter_expr.'; (defined($__ls_split_value) && defined($__ls_split_delimiter)) ? [split /\Q$__ls_split_delimiter\E/, $__ls_split_value, -1] : [] }';
}

sub _lower_inline_value_branch_payload_expr {
 my ($expr, $deps) = @_;
 # A parent's same-expression recursion fence must not suppress typed lowering
 # of a smaller child operand, including its block-local early returns.
 my $value_deps = ref($deps) eq 'HASH' ? { %$deps } : {};
 delete $value_deps->{__actionir_ast_value_lowering_compat_bridge};
 my $payload_expr = _lower_return_payload_expr($expr, $value_deps);
 return undef unless defined($payload_expr) && length($payload_expr);
 return $payload_expr
}

sub _lower_eager_block_key_expr {
 my ($source, $deps) = @_;
 return undef unless defined($source) && $source =~ /\A\s*\{/s;
 my $node = _parse_method_value_ast_expr($source, $deps);
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'block_value';
 return _lower_inline_value_branch_payload_expr($source, $deps)
}

sub _lower_inline_switch_case_value_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 return undef unless defined $expr;
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 # SPEC-FORMAT-TERSE.15.2.3 — inline value switch shares the statement-switch
 # case-label rule: a bare label is a literal tag, not a variable read. Branch
 # payloads still use normal value-position lowering.
 if ($trimmed =~ /^\w+$/o && $trimmed !~ /^(?:true|false)$/o) {
  return _normalize_method_tag_expr($trimmed, $deps);
 }

 return _lower_inline_value_branch_payload_expr($trimmed, $deps)
}

sub _lower_inline_if_value_expr {
 my ($method_call, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');

 return undef unless ref($method_call) eq 'HASH' && ($method_call->{method} // '') eq 'if';
 my $effective_args = $method_call->{args} || [];
 return undef unless ref($effective_args) eq 'ARRAY' && @$effective_args >= 2;

 # Conditions are value expressions too: lower typed literals and eager blocks
 # through the same owner as payloads before testing their truthiness.
 my $cond_expr = _lower_inline_value_branch_payload_expr($effective_args->[0], $deps);
 return undef unless defined($cond_expr) && length($cond_expr);
 $cond_expr = _runtime_typed_truthiness_expr($cond_expr);
 my $then_expr = _lower_inline_value_branch_payload_expr($effective_args->[1], $deps);
 return undef unless defined($then_expr) && length($then_expr);

 my @clauses = ('if ('.$cond_expr.') { $__ls_if_value = '.$then_expr.'; }');
 my $else_seen = 0;
 for (my $idx = 2; $idx < @$effective_args; ++$idx) {
  my $arg = $effective_args->[$idx];
  my $branch_call = $parse_method_function_expr->($arg);
  my $branch_method = $branch_call ? ($branch_call->{method} // '') : '';

  if ($branch_method eq 'elseif') {
   return undef if $else_seen;
   my $branch_args = $normalize_method_args_with_optional_scope->($branch_call->{args} || [], 2, 2);
   return undef unless $branch_args;
   my $branch_cond = _lower_inline_value_branch_payload_expr($branch_args->[0], $deps);
   return undef unless defined($branch_cond) && length($branch_cond);
   $branch_cond = _runtime_typed_truthiness_expr($branch_cond);
   my $branch_value = _lower_inline_value_branch_payload_expr($branch_args->[1], $deps);
   return undef unless defined($branch_value) && length($branch_value);
   push @clauses, 'elsif ('.$branch_cond.') { $__ls_if_value = '.$branch_value.'; }';
   next;
  }

  if ($branch_method eq 'else') {
   return undef if $else_seen;
   my $branch_args = $normalize_method_args_with_optional_scope->($branch_call->{args} || [], 1, 1);
   return undef unless $branch_args;
   my $branch_value = _lower_inline_value_branch_payload_expr($branch_args->[0], $deps);
   return undef unless defined($branch_value) && length($branch_value);
   push @clauses, 'else { $__ls_if_value = '.$branch_value.'; }';
   $else_seen = 1;
   next;
  }

  return undef if $else_seen || $idx != $#$effective_args;
  my $fallback_value = _lower_inline_value_branch_payload_expr($arg, $deps);
  return undef unless defined($fallback_value) && length($fallback_value);
  push @clauses, 'else { $__ls_if_value = '.$fallback_value.'; }';
  $else_seen = 1;
 }

 return 'do { my $__ls_if_value; '.join(' ', @clauses).' $__ls_if_value }'
}

sub _lower_inline_switch_value_expr {
 my ($method_call, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');

 return undef unless ref($method_call) eq 'HASH' && ($method_call->{method} // '') eq 'switch';
 my $effective_args = $method_call->{args} || [];
 return undef unless ref($effective_args) eq 'ARRAY' && @$effective_args >= 1;

 my $switch_expr = _lower_inline_value_branch_payload_expr($effective_args->[0], $deps);
 return undef unless defined($switch_expr) && length($switch_expr);

 my @statements = (
  'my $__ls_switch_source = '.$switch_expr.';',
  'my $__ls_switch_value;',
  'my $__ls_switch_done = 0;',
 );
 my $default_seen = 0;
 for (my $idx = 1; $idx < @$effective_args; ++$idx) {
  my $branch_call = $parse_method_function_expr->($effective_args->[$idx]);
  return undef unless $branch_call;
  my $branch_method = $branch_call->{method} // '';

  if ($branch_method eq 'case') {
   return undef if $default_seen;
   my $branch_args = $normalize_method_args_with_optional_scope->($branch_call->{args} || [], 2, 2);
   return undef unless $branch_args;
   my $case_expr = _lower_inline_switch_case_value_expr($branch_args->[0], $deps);
   return undef unless defined($case_expr) && length($case_expr);
   my $branch_value = _lower_inline_value_branch_payload_expr($branch_args->[1], $deps);
   return undef unless defined($branch_value) && length($branch_value);
   push @statements,
    'if (!$__ls_switch_done) { my $__ls_switch_case = '.$case_expr.'; if ((defined($__ls_switch_source) ? $__ls_switch_source : "") eq (defined($__ls_switch_case) ? $__ls_switch_case : "")) { $__ls_switch_value = '.$branch_value.'; $__ls_switch_done = 1; } }';
   next;
  }

  if ($branch_method eq 'default') {
   return undef if $default_seen;
   my $branch_args = $normalize_method_args_with_optional_scope->($branch_call->{args} || [], 1, 1);
   return undef unless $branch_args;
   my $branch_value = _lower_inline_value_branch_payload_expr($branch_args->[0], $deps);
   return undef unless defined($branch_value) && length($branch_value);
   push @statements,
    'if (!$__ls_switch_done) { $__ls_switch_value = '.$branch_value.'; $__ls_switch_done = 1; }';
   $default_seen = 1;
   next;
  }

  return undef;
 }

 push @statements, '$__ls_switch_value';
 return 'do { '.join(' ', @statements).' }'
}

sub _lower_block_value_component_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
 return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $lower_primitive_literal_expr = $require_dep->('lower_primitive_literal_expr');
 my $lower_flow_composite_expr = $require_dep->('lower_flow_composite_expr');
 my $lower_direct_nested_access_value_expr = $require_dep->('lower_direct_nested_access_value_expr');

 return undef unless defined $expr;
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $block = _lower_block_value_expr($trimmed, $deps);
 return $block if defined($block) && length($block);

 my $bare_scalar_read = _lower_source_slot_bare_scalar_read_expr($trimmed, $deps);
 return $bare_scalar_read if defined($bare_scalar_read) && length($bare_scalar_read);

 my $literal = $lower_primitive_literal_expr->($trimmed);
 return $literal if defined($literal);

 my $direct_access = $lower_direct_nested_access_value_expr->($trimmed);
 return $direct_access if defined($direct_access) && length($direct_access);

 my $lowered = _lower_method_value_expr($trimmed, $deps);
 return undef unless defined($lowered) && length($lowered);
 return $lowered if $lowered ne $trimmed;
 return $lowered if $trimmed =~ /^\s*(?:\[\s*\]|\{\s*\})\s*$/s;
 return $lowered if $trimmed =~ /^\s*[\[\{]/s && $lowered =~ /^\s*[\[\{]/s;
 return undef
}

sub _named_mark_write_statement_method {
 my ($source) = @_;
 return undef unless defined($source);
 state $methods = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_named_mark_write_statement_method_re');
 my ($method) = $source =~ /\A\s*($methods)\s*\(/o;
 return $method
}

sub _lower_named_mark_write_statement {
 my ($source, $deps) = @_;
 my $method = _named_mark_write_statement_method($source);
 return undef unless defined($method);
 return _actionir_ast_unsupported_helper_expr($method)
  if _parser_state_helper_is_forbidden_in_function($method, $deps);
 my $parse = ref($deps) eq 'HASH' ? $deps->{parse_method_function_expr} : undef;
 die "missing dependency callback 'parse_method_function_expr' for mark statement"
  unless ref($parse) eq 'CODE';
 my $call = _bind_emission_dependency($parse)->($source);
 return _actionir_ast_unsupported_helper_expr($method) unless $call;
 my $arity = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_named_mark_write_statement_arity', $method);
 my $args = $call->{args} || [];
 return _actionir_ast_unsupported_helper_expr($method) unless @$args == $arity;
 my $label = ref($deps) eq 'HASH' ? $deps->{rule_label} : undef;
 return _actionir_ast_unsupported_helper_expr($method) unless defined($label) && !ref($label);
 my @words = map { my $word = $_; $word =~ s/\A\s+|\s+\z//g; $word } @$args;
 if (!grep { !/\A\w+\z/o } @words) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_named_mark_write_statement_expr',
   $label, $method, @words);
 }
 my $names = _lower_mark_name_arguments($args, $deps);
 return _actionir_ast_unsupported_helper_expr($method) unless $names;
 my $body = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_named_mark_write_statement_body_expr',
  $label, $method, map { '$__ls_named_mark_values['.$_.']' } 0..$#$names);
 return _mark_name_arguments_expr($method, $names, $body)
}

sub _lower_block_side_effect_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
 return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');

 return undef unless defined $expr;
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 my $ast_assign_lowered = _lower_ast_call_statement($trimmed, 'set', $deps);
 return $ast_assign_lowered if defined($ast_assign_lowered) && length($ast_assign_lowered);

 my $call = $parse_method_function_expr->($trimmed);
 return undef if $call && ($call->{method} // '') eq 'return';
 my $input_mark = _lower_named_mark_write_statement($trimmed, $deps);
 return $input_mark if defined($input_mark);
 if ($call && $trimmed =~ /\A(?:start_capture_slice|capture_slice_here)\s*\(\s*\)\z/o) {
  return _actionir_ast_unsupported_helper_expr($call->{method})
   if _parser_state_helper_is_forbidden_in_function($call->{method}, $deps);
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_anonymous_capture_reset_statement_expr',
   $call->{method},
  );
 }

 for my $lowerer (
  \&_lower_scalar_assignment_operator_statement,
  \&_lower_array_append_operator_statement,
  \&_lower_array_end_mutation_method_statement,
  \&_lower_hash_index_assignment_operator_statement,
  \&_lower_set_key_statement,
  \&_lower_push_statement,
 ) {
  my $lowered = _bind_emission_dependency($lowerer)->($trimmed, $deps);
  return $lowered if defined($lowered) && length($lowered);
 }

 if ($call && (($call->{method} // '') eq 'set') && $trimmed =~ /^\s*set\s*\(/o) {
  my $args = $normalize_method_args_with_optional_scope->($call->{args} || [], 2, 2);
  return undef unless $args;
  my $lowered = _lower_assign_statement($args->[0], $args->[1], $deps);
  return $lowered if defined($lowered) && length($lowered);
 }

 return _lower_block_value_component_expr($trimmed, $deps)
}

sub _lower_recognition_intrinsic_ast {
 my ($node, $deps, $statement) = @_;
 return undef unless ref($node) eq 'HASH';
 my $target;
 if (($node->{kind} // '') eq 'assign_scalar') {
  $target = $node->{name};
  $node = $node->{value};
 }
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
 my $method = $node->{name} // '';
 return undef unless $method =~ /\A(?:recognition_checkpoint|recognize_once|recognition_commit|recognition_rollback)\z/;
 my $reject = sub { return _actionir_ast_unsupported_helper_expr($method) };
 return $reject->() if _user_function_body_is_active($deps)
  || (ref($deps) eq 'HASH' && $deps->{__codeblock_scoped_value_present});
 my $args = $node->{args};
 my $arity = $method eq 'recognition_checkpoint' ? 0 : $method eq 'recognize_once' ? 2 : 1;
 return $reject->() unless ref($args) eq 'ARRAY' && @$args == $arity && !$node->{trailing_block_arg};
 my $bound = defined($target) && !ref($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/;
 return $reject->() if defined($target) && !$bound;
 my $valid_target = $method eq 'recognition_rollback' ? ($statement && !$bound)
  : $method eq 'recognize_once' ? 1 : $bound;
 return $reject->() unless $valid_target;
 my $token = $method eq 'recognition_checkpoint' ? $target
  : ref($args->[0]) eq 'HASH' && ($args->[0]{kind} // '') eq 'variable' ? $args->[0]{name} : undef;
 return $reject->() unless defined($token) && $token =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/;
 my $callee;
 if ($method eq 'recognize_once') {
  my $call = $args->[1];
  if (ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call' && ($call->{name} // '') eq 'call'
      && !$call->{trailing_block_arg} && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1
      && ref($call->{args}[0]) eq 'HASH') {
   my $arg = $call->{args}[0];
   my $label = ($arg->{kind} // '') eq 'variable' ? $arg->{name} : $arg->{source};
   if (defined($label) && !ref($label)) {
    $label =~ s/\A\s+|\s+\z//g;
    $callee = $label if LinkedSpec::UnicodeXIDContinue::is_xid_continue_string($label);
   }
  }
  # Invalid operands remain unevaluated; the compiler policy owns their diagnostic.
 }
 my $label = ref($deps) eq 'HASH' ? $deps->{rule_label} : undef;
 return $reject->() unless defined($label) && !ref($label);
 my $expression = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_recognition_transaction_operation_expr',
  $label, $method, $token, $callee,
 );
 return $reject->() unless defined($expression);
 return $expression unless $bound;
 my $prefix = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_recognition_binding_prefix', $target,
 );
 return $prefix.$expression;
}

sub _is_diagnostic_output_call_name {
 my ($name) = @_;
 return $name =~ /\A(?:print|say|print_each)\z/;
}

sub _lower_ast_diagnostic_output_call {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call'
  && !$node->{trailing_block_arg};
 my $method = $node->{name} // '';
 return undef unless _is_diagnostic_output_call_name($method);
 my $args = $node->{args};
 return undef unless ref($args) eq 'ARRAY';
 my $label = ref($deps) eq 'HASH' ? $deps->{rule_label} : '';
 $label = '' if !defined($label) || ref($label);
 my $iterable = $method eq 'print_each';
 my $valid_arity = $iterable ? (@$args == 2 || @$args == 3) : @$args >= 1;
 return LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::ControlFlow', '_runtime_diagnostic_arity_expr',
  rule_label=>$label, helper_name=>$method, actual_arity=>scalar(@$args),
  expected_arity=>$iterable ? '2 or 3 positional arguments' : 'at least 1 positional argument',
 ) unless $valid_arity;

 my @values;
 for my $index (0..$#$args) {
  my $arg = $args->[$index];
  return undef unless ref($arg) eq 'HASH';
  my $value;
  # Retain print_each's existing bare-array projection. Scalar bindings and
  # function parameters still use the typed value path below.
  if ($iterable && $index == 0 && ($arg->{kind} // '') eq 'variable'
      && !length($arg->{sigil} // '') && ($arg->{name} // '') =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/
      && !_user_function_scalar_value_name($deps, $arg->{name})) {
   my $kind = ref($deps) eq 'HASH' ? $deps->{bare_symbol_kind} : undef;
   my $extract = ref($deps) eq 'HASH' ? $deps->{extract_array_symbol_name} : undef;
   my $binding_kind = ref($kind) eq 'CODE' ? _bind_emission_dependency($kind)->($arg->{name}) : undef;
   if (($binding_kind // '') ne 'scalar' && ref($extract) eq 'CODE') {
    my $symbol = _bind_emission_dependency($extract)->($arg->{name});
    $value = '[@'.$symbol.']' if defined($symbol) && length($symbol);
   }
  }
  $value = _lower_method_value_expr($arg->{source}, $deps, $arg)
   unless defined($value) && length($value);
  return undef unless defined($value) && length($value);
  push @values, $value;
 }
 return LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::ControlFlow', '_runtime_diagnostic_emit_expr',
  rule_label=>$label, helper_name=>$method, value_exprs=>\@values,
 );
}

sub _lower_ast_regex_subst_statement {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
 my $helper = $node->{name} // '';
 return undef unless $helper eq 'regex_subst' || $helper eq 'substr';
 my $args = $node->{args};
 return undef unless ref($args) eq 'ARRAY';
 my $pattern = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::MethodExpr', '_regex_subst_statement_pattern');
 unless (!$node->{trailing_block_arg} && ($node->{source} // '') =~ /\A$pattern\z/) {
  return undef unless LinkedSpec::ActionIR::MethodExpr::_is_regex_subst_statement_call($helper, scalar @$args);
  return _actionir_ast_unsupported_helper_expr($helper)
 }
 my ($scope, $target, $regex, $replacement, $flags) = @+{qw(scope target pattern replacement flags)};
 my $lowered = _lower_regex_subst_statement($target, $regex, $replacement, $flags, 1, $deps);
 return _actionir_ast_unsupported_helper_expr($helper) unless defined $lowered;
 return $lowered unless _receiver_mutation_target_is_tracked($target, $deps);
 my $target_node = $args->[defined($scope) ? 1 : 0];
 my $guarded = ref($target_node) eq 'HASH' && ($target_node->{name} // '') eq $target
  ? _receiver_write_guarded_expr($target, 'regex_subst', $target_node->{source_span}, $deps, $lowered)
  : undef;
 return $guarded // _actionir_ast_unsupported_helper_expr($helper)
}

sub _lower_ast_block_side_effect_statement {
 my ($stmt_or_node, $deps) = @_;
 my $node = ref($stmt_or_node) eq 'HASH' && ($stmt_or_node->{kind} // '') eq 'action_stmt'
  ? $stmt_or_node->{expr}
  : $stmt_or_node;
 return undef unless ref($node) eq 'HASH';

 my $recognition = _lower_recognition_intrinsic_ast($node, $deps, 1);
 return $recognition if defined($recognition);

 my $kind = $node->{kind} // '';
 return _actionir_ast_unsupported_helper_expr($node->{name})
  if $kind eq 'call' && _parser_state_helper_is_forbidden_in_function($node->{name}, $deps);
 my $output = _lower_ast_diagnostic_output_call($node, $deps);
 return $output if defined($output);
 my $substitution = _lower_ast_regex_subst_statement($node, $deps);
 return $substitution if defined($substitution);
 if ($kind eq 'call' && ($node->{name} // '') =~ /\A(?:save_cursor|restore_cursor|rewind_entry_start|rewind_match_start)\z/o) {
  return undef unless ($node->{source_method} // $node->{name}) eq $node->{name}
   && !$node->{trailing_block_arg} && ref($node->{args}) eq 'ARRAY' && !@{$node->{args}};
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_cursor_compatibility_value_expr',
   $node->{name},
  );
 }
 my $input_mark = _lower_named_mark_write_statement($node->{source}, $deps);
 return $input_mark if defined($input_mark);
 if ($kind eq 'call' && ($node->{name} // '') =~ /\A(?:start_capture_slice|capture_slice_here)\z/o
     && ref($node->{args}) eq 'ARRAY' && !@{$node->{args}} && !$node->{trailing_block_arg}) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_anonymous_capture_reset_statement_expr',
   $node->{name},
  );
 }
 foreach my $candidate_kind ('assign_scalar', 'assign_array_append', 'assign_hash_index', 'assign_nested_access') {
  next unless $kind eq $candidate_kind;
  my $lowered = _lower_ast_assignment_operator_statement($node, $deps, $candidate_kind);
  return 'do { my $__ls_receiver_guarded_write = '.$lowered.'; }'
   if $kind eq 'assign_nested_access'
   && defined($lowered)
   && length($lowered)
   && _receiver_mutation_target_is_tracked($node->{base}, $deps);
  return $lowered if defined($lowered) && length($lowered);
 }

 if ($kind eq 'fluent_chain') {
  my $lowered = _lower_ast_array_end_mutation_method_statement($node, $deps);
  return $lowered if defined($lowered) && length($lowered);
 }

 if ($kind eq 'receiver_mutation_chain') {
  my $lowered = _lower_method_value_expr($node->{source}, $deps);
  return $lowered if defined($lowered) && length($lowered);
 }

 if ($kind eq 'call') {
  my $method = _actionir_ast_statement_method($node->{name}, $node->{source});
  return undef if defined($method) && $method eq 'return';
  if (defined($method) && $method =~ /^(?:split|split_each|trim_each|filter_nonempty|filter_match|lowercase_each|uppercase_each|uniq)$/o) {
   my $lower_array_pipeline_expr = ref($deps) eq 'HASH' ? $deps->{lower_array_pipeline_expr} : undef;
   if (ref($lower_array_pipeline_expr) eq 'CODE') {
    my $lowered = _bind_emission_dependency($lower_array_pipeline_expr)->($node->{source}, $node->{source_span});
    return $lowered if defined($lowered) && length($lowered);
   }
  }
  if (defined($method) && $method =~ /^(?:set|set_key|push)$/o) {
   my $lowered = _lower_ast_call_statement(
    $node,
    ['set', 'set_key', 'push'],
    $deps,
   );
   return $lowered if defined($lowered) && length($lowered);
  }
 }

 my $source = _actionir_ast_value_source_expr($node);
 return undef unless defined($source) && length($source);
 my $value_deps = ref($deps) eq 'HASH' ? { %$deps } : {};
 $value_deps->{actionir_source_span} = $node->{source_span}
  if ref($node->{source_span}) eq 'HASH';
 return _lower_block_value_component_expr($source, $value_deps)
}

sub _lower_block_local_return_payload_expr {
 my ($statement, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');

 my $call = $parse_method_function_expr->($statement);
 return undef unless $call && ($call->{method} // '') eq 'return';

 my $args = $normalize_method_args_with_optional_scope->($call->{args} || [], 1, 1);
 return undef unless $args;
 my $payload_expr = _lower_return_payload_expr($args->[0], $deps);
 return undef unless defined($payload_expr) && length($payload_expr);
 $payload_expr = '+'.$payload_expr if $payload_expr =~ /^\s*\{/s;
 return $payload_expr
}

# Group only same-depth switch headers. Plain branches own their following
# statements; statements outside attached branches retain Perl's existing order.
sub _group_ast_switch_value_statements {
 my ($statements) = @_;
 return undef unless ref($statements) eq 'ARRAY';
 my (@entries, $plain);
 my ($switch_depth, $if_depth, $default_seen) = (0, 0, 0);
 my $append = sub {
  my ($statement) = @_;
  if ($plain) {
   push @{$plain->{statements}}, $statement;
  } else {
   push @entries, {kind=>'ordinary', statements=>[]}
    unless @entries && $entries[-1]{kind} eq 'ordinary';
   push @{$entries[-1]{statements}}, $statement;
  }
 };
 foreach my $statement (@$statements) {
  my $expr = ref($statement) eq 'HASH' ? $statement->{expr} : undef;
  return undef unless ref($expr) eq 'HASH';
  my $kind = $expr->{kind} // '';
  my $marker_switch = $kind eq 'control_switch' && !exists($expr->{body});
  if ($switch_depth) {
   ++$switch_depth if $marker_switch;
   --$switch_depth if $kind eq 'control_endswitch';
   $append->($statement);
   next;
  }
  if ($marker_switch) {
   $switch_depth = 1;
   $append->($statement);
   next;
  }
  if ($kind eq 'control_if' && ($expr->{branch_role} // '') eq 'if' && !exists($expr->{body})) {
   ++$if_depth;
   $append->($statement);
   next;
  }
  if ($if_depth) {
   --$if_depth if $kind eq 'control_endif';
   $append->($statement);
   next;
  }
  if ($kind eq 'control_case' || $kind eq 'control_default') {
   return undef if $kind eq 'control_default' && $default_seen++;
   my $entry = {kind=>$kind, statements=>ref($expr->{body}) eq 'HASH' ? $expr->{body}{statements} : []};
   $entry->{match} = $expr->{match} if $kind eq 'control_case';
   return undef unless ref($entry->{statements}) eq 'ARRAY';
   push @entries, $entry;
   $plain = exists($expr->{body}) ? undef : $entry;
   next;
  }
  if ($kind eq 'control_endcase') {
   $plain = undef;
   next;
  }
  return undef if $kind eq 'control_endswitch';
  $append->($statement);
 }
 return undef if $switch_depth || $if_depth;
 return \@entries
}

# Controls in an eager value block share that block's completion channel.
# Attached statement bodies suppress implicit values; nested eager blocks invoke
# the value lowerer again and therefore get their own lexical channel.
sub _lower_ast_control_block_value {
 my ($node, $lower_value, $lower_statement, $lower_case, $normalize_return, $lower_final_statement) = @_;
 my $statements = $node->{block}{statements};
 return undef unless ref($statements) eq 'ARRAY';
 my $expr_at = sub {
  my ($items, $index) = @_;
  my $statement = $items->[$index];
  return ref($statement) eq 'HASH' ? $statement->{expr} : undef;
 };
 my $is_arm = sub {
  my ($expr) = @_;
  return ref($expr) eq 'HASH'
   && (($expr->{kind} // '') eq 'control_else'
    || (($expr->{kind} // '') eq 'control_if' && ($expr->{branch_role} // '') eq 'elseif'));
 };
 my $truth = sub {
  my ($condition) = @_;
  my $value = $lower_value->($condition);
  return undef unless defined($value) && length($value);
  return 'do { require LinkedSpec::RuntimeLogical; LinkedSpec::RuntimeLogical::truthy('.$value.') }';
 };
 my $lower_sequence;
 $lower_sequence = sub {
  my ($items, $yield_final) = @_;
  return undef unless ref($items) eq 'ARRAY';
  my @output;
  for (my $index = 0; $index < @$items; ++$index) {
   my $expr = $expr_at->($items, $index);
   return undef unless ref($expr) eq 'HASH';
   my $kind = $expr->{kind} // '';
   my $lowered;
   if ($kind eq 'control_if' && ($expr->{branch_role} // '') eq 'if') {
    my @branches;
    if (ref($expr->{body}) eq 'HASH') {
     push @branches, {condition=>$expr->{condition}, statements=>$expr->{body}{statements}};
     my $has_else = 0;
     while ($index + 1 < @$items && $is_arm->($expr_at->($items, $index + 1))) {
      my $arm = $expr_at->($items, ++$index);
      return undef if $has_else || ref($arm->{body}) ne 'HASH';
      $has_else = ($arm->{kind} // '') eq 'control_else';
      push @branches, {statements=>$arm->{body}{statements},
       $has_else ? () : (condition=>$arm->{condition})};
     }
    } else {
     push @branches, {condition=>$expr->{condition}, statements=>[]};
     my ($depth, $closed, $has_else) = (1, 0, 0);
     while (++$index < @$items) {
      my $inner = $expr_at->($items, $index);
      return undef unless ref($inner) eq 'HASH';
      my $inner_kind = $inner->{kind} // '';
      # An attached group's sibling arms belong to it, never to the enclosing
      # marker. Keep them together before considering marker branch delimiters.
      if ($inner_kind eq 'control_if' && ($inner->{branch_role} // '') eq 'if'
          && ref($inner->{body}) eq 'HASH') {
       push @{$branches[-1]{statements}}, $items->[$index];
       while ($index + 1 < @$items) {
        my $arm = $expr_at->($items, $index + 1);
        last unless $is_arm->($arm) && ref($arm->{body}) eq 'HASH';
        push @{$branches[-1]{statements}}, $items->[++$index];
       }
       next;
      }
      if ($inner_kind eq 'control_if' && ($inner->{branch_role} // '') eq 'if') {
       ++$depth;
      } elsif ($inner_kind eq 'control_endif') {
       if (--$depth == 0) { $closed=1; last }
      } elsif ($depth == 1 && $is_arm->($inner)) {
       return undef if $has_else || exists($inner->{body});
       $has_else = $inner_kind eq 'control_else';
       push @branches, {statements=>[], $has_else ? () : (condition=>$inner->{condition})};
       next;
      }
      push @{$branches[-1]{statements}}, $items->[$index];
     }
     return undef unless $closed;
    }
    my @arms;
    for my $branch (@branches) {
     my $body = $lower_sequence->($branch->{statements}, 0);
     return undef unless defined $body;
     if (exists $branch->{condition}) {
      my $condition = $truth->($branch->{condition});
      return undef unless defined $condition;
      push @arms, (@arms ? 'elsif' : 'if').' ('.$condition.') { '.$body.' }';
     } else {
      push @arms, 'else { '.$body.' }';
     }
    }
    $lowered = join(' ', @arms);
   } elsif ($kind eq 'control_switch') {
    my $switch_statements;
    if (ref($expr->{body}) eq 'HASH') {
     $switch_statements = $expr->{body}{statements};
    } else {
     my @body;
     my ($depth, $closed) = (1, 0);
     while (++$index < @$items) {
      my $inner = $expr_at->($items, $index);
      return undef unless ref($inner) eq 'HASH';
      my $inner_kind = $inner->{kind} // '';
      ++$depth if $inner_kind eq 'control_switch' && !exists($inner->{body});
      if ($inner_kind eq 'control_endswitch' && --$depth == 0) { $closed=1; last }
      push @body, $items->[$index];
     }
     return undef unless $closed;
     $switch_statements = \@body;
    }
    my $selector = $lower_value->($expr->{source_expr});
    my $entries = _group_ast_switch_value_statements($switch_statements);
    return undef unless defined($selector) && length($selector) && ref($entries) eq 'ARRAY';
    my ($default_at, $last_case) = (-1, -1);
    for my $entry_index (0 .. $#$entries) {
     $default_at = $entry_index if $entries->[$entry_index]{kind} eq 'control_default';
     $last_case = $entry_index if $entries->[$entry_index]{kind} eq 'control_case';
    }
    # A default waits for all possible matching cases, then precedes any later
    # ordinary tail. Compile bodies in authored order without evaluating them.
    my $fallback_at = $default_at > $last_case ? $default_at : $last_case;
    my (@parts, $default_body);
    for my $entry_index (0 .. $#$entries) {
     my $entry = $entries->[$entry_index];
     my $body = $lower_sequence->($entry->{statements}, 0);
     return undef unless defined $body;
     if ($entry->{kind} eq 'control_default') {
      $default_body = $body;
     } elsif ($entry->{kind} eq 'control_case') {
      my $match = $lower_case->($entry->{match});
      return undef unless ref($match) eq 'HASH' && defined($match->{expr});
      my $test = '$__ls_value_switch '.($match->{mode} eq 'regex' ? '=~' : 'eq').' '.$match->{expr};
      push @parts, 'unless ($__ls_block_done) { if (!$__ls_value_switch_hit && '.$test.') { '
       .'$__ls_value_switch_hit = 1; '.$body.' } };';
     } else {
      push @parts, $body;
     }
     if ($default_at >= 0 && $entry_index == $fallback_at) {
      push @parts, 'unless ($__ls_block_done) { if (!$__ls_value_switch_hit) { '
       .'$__ls_value_switch_hit = 1; '.$default_body.' } };';
     }
    }
    $lowered = 'do { my $__ls_value_switch = '.$selector.'; my $__ls_value_switch_hit = 0; '
     .join(' ', @parts).' }';
   } elsif ($kind eq 'control_while' && ref($expr->{body}) eq 'HASH') {
    my $condition = $truth->($expr->{condition});
    my $body = $lower_sequence->($expr->{body}{statements}, 0);
    return undef unless defined($condition) && defined($body);
    $lowered = 'do { my $__ls_value_while_guard = 0; '
     .'for (; !$__ls_block_done && '.$condition.'; ) { '
     .'die "LinkedSpec while iteration safety limit exceeded after 10000 iterations" '
     .'if ++$__ls_value_while_guard > 10000; '.$body.' } }';
   } elsif ($kind =~ /\Acontrol_/) {
    # Malformed/unmatched controls retain their existing diagnostic path;
    # never reconstruct unsupported typed controls as ordinary values.
    return undef;
   } elsif ($kind eq 'call' && ($expr->{name} // '') =~ /\A(?:return|return_undef)\z/) {
    my $args = $normalize_return->($expr);
    return undef unless ref($args) eq 'ARRAY';
    my @effective = @$args;
    my $value = @effective ? $lower_value->($effective[0]) : 'undef';
    return undef unless defined($value) && length($value);
    $lowered = '$__ls_block_value = '.$value.'; $__ls_block_done = 1;';
   } elsif ($yield_final && $index == $#$items) {
    my $value = $lower_final_statement->($items->[$index]) // $lower_value->($expr);
    return undef unless defined($value) && length($value);
    $lowered = '$__ls_block_value = '.$value.';';
   } else {
    $lowered = $lower_statement->($items->[$index]);
    return undef unless defined($lowered) && length($lowered);
    $lowered .= ';';
   }
   push @output, 'unless ($__ls_block_done) { '.$lowered.' };';
  }
  return join(' ', @output);
 };
 # Retain one strong owner during compilation, with a weak recursive link so
 # exceptions and ordinary completion both release the temporary compiler.
 my $compile_sequence = $lower_sequence;
 require Scalar::Util;
 Scalar::Util::weaken($lower_sequence);
 my $body = $compile_sequence->($statements, 1);
 return undef unless defined $body;
 return 'do { my $__ls_block_done = 0; my $__ls_block_value; '.$body.' $__ls_block_value }'
}

sub _lower_block_value_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $split_action_ir_statements = $require_dep->('split_action_ir_statements');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');

 unless (ref($deps) eq 'HASH' && $deps->{__actionir_ast_block_value_bridge}) {
  my $ast_node = _parse_method_value_ast_expr($expr, $deps);
  if (ref($ast_node) eq 'HASH' && ($ast_node->{kind} // '') eq 'block_value') {
   my $bridge_deps = ref($deps) eq 'HASH'
    ? { %$deps, __actionir_ast_block_value_bridge => 1 }
    : { __actionir_ast_block_value_bridge => 1 };
   my $ast_lowered = _lower_method_value_expr($expr, $bridge_deps);
   return $ast_lowered if defined($ast_lowered) && length($ast_lowered);
  }
 }

 my $payload = _extract_outer_brace_payload($expr, $trim_action_ir_value);
 return undef unless defined $payload;
 $payload = $trim_action_ir_value->($payload);
 return undef unless defined($payload) && length($payload);
 return undef if _has_top_level_fat_arrow($payload);

 my $statements = $split_action_ir_statements->($payload);
 return undef unless ref($statements) eq 'ARRAY' && @$statements;

 my @statements;
 foreach my $raw_statement (@$statements) {
  my $statement = $trim_action_ir_value->($raw_statement);
  push @statements, $statement if defined($statement) && length($statement);
 }
 return undef unless @statements;

 my @return_payloads;
 my $has_nonfinal_return = 0;
 for (my $idx = 0; $idx < @statements; ++$idx) {
  my $call = $parse_method_function_expr->($statements[$idx]);
  next unless $call && ($call->{method} // '') eq 'return';
  my $payload_expr = _lower_block_local_return_payload_expr($statements[$idx], $deps);
  return undef unless defined($payload_expr) && length($payload_expr);
  $return_payloads[$idx] = $payload_expr;
  $has_nonfinal_return = 1 if $idx < $#statements;
 }

 if ($has_nonfinal_return) {
  my @lowered = (
   'my $__ls_block_done = 0;',
   'my $__ls_block_value;',
  );
  for (my $idx = 0; $idx < @statements; ++$idx) {
   if (defined $return_payloads[$idx]) {
    push @lowered,
     'unless ($__ls_block_done) { $__ls_block_value = '.$return_payloads[$idx].'; $__ls_block_done = 1; };';
    next;
   }

   my $is_last = ($idx == $#statements);
   if ($is_last) {
    my $value_expr = _lower_block_value_component_expr($statements[$idx], $deps);
    return undef unless defined($value_expr) && length($value_expr);
    $value_expr = '+'.$value_expr if $value_expr =~ /^\s*\{/s;
    push @lowered,
     'unless ($__ls_block_done) { $__ls_block_value = '.$value_expr.'; $__ls_block_done = 1; };';
    next;
   }

   my $lowered_statement = _lower_block_side_effect_statement($statements[$idx], $deps);
   return undef unless defined($lowered_statement) && length($lowered_statement);
   push @lowered, 'unless ($__ls_block_done) { '.$lowered_statement.'; };';
  }

  return 'do { '.join(' ', @lowered).' $__ls_block_value }'
 }

 my @lowered;
 for (my $idx = 0; $idx < @statements; ++$idx) {
  my $statement = $statements[$idx];
  my $is_last = ($idx == $#statements);

  if ($is_last) {
   if (defined $return_payloads[$idx]) {
    push @lowered, $return_payloads[$idx];
    next;
   }

   my $value_expr = _lower_block_value_component_expr($statement, $deps);
   return undef unless defined($value_expr) && length($value_expr);
   $value_expr = '+'.$value_expr if $value_expr =~ /^\s*\{/s;
   push @lowered, $value_expr;
   next;
  }

  my $lowered_statement = _lower_block_side_effect_statement($statement, $deps);
  return undef unless defined($lowered_statement) && length($lowered_statement);
  push @lowered, $lowered_statement.';';
 }

 return undef unless @lowered;
 return 'do { '.join(' ', @lowered).' }'
}

sub _parse_method_value_ast_expr {
 my ($expr, $deps, $base_start) = @_;
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST');
 my $options = { deps => $deps || {} };
 $options->{base_start} = $base_start if defined $base_start;
 return LinkedSpec::ActionIR::AST::parse_action_expr($expr, $options)
}

sub _parse_method_statement_ast_expr {
 my ($source, undef, $deps) = @_;
 # Preserve the caller's fragment slot when supplying its parsed offset.
 if (defined &LinkedSpec::ActionIR::SourceOrigins::_lowering_fragment_start) {
  my $base_start = LinkedSpec::ActionIR::SourceOrigins::_lowering_fragment_start($source, $_[1]);
  return _parse_method_value_ast_expr($_[1], $deps, $base_start) if defined $base_start;
 }
 return _parse_method_value_ast_expr($_[1], $deps)
}

sub _method_value_is_numeric_literal {
 my ($expr, $deps) = @_;
 my $node = _parse_method_value_ast_expr($expr, $deps);
 return ref($node) eq 'HASH' && ($node->{kind} // '') eq 'number';
}

sub _ordinary_grouped_value_node {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'raw_perl';
 my $source = $node->{source};
 return undef unless defined($source);
 my $start = ref($node->{source_span}) eq 'HASH' ? ($node->{source_span}{start} // 0) : 0;
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST');
 return undef unless LinkedSpec::ActionIR::AST::Parser::_outer_delimiter_is_balanced($source, '(', ')');
 while (LinkedSpec::ActionIR::AST::Parser::_outer_delimiter_is_balanced($source, '(', ')')) {
  $source = substr($source, 1, length($source) - 2);
  ++$start;
  $start += length($1) if $source =~ /\A(\s*)/;
  $source =~ s/\A\s+|\s+\z//g;
 }
 my $inner = LinkedSpec::ActionIR::AST::parse_action_expr($source,
  { deps => $deps || {}, base_start => $start });
 return undef unless ref($inner) eq 'HASH';
 my $kind = $inner->{kind} // '';
 return $inner if $kind =~ /\Aassign_(?:scalar|array_append|hash_index|nested_access)\z/;
 return $inner if $kind eq 'call'
  && (defined(LinkedSpec::Numeric::scalar_helper_name($inner->{name}))
   || defined(LinkedSpec::Numeric::array_helper_name($inner->{name})));
 return undef
}

sub _ordinary_grouped_binding_access_error_expr {
 my ($node) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'raw_perl';
 my $source = $node->{source} // '';
 return undef unless $source =~ /\A((?:\(\s*)+)([A-Za-z_][A-Za-z0-9_]*)((?:\s*\))+)\s*(?=\[)/;
 my ($openings, $name, $closings, $index_start) = ($1, $2, $3, $+[0]);
 my $opening_count = $openings =~ tr/(//;
 my $closing_count = $closings =~ tr/)//;
 return undef unless $opening_count == $closing_count;

 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST::Parser');
 my $segments = LinkedSpec::ActionIR::AST::Parser::_parse_access_segments($source, $index_start, 0);
 return undef unless ref($segments) eq 'ARRAY' && @$segments;

 return 'do { die "LINKEDSPEC_GROUPED_BINDING_ACCESS: use '.$name.'[...] without parentheses\n" }'
}

sub _actionir_ast_quote_string_source {
 my ($value, $quote) = @_;
 $quote = '"' unless defined($quote) && ($quote eq '"' || $quote eq "'");
 $value = '' unless defined $value;
 $value =~ s/\\/\\\\/go;
 if ($quote eq "'") {
  $value =~ s/'/\\'/go;
 } else {
  $value =~ s/"/\\"/go;
 }
 return $quote.$value.$quote
}

sub _actionir_ast_rule_source_id {
 my ($deps) = @_;
 my $rule_label = (ref($deps) eq 'HASH' && defined($deps->{rule_label}) && !ref($deps->{rule_label}))
  ? $deps->{rule_label}
  : '<action>';
 return 'action:'.$rule_label
}

sub _actionir_ast_typed_span_expr {
 my ($span, $deps) = @_;
 return undef unless ref($span) eq 'HASH'
  && defined($span->{start}) && $span->{start} =~ /\A\d+\z/o
  && defined($span->{end}) && $span->{end} =~ /\A\d+\z/o;
 my $source_id = _actionir_ast_rule_source_id($deps);
 return '{ source_id => '._actionir_ast_quote_string_source($source_id, '"')
  .', start => '.$span->{start}.', end => '.$span->{end}
  .', unit => "unicode_scalar", provenance => "authored" }'
}

sub _receiver_mutation_target_is_tracked {
 my ($target, $deps) = @_;
 return 0 unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 my $predicate = ref($deps) eq 'HASH' ? $deps->{receiver_mutation_target} : undef;
 return ref($predicate) eq 'CODE' && _bind_emission_dependency($predicate)->($target) ? 1 : 0
}

sub _receiver_write_guarded_expr {
 my ($target, $attempt, $span, $deps, $inner_expr) = @_;
 return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return undef unless defined($attempt) && length($attempt);
 return undef unless defined($inner_expr) && length($inner_expr);
 return $inner_expr unless _receiver_mutation_target_is_tracked($target, $deps);
 my $span_expr = _actionir_ast_typed_span_expr($span, $deps);
 return undef unless defined($span_expr) && length($span_expr);
 return 'do { require LinkedSpec::BindingRuntime; '
  .'LinkedSpec::BindingRuntime::assert_receiver_writable(\$'.$target.', "'.$target.'", '
  ._actionir_ast_quote_string_source($attempt, '"').', '.$span_expr.'); '
  .$inner_expr.' }'
}

sub _actionir_ast_plain_data_expr {
 my ($value) = @_;
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'JSON::PP');
 my $json = JSON::PP->new->canonical(1)->allow_nonref(1)->utf8(1);
 my $hex = unpack('H*', $json->encode($value));
 return 'do { require JSON::PP; JSON::PP->new->utf8(1)->decode(pack("H*", "'.$hex.'")) }'
}

sub _actionir_codeblock_record_expr {
 my ($record, $deps) = @_;
 my $stack = ref($deps) eq 'HASH' ? $deps->{__user_function_call_stack} : undef;
 my $source_id = ref($stack) eq 'ARRAY' && @$stack
  ? 'function:'.$stack->[-1] : _actionir_ast_rule_source_id($deps);
 return 'do { require LinkedSpec::CodeblockRuntime; '
  .'LinkedSpec::CodeblockRuntime::with_action_source('
  ._actionir_ast_plain_data_expr($record).', '._actionir_ast_quote_string_source($source_id, '"').') }'
}

# A later compatibility rewrite still selects the original boundary-call spelling.
# Keep that spelling only when every recognized atom agrees with the typed args;
# this is lexical serialization, not source-coordinate or occurrence authority.
sub _actionir_ast_boundary_call_source {
 my ($node) = @_;
 my $labels = LinkedSpec::ActionIR::BoundaryLabels::_recognized_call_label_atoms($node->{source});
 return undef unless defined($labels) && ref($node->{args}) eq 'ARRAY';
 return undef unless @$labels == @{$node->{args}};
 for my $index (0 .. $#$labels) {
  my $arg = $node->{args}[$index];
  return undef unless ref($arg) eq 'HASH';
  my $kind = $arg->{kind} // '';
  my $label;
  if ($kind eq 'string') {
   $label = $arg->{value};
  } elsif ($kind eq 'variable') {
   $label = $arg->{name};
  } elsif ($kind eq 'boolean') {
   $label = $arg->{value} ? 'true' : 'false';
  } elsif ($kind eq 'undef') {
   $label = 'undef';
  } elsif ($kind eq 'number') {
   $label = _actionir_ast_value_source_expr($arg);
  } elsif ($kind eq 'raw_perl') {
   $label = $arg->{source};
  } else {
   return undef;
  }
  return undef unless defined($label) && !ref($label);
  return undef if $kind ne 'string' && $label !~ /\A\w+\z/;
  return undef unless $label eq $labels->[$index];
 }
 return $node->{source}
}

# Recognize malformed boundary syntax before generic serialization discards
# empty argument slots. Those RHS values keep their existing execution fallback;
# serialization itself retains its programmatic AST contract.
sub _actionir_ast_has_unrecognized_boundary_call {
 my ($node) = @_;
 if (ref($node) eq 'ARRAY') {
  for my $item (@$node) {
   return 1 if _actionir_ast_has_unrecognized_boundary_call($item);
  }
  return 0;
 }
 return 0 unless ref($node) eq 'HASH';
 if (($node->{kind} // '') eq 'call'
   && ($node->{source_method} // $node->{name} // '') eq 'capture_until_boundary'
   && defined($node->{source})
   && $node->{source} =~ /\A\s*capture_until_boundary\s*\(/o
   && !defined(LinkedSpec::ActionIR::BoundaryLabels::_recognized_call_label_atoms($node->{source}))) {
  return 1;
 }
 for my $value (values %$node) {
  return 1 if ref($value) && _actionir_ast_has_unrecognized_boundary_call($value);
 }
 return 0
}

sub _actionir_ast_value_source_expr {
 my ($node) = @_;
 return undef unless ref($node) eq 'HASH';
 my $kind = $node->{kind} // '';

 if ($kind eq 'number') {
  my $source = $node->{source};
  return $source if defined($source) && $source =~ /\A-?\d+(?:\.\d+)?\z/o;
  return defined($node->{value}) ? (''.$node->{value}) : undef;
 }
 return _actionir_ast_quote_string_source($node->{value}, $node->{quote})
  if $kind eq 'string';
 return 'undef' if $kind eq 'undef';
 return $node->{value} ? 'true' : 'false'
  if $kind eq 'boolean';
 return $node->{name}
  if $kind eq 'variable' && defined($node->{name}) && $node->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return ':'.$node->{name}
  if $kind eq 'colon_scalar_slot_removed'
  && defined($node->{name})
  && $node->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return _actionir_ast_retired_hash_literal_fat_arrow_expr()
  if $kind eq 'hash_literal_fat_arrow_removed';
 return $node->{source_text}
  if $kind eq 'codeblock_literal'
  && defined($node->{source_text})
  && length($node->{source_text});
 return _actionir_ast_unsupported_helper_expr($node->{code})
  if $kind eq 'codeblock_literal_error';
 return $node->{source}
  if $kind eq 'receiver_mutation_chain'
  && defined($node->{source})
  && length($node->{source});
 if ($kind eq 'indexed_var') {
  return undef unless defined($node->{name}) && $node->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  my $index = _actionir_ast_value_source_expr($node->{index});
  return undef unless defined($index) && length($index);
  return $node->{name}.'['.$index.']'
 }
 if ($kind eq 'nested_access' || $kind eq 'value_access') {
  return undef if $kind eq 'nested_access'
   && !(defined($node->{base}) && $node->{base} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o);
  my $expr = $kind eq 'value_access'
   ? _actionir_ast_value_source_expr($node->{receiver}) : $node->{base};
  return undef unless defined($expr) && length($expr);
  foreach my $segment (@{$node->{segments} || []}) {
   return undef unless ref($segment) eq 'HASH';
   if (($segment->{kind} // '') eq 'key') {
    my $quote = '"';
    $quote = $1 if defined($segment->{source}) && $segment->{source} =~ /\A\[\s*(['"])/s;
    $expr .= '['._actionir_ast_quote_string_source($segment->{value}, $quote).']';
    next;
   }
   return undef unless ($segment->{kind} // '') eq 'index';
   my $index = _actionir_ast_value_source_expr($segment->{expr});
   return undef unless defined($index) && length($index);
   $expr .= '['.$index.']';
  }
  return $expr
 }
 if ($kind eq 'array_literal') {
  my @items;
  foreach my $item (@{$node->{items} || []}) {
   my $item_expr = _actionir_ast_value_source_expr($item);
   return undef unless defined($item_expr) && length($item_expr);
   push @items, $item_expr;
  }
  return '['.join(', ', @items).']'
 }
 if ($kind eq 'hash_literal') {
  my @pairs;
  foreach my $entry (@{$node->{entries} || []}) {
   return undef unless ref($entry) eq 'HASH';
   my $key_expr = _actionir_ast_value_source_expr($entry->{key});
   my $value_expr = _actionir_ast_value_source_expr($entry->{value});
   return undef unless defined($key_expr) && length($key_expr);
   return undef unless defined($value_expr) && length($value_expr);
   push @pairs, $key_expr.' : '.$value_expr;
  }
  return '{'.join(', ', @pairs).'}'
 }
 if ($kind eq 'call') {
  my $name = $node->{name};
  $name = $node->{source_method}
   if defined($node->{source_method}) && $node->{source_method} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  return undef unless defined($name) && $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  if ($name eq 'capture_until_boundary') {
   my $source = _actionir_ast_boundary_call_source($node);
   return $source if defined($source);
  }
  my @args;
  foreach my $arg (@{$node->{args} || []}) {
   my $arg_expr = _actionir_ast_value_source_expr($arg);
   return undef unless defined($arg_expr) && length($arg_expr);
   push @args, $arg_expr;
  }
  return $name.'('.join(', ', @args).')'
 }
 if ($kind eq 'fluent_chain') {
  my $receiver = _actionir_ast_value_source_expr($node->{receiver});
  return undef unless defined($receiver) && length($receiver);
  my $expr = $receiver;
  foreach my $call (@{$node->{calls} || []}) {
   return undef unless ref($call) eq 'HASH';
   my $method = $call->{method};
   $method = $call->{source_method}
    if defined($call->{source_method}) && $call->{source_method} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
   return undef unless defined($method) && $method =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
   my @args;
   foreach my $arg (@{$call->{args} || []}) {
    my $arg_expr = _actionir_ast_value_source_expr($arg);
    return undef unless defined($arg_expr) && length($arg_expr);
    push @args, $arg_expr;
   }
   $expr .= '.'.$method.'('.join(', ', @args).')';
  }
  return $expr
 }
 return undef
}

sub _lower_ast_nested_access_assignment_value_node {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'assign_nested_access';

 my $base = $node->{base};
 return undef unless defined($base) && $base =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 my $segments = $node->{segments};
 return undef unless ref($segments) eq 'ARRAY' && @$segments;

 my $value_source = _actionir_ast_value_source_expr($node->{value});
 $value_source = $node->{value}{source}
  if ref($node->{value}) eq 'HASH' && !(defined($value_source) && length($value_source));
 return undef unless defined($value_source) && length($value_source);
 my $value_lowered = _lower_mutation_slot_value_expr($value_source, $deps);
 return undef unless defined($value_lowered) && length($value_lowered);

 my @prefix;
 my @compiled_segments;
 my $rule_label = (ref($deps) eq 'HASH' && defined($deps->{rule_label}) && !ref($deps->{rule_label}))
  ? $deps->{rule_label}
  : '<action>';
 my $source_id = 'action:'.$rule_label;
 my $node_span = $node->{source_span};
 return undef unless ref($node_span) eq 'HASH';
 if (_receiver_mutation_target_is_tracked($base, $deps)) {
  my $guard = _receiver_write_guarded_expr(
   $base,
   'nested_write',
   {
    start => $node_span->{start},
    end => $node_span->{start} + length($base),
   },
   $deps,
   '1',
  );
  return undef unless defined($guard) && length($guard);
  push @prefix, $guard.';';
 }
 for (my $idx = 0; $idx < @$segments; ++$idx) {
  my $segment = $segments->[$idx];
  return undef unless ref($segment) eq 'HASH' && ($segment->{kind} // '') eq 'path_segment';
  my $expression = $segment->{expression};
  return undef unless ref($expression) eq 'HASH';
  my $expression_source = _actionir_ast_value_source_expr($expression);
  $expression_source = $expression->{source}
   if !(defined($expression_source) && length($expression_source)) && defined($expression->{source});
  return undef unless defined($expression_source) && length($expression_source);
  my $expression_lowered = _lower_mutation_slot_value_expr($expression_source, $deps);
  return undef unless defined($expression_lowered) && length($expression_lowered);

  my $hint = 'dynamic';
  my $expression_kind = $expression->{kind} // '';
  if ($expression_kind eq 'string') {
   $hint = 'string';
  } elsif ($expression_kind eq 'number') {
   my $number_source = $expression->{source};
   $hint = defined($number_source) && $number_source =~ /\A-?\d+\z/o ? 'integer' : 'number';
  } elsif ($expression_kind eq 'boolean') {
   $hint = 'boolean';
  } elsif ($expression_kind eq 'undef') {
   $hint = 'null';
  } elsif ($expression_kind eq 'array_literal') {
   $hint = 'array';
  } elsif ($expression_kind eq 'hash_literal') {
   $hint = 'harray';
  } elsif ($expression_kind eq 'codeblock_literal') {
   $hint = 'codeblock';
  }

  my $span = $segment->{source_span};
  return undef unless ref($span) eq 'HASH'
   && defined($span->{start}) && $span->{start} =~ /\A\d+\z/o
   && defined($span->{end}) && $span->{end} =~ /\A\d+\z/o;
  my $var = '$__ls_path_segment_'.$idx;
  push @prefix, 'my '.$var.' = '.$expression_lowered.';';
  push @compiled_segments,
   '{ value => '.$var
   .', kind_hint => "'.$hint.'"'
   .', source_span => { source_id => '._actionir_ast_quote_string_source($source_id, '"')
   .', start => '.$span->{start}.', end => '.$span->{end}
   .', unit => "unicode_scalar", provenance => "authored" } }';
 }
 push @prefix, 'my $__ls_path_value = '.$value_lowered.';';
 push @prefix, 'my $__ls_path_present = (defined($'.$base.') || $__ls_binding_presence{"'.$base.'"}) ? 1 : 0;';
 my @body = @prefix;
 push @body, 'require LinkedSpec::BindingRuntime;';
 push @body,
  'my ($__ls_path_updated, $__ls_path_result) = LinkedSpec::BindingRuntime::nested_write('
  .'$'.$base.', $__ls_path_present, "'.$base.'", ['.join(', ', @compiled_segments).'], $__ls_path_value);';
 push @body, '$'.$base.' = $__ls_path_updated;';
 push @body, '$__ls_binding_presence{"'.$base.'"} = 1;';
 push @body, '$__ls_path_result';
 return 'do { '.join(' ', @body).' }'
}

sub _lower_ast_scalar_held_hash_index_assignment_value_node {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'assign_hash_index';
 my $target = $node->{name};
 return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;

 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $lower_scalar_access_key_expr = $require_dep->('lower_scalar_access_key_expr');

 my $key_source = _actionir_ast_value_source_expr($node->{key});
 $key_source = $node->{key}{source}
  if ref($node->{key}) eq 'HASH' && !(defined($key_source) && length($key_source));
 my $value_source = _actionir_ast_value_source_expr($node->{value});
 $value_source = $node->{value}{source}
  if ref($node->{value}) eq 'HASH' && !(defined($value_source) && length($value_source));
 return undef unless defined($key_source) && length($key_source);
 return undef unless defined($value_source) && length($value_source);

 my $key_lowered = $lower_scalar_access_key_expr->($key_source);
 return undef unless defined($key_lowered) && length($key_lowered);
 my $value_lowered = _lower_mutation_slot_value_expr($value_source, $deps);
 return undef unless defined($value_lowered) && length($value_lowered);
 return _uniform_binding_hash_index_set_expr($target, $key_lowered, $value_lowered)
}

sub _actionir_ast_unsupported_helper_expr {
 my ($method) = @_;
 return undef unless defined($method) && $method =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 _trace_method_decision(
  phase => 'unsupported_helper_expr',
  label => 'helper',
  decision => 'unsupported_helper',
  taken => 1,
  context => { method => $method },
 );
 return 'do { my $__ls_actionir_unsupported_helper = "LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:'.$method.'"; undef }'
}

# Capture each operand before evaluating the next list member. A private array
# preserves explicit flat splices and scalar kinds without deep-copying references.
# Its initializer still resolves caller bindings, even if a rule uses the same name.
sub _materialize_list_operand_expr {
 my ($expr) = @_;
 return undef unless defined($expr) && length($expr);
 return 'do { my @__ls_evaluated_values = ('.$expr.'); @__ls_evaluated_values }'
}

# Names are data operands. A return is local only as a statement owned by an
# ordinary value block; raw host syntax must never reach a name initializer.
sub _mark_name_value_has_unsupported_role {
 my ($node, $local_return) = @_;
 return 0 unless ref($node);
 if (ref($node) eq 'ARRAY') {
  return scalar grep { _mark_name_value_has_unsupported_role($_, 0) } @$node;
 }
 return 0 unless ref($node) eq 'HASH';
 my $kind = $node->{kind} // '';
 return 1 if $kind eq 'raw_perl';
 return 1 if $kind eq 'call' && ($node->{name} // '') eq 'return' && !$local_return;
 # Deferred bodies retain their existing vocabulary and return owners.
 return 0 if $kind eq 'codeblock_literal' || $kind eq 'codeblock_argument';
 if ($kind eq 'block_value') {
  return scalar grep {
   _mark_name_value_has_unsupported_role($_->{expr}, 1)
  } @{$node->{block}{statements} || []};
 }
 for my $slot (keys %$node) {
  next if $slot eq 'source' || $slot eq 'source_span';
  return 1 if _mark_name_value_has_unsupported_role($node->{$slot}, 0);
 }
 return 0
}

sub _lower_mark_name_arguments {
 my ($args, $deps) = @_;
 my @lowered;
 for my $argument (@$args) {
  return undef unless defined($argument) && !ref($argument);
  my $source = $argument;
  $source =~ s/\A\s+|\s+\z//g;
  if ($source =~ /\A\w+\z/o) {
   push @lowered, _actionir_ast_quote_string_source($source);
   next;
  }
  my $node = _parse_method_value_ast_expr($source, $deps);
  return undef unless ref($node) eq 'HASH';
  return undef if _mark_name_value_has_unsupported_role($node, 0)
   || defined(_actionir_ast_first_unknown_value_call_name($node, $deps));
  # A smaller operand must not inherit the parent's same-expression fence.
  my $value = _lower_inline_value_branch_payload_expr($source, $deps);
  return undef unless defined($value) && length($value);
  push @lowered, $value;
 }
 return \@lowered
}

sub _mark_name_arguments_expr {
 my ($method, $names, $body) = @_;
 return 'do { my @__ls_named_mark_values = ('.join(', ', map {
  _materialize_list_operand_expr('scalar('.$_ .')')
 } @$names).'); require LinkedSpec::BindingRuntime; '
  .'for my $__ls_mark_name (@__ls_named_mark_values) { '
  .'die "LINKEDSPEC_MARK_NAME_ARGUMENT:'.$method.': expected String word name" '
  .'unless LinkedSpec::BindingRuntime::_runtime_kind($__ls_mark_name) eq "string" '
  .'&& $__ls_mark_name =~ /\A\w+\z/; } '.$body.' }'
}

sub _lower_named_mark_value_call {
 my ($call, $deps) = @_;
 my $method = $call->{method};
 return _actionir_ast_unsupported_helper_expr($method)
  if _parser_state_helper_is_forbidden_in_function($method, $deps);
 my $arity = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_readonly_named_mark_number_arity', $method);
 my $owner = '_readonly_named_mark_number';
 unless (defined($arity)) {
  $owner = '_readonly_named_mark_text';
  $arity = LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', $owner.'_arity', $method);
 }
 unless (defined($arity)) {
  $owner = '_named_mark_advance';
  $arity = LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', $owner.'_arity', $method);
 }
 my $args = $call->{args} || [];
 return _actionir_ast_unsupported_helper_expr($method) unless defined($arity) && @$args == $arity;
 my $label = ref($deps) eq 'HASH' ? $deps->{rule_label} : undef;
 return _actionir_ast_unsupported_helper_expr($method) unless defined($label) && !ref($label);
 my @words = map { my $word = $_; $word =~ s/\A\s+|\s+\z//g; $word } @$args;
 if (!grep { !/\A\w+\z/o } @words) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', $owner.'_value_expr',
   $label, $method, @words);
 }
 my $names = _lower_mark_name_arguments($args, $deps);
 return _actionir_ast_unsupported_helper_expr($method) unless $names;
 my $body = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', $owner.'_body_expr',
  $label, $method, map { '$__ls_named_mark_values['.$_.']' } 0..$#$names);
 return _mark_name_arguments_expr($method, $names, $body)
}

# Ordinary copy detaches only the outer container. Primitive values retain
# their host scalar flags; inspecting their text here would change selector kinds.
sub _value_copy_expr {
 my ($expr) = @_;
 return 'do { my $__ls_copy_value = '.$expr.'; '
  .'ref($__ls_copy_value) eq \'ARRAY\' ? [@{$__ls_copy_value}] : '
  .'ref($__ls_copy_value) eq \'HASH\' ? { %{$__ls_copy_value} } : '
  .'!ref($__ls_copy_value) ? $__ls_copy_value : '
  .'do { require JSON::PP; JSON::PP::is_bool($__ls_copy_value) ? $__ls_copy_value : [] } }';
}

sub _uniform_binding_array_push_expr {
 my ($target, $value_expr) = @_;
 return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return undef unless defined($value_expr) && length($value_expr);
 return 'do { require LinkedSpec::BindingRuntime; $'.$target.' = '
  .'LinkedSpec::BindingRuntime::push_value($'.$target.', "'.$target.'", '.$value_expr.') }'
}

sub _nested_write_target_is_tracked {
 my ($target, $deps) = @_;
 return 0 unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 my $predicate = (ref($deps) eq 'HASH') ? $deps->{nested_write_target} : undef;
 return ref($predicate) eq 'CODE' && _bind_emission_dependency($predicate)->($target) ? 1 : 0
}

sub _tracked_scalar_assignment_expr {
 my ($target, $value_expr, $deps, $returns_value) = @_;
 return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return undef unless defined($value_expr) && length($value_expr);
 return $returns_value
  ? 'do { $'.$target.' = '.$value_expr.'; $'.$target.' }'
  : '$'.$target.' = '.$value_expr
  unless _nested_write_target_is_tracked($target, $deps);
 if (!$returns_value && $value_expr =~ /\A(\s*)\//o) {
  my $slash = length($1);
  require LinkedSpec::ActionIR::MethodExpr;
  # The compatibility splitter can leave a naked regex open across physical
  # lines. Its next source fragment supplies the close; inserting a flag inside
  # that operand would change the pattern and truncate the surrounding block.
  return '$'.$target.' = '.$value_expr
   unless defined(LinkedSpec::ActionIR::MethodExpr::_slash_literal_end($value_expr, $slash))
    || LinkedSpec::ActionIR::MethodExpr::_looks_like_slash_symbol_call_at($value_expr, $slash, 1);
 }
 # Preserve the assignment value in expression contexts without a bare-variable
 # warning when this same fragment is emitted as a statement.
 return 'do { $'.$target.' = '.$value_expr.'; $__ls_binding_presence{"'.$target.'"} = 1; scalar($'.$target.') }'
}

sub _uniform_binding_target_symbol {
 my ($target_expr, $container, $deps) = @_;
 return undef unless defined($target_expr) && defined($container);
 return $1 if $target_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o;
 return undef unless $target_expr =~ /^\Q$container\E\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/;
 my $name = $1;
 my $bare_symbol_kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
  ? $deps->{bare_symbol_kind}
  : sub { return undef };
 my $kind_callback = ref($bare_symbol_kind) eq 'CODE' ? $bare_symbol_kind : sub { return $bare_symbol_kind->(@_) };
 return ((_bind_emission_dependency($kind_callback)->($name) // '') eq 'scalar') ? $name : undef
}
sub _uniform_binding_hash_index_set_expr {
 my ($target, $key_expr, $value_expr) = @_;
 return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return undef unless defined($key_expr) && length($key_expr);
 return undef unless defined($value_expr) && length($value_expr);
 return 'do { require LinkedSpec::BindingRuntime; $'.$target.' = '
  .'LinkedSpec::BindingRuntime::index_set($'.$target.', "'.$target.'", '
  ._materialize_list_operand_expr($key_expr).', '.$value_expr.') }'
}

sub _uniform_binding_array_end_expr {
 my ($target, $operation, $value_expr) = @_;
 return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return undef unless defined($operation) && $operation =~ /\A(?:push_front|push_back|pop_front|pop_back)\z/o;
 my $args = (defined($value_expr) && length($value_expr)) ? ', '.$value_expr : '';
 return 'do { require LinkedSpec::BindingRuntime; $'.$target.' = '
  .'LinkedSpec::BindingRuntime::array_end_mutation($'.$target.', "'.$target.'", "'.$operation.'"'.$args.') }'
}

sub _uniform_binding_ambiguous_push_expr {
 my ($rule_or_target, $destination_or_value) = @_;
 return undef unless defined($rule_or_target) && $rule_or_target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return undef unless defined($destination_or_value) && $destination_or_value =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return 'do { require LinkedSpec::BindingRuntime; '
  .'my $__ls_push_entry = $$descr{spec}{'.$rule_or_target.'}; '
  .'my $__ls_push_handler = ref($__ls_push_entry) eq "CODE" ? $__ls_push_entry : '
  .'ref($__ls_push_entry) eq "HASH" ? $__ls_push_entry->{handler} : undef; '
  .'if (ref($__ls_push_handler) eq "CODE") { '
  .'$'.$destination_or_value.' = LinkedSpec::BindingRuntime::push_value($'.$destination_or_value.', "'.$destination_or_value.'", '
  .'$__ls_push_handler->($descr, $STRING, $minfo)) '
  .'} else { $'.$rule_or_target.' = LinkedSpec::BindingRuntime::push_value($'.$rule_or_target.', "'.$rule_or_target.'", $'.$destination_or_value.') } }'
}

sub _actionir_ast_retired_colon_scalar_slot_expr {
 my ($name) = @_;
 $name = '<unknown>' unless defined($name) && length($name);
 _trace_method_decision(
  phase => 'retired_colon_scalar_slot_expr',
  label => 'expr',
  decision => 'colon_scalar_slot_use_bare_read',
  taken => 1,
  context => { symbol => $name },
 );
 return 'do { my $__ls_actionir_unsupported_helper = "LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:colon_scalar_slot_use_bare_read"; undef }'
}

sub _actionir_ast_retired_hash_literal_fat_arrow_expr {
 _trace_method_decision(
  phase => 'retired_hash_literal_fat_arrow_expr',
  label => 'expr',
  decision => 'hash_literal_use_colon',
  taken => 1,
  context => {},
 );
 return 'do { my $__ls_actionir_unsupported_helper = "LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:hash_literal_use_colon"; undef }'
}

sub _actionir_ast_statement_method {
 my ($method, $source) = @_;
 return undef unless defined($method) && length($method);
 return $method
}

sub _actionir_ast_call_arg_sources {
 my ($node) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
 my @args;
 foreach my $arg (@{$node->{args} || []}) {
  my $arg_expr = _actionir_ast_value_source_expr($arg);
  return undef unless defined($arg_expr) && length($arg_expr);
  push @args, $arg_expr;
 }
 return \@args
}

# Aggregate literals are unambiguous explicit values. Reuse the existing typed
# mutation emitter in both semantic value lowering and its compatibility bridge.
# Other push shapes retain their child-dispatch, arity and target owners.
sub _lower_aggregate_push_value_call {
 my ($call, $deps) = @_;
 return undef unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'push' && ($call->{source_method} // 'push') eq 'push'
  && !$call->{trailing_block_arg}
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 my ($target, $payload) = @{$call->{args}};
 return undef unless ref($target) eq 'HASH' && ($target->{kind} // '') eq 'variable'
  && defined($target->{name}) && $target->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o
  && ($target->{source} // '') eq $target->{name}
  && ref($payload) eq 'HASH'
  && ($payload->{kind} // '') =~ /\A(?:array_literal|hash_literal)\z/o;
 # The statement owner also preserves value blocks that the partial source
 # projector cannot reconstruct; do not route them through raw DSL fallback.
 return undef unless defined($call->{source}) && length($call->{source});
 return _lower_push_statement($call->{source}, $deps)
}

sub _actionir_ast_expected_statement_method {
 my ($method, $expected) = @_;
 return 1 unless defined($expected);
 my @expected = ref($expected) eq 'ARRAY' ? @$expected : ($expected);
 foreach my $candidate (@expected) {
  return 1 if defined($candidate) && $method eq $candidate;
 }
 return 0
}

sub _actionir_ast_known_value_call_method {
 my ($method) = @_;
 return undef unless defined($method) && length($method);
 return '=' if $method eq '=';
 my $numeric_alias = _numeric_word_alias_helper_name($method);
 return $numeric_alias if defined($numeric_alias) && length($numeric_alias);
 state %known = map { $_ => 1 } qw(
  _trace_runtime_mark_event
  CAPTURE CAPTURE_IF save_cursor restore_cursor rewind_match_start rewind_entry_start
  if i when elseif elif else otherwise endif switch case default endcase endswitch while
  or and not eq ne gt ge lt le is_defined is_undefined is_empty is_nonempty
  return return_undef
  set
  call push push_back push_front pop_back pop_front set_key print say exit_now exit next
  trim lowercase uppercase length substr replace_substr rm_prefix rm_suffix cat
  str_eq str_ne str_gt str_ge str_lt str_le starts_with ends_with contains_substr matches coalesce coalesce_nonempty
  num_abs num_floor num_ceil num_round num_add num_sub num_mul num_div num_mod num_clamp
  num_min num_max num_eq num_ne num_gt num_ge num_lt num_le num_sum num_avg num_median num_range
  array hash copy flat flat_array flat_hash
  count first last drop_front take slice take_last drop_back concat_arrays split split_tagged_records
  sorted reversed contains index_of split_each trim_each filter_nonempty lowercase_each uppercase_each
  __array_value_split_each __array_value_trim_each __array_value_filter_nonempty __array_value_lowercase_each
  __array_value_uppercase_each __array_value_uniq __array_value_filter_match
  uniq filter_match count_keys sorted_keys sorted_values has_key merge_hash rename_key drop_keys pick_keys
  join_values
  input_slice input_text input_len input_end_pos input_end_line input_end_col
  entry_text entry_group entry_groups entry_named entry_has entry_map entry_named_map
  entry_line entry_start_line entry_col entry_start_col entry_len entry_start_pos entry_end_pos
  entry_end_line entry_end_col
  match_text match_group match_groups match_named match_has match_map match_named_map match_len
  match_start_pos match_end_pos match_start_line match_start_col match_end_line match_end_col match_line match_col
  cursor_pos cursor_line cursor_col cursor_rest cursor_rest_len
  capture capture_if capture_slice capture_slice_len capture_slice_length capture_slice_until_cursor
  capture_slice_until_cursor_len capture_until_boundary capture_take_until_cursor capture_take_until_cursor_len
  capture_slice_pos capture_slice_line capture_slice_col capture_slice_here
  start_capture_slice capture_rest capture_rest_len capture_rest_length capture_take_rest capture_take_rest_len
  capture_from_rule_start capture_len_from_rule_start capture_take_slice capture_take_slice_len capture_take_len
  start_capture_slice_from capture_from capture_len_from capture_take capture_take_len_from
  capture_rest_from capture_rest_len_from capture_take_rest_from capture_take_rest_len_from
  capture_until_cursor_from capture_until_cursor_len_from capture_take_until_cursor_from
  capture_take_until_cursor_len_from capture_between capture_len_between capture_take_between
  capture_take_between_len
  mark_here mark_input_start mark_input_end mark_entry_start mark_entry_end mark_match_start mark_match_end
  mark_copy mark_capture_slice clear_mark mark_exists mark_pos mark_line mark_col
  entry_slot gap_span gap_text gap_kind
 );
 return $method if $known{$method};
 return undef
}

sub reserves_user_function_name {
 my ($name) = @_;
 return 0 unless defined($name) && length($name);
 return 1 if defined(_actionir_ast_known_value_call_method($name));
 return 1 if _is_diagnostic_output_call_name($name);
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::CallableContract');
 return defined(LinkedSpec::CallableContract::builtin_contract('helper', $name));
}

sub _user_function_registry_by_name {
 my ($deps) = @_;
 return undef unless ref($deps) eq 'HASH';
 my $registry = $deps->{user_function_registry};
 return undef unless ref($registry) eq 'HASH';
 return ref($registry->{by_name}) eq 'HASH' ? $registry->{by_name} : undef
}

# Free defaults keep their lazy producer and published operand domains.
# Only ordinary positional calls join the existing actual-kind result guard.
sub _ordinary_free_default_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\Acoalesce(?:_nonempty)?\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} >= 2;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Free String helpers retain their Scalar/null producer and existing domains.
# Only canonical ordinary value arities join the actual-kind result guard.
sub _ordinary_free_string_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\A(?:trim|lowercase|uppercase|replace_substr|rm_prefix|rm_suffix|substr|cat)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY';
 my $name = $call->{name};
 my $count = @{$call->{args}};
 my $valid_arity = $name eq 'cat' ? $count >= 2
  : $name eq 'substr' ? ($count == 2 || $count == 3)
  : $name eq 'replace_substr' ? $count == 3
  : $name =~ /\Arm_(?:prefix|suffix)\z/o ? $count == 2
  : $count == 1;
 return 0 unless $valid_arity;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# String predicates keep their flag producers and text/regex operand domains.
# Only canonical ordinary two-value calls join result-kind guards. Regex nodes
# retain the existing matches operand representation, never a new source role.
sub _ordinary_free_string_predicate_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\A(?:starts_with|ends_with|contains_substr|matches)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 for my $index (0, 1) {
  my $value = $call->{args}[$index];
  return 0 unless ref($value) eq 'HASH';
  next if $index == 1 && $call->{name} eq 'matches' && ($value->{kind} // '') eq 'regex';
  return 0 unless ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Membership keeps its numeric flag and existing equality/null policy.
# Only canonical ordinary two-value calls join the result-kind guard.
sub _ordinary_free_contains_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'contains'
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Index lookups keep numeric zero and the existing missing/null result policy.
# Canonical two-value calls alone join result-kind dispatch.
sub _ordinary_free_index_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'index_of'
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Copy already owns generic typed values, including synthetic copy calls made
# when receiver prefixes fold. Keep that producer while retaining rejection.
sub _ordinary_copy_result_source {
 my ($call) = @_;
 return ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'copy'
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
}

# Hash views keep their existing source policy and ordered Array producer.
# Canonical one-value calls alone gain guarded result ownership.
sub _ordinary_free_hash_view_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\A(?:sorted_keys|sorted_values)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
 my $value = $call->{args}[0];
 return ref($value) eq 'HASH'
  && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
}

# Pure Hash-valued helpers retain their existing producers. Only the selected
# ordinary free/receiver arities gain result ownership; key splices stay intact.
sub _ordinary_hash_value_result_call {
 my ($call, $is_receiver) = @_;
 return 0 unless ref($call) eq 'HASH'
  && ($is_receiver || ($call->{kind} // '') eq 'call');
 my $method = $is_receiver ? ($call->{method} // '') : ($call->{name} // '');
 return 0 unless $method =~ /\A(?:merge_hash|set_key|rename_key|drop_keys|pick_keys)\z/o
  && ($call->{source_method} // $method) eq $method
  && !$call->{trailing_block_arg} && !$call->{receiver_trailing_block_arg}
  && ($is_receiver || (defined($call->{source}) && length($call->{source})))
  && ref($call->{args}) eq 'ARRAY';
 my $count = @{$call->{args}} + ($is_receiver ? 1 : 0);
 return 0 unless $method eq 'merge_hash' ? $count == 2
  : ($method eq 'set_key' || $method eq 'rename_key') ? $count == 3 : $count >= 2;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Ordinary Array transforms retain their existing producers and accepted arities.
# Only these canonical value forms gain result guards; list-splice roles stay out.
sub _ordinary_array_transform_result_call {
 my ($call, $is_receiver) = @_;
 return 0 unless ref($call) eq 'HASH'
  && ($is_receiver || ($call->{kind} // '') eq 'call');
 my $method = $is_receiver ? ($call->{method} // '') : ($call->{name} // '');
 return 0 unless $method =~ /\A(?:take|take_last|drop_front|drop_back|slice|sorted|reversed|concat_arrays)\z/o
  && ($call->{source_method} // $method) eq $method
  && !$call->{trailing_block_arg} && !$call->{receiver_trailing_block_arg}
  && ($is_receiver || (defined($call->{source}) && length($call->{source})))
  && ref($call->{args}) eq 'ARRAY';
 my $count = @{$call->{args}} + ($is_receiver ? 1 : 0);
 my $minimum = $method eq 'slice' ? 2 : 1;
 my $maximum = $method eq 'concat_arrays' ? undef
  : $method eq 'slice' ? 3 : ($method eq 'sorted' || $method eq 'reversed') ? 1 : 2;
 return 0 if $count < $minimum || (defined($maximum) && $count > $maximum);
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
  return 0 if ($value->{kind} // '') eq 'call'
   && ($value->{name} // '') =~ /\A(?:flat|flat_array|flat_hash)\z/o;
 }
 return 1
}

# Pure pipeline results are Arrays at their canonical ordinary arities.
# Regex operands belong only to the split/filter pattern position.
sub _ordinary_array_pipeline_result_call {
 my ($call, $is_receiver) = @_;
 return 0 unless ref($call) eq 'HASH'
  && ($is_receiver || ($call->{kind} // '') eq 'call');
 my $method = $is_receiver ? ($call->{method} // '') : ($call->{name} // '');
 return 0 unless $method =~ /\A(?:split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)\z/o
  && ($call->{source_method} // $method) eq $method
  && !$call->{trailing_block_arg} && !$call->{receiver_trailing_block_arg}
  && ($is_receiver || (defined($call->{source}) && length($call->{source})))
  && ref($call->{args}) eq 'ARRAY';
 my $pattern_method = $method eq 'split_each' || $method eq 'filter_match';
 my $count = @{$call->{args}} + ($is_receiver ? 1 : 0);
 return 0 unless $count == ($pattern_method ? 2 : 1);
 foreach my $index (0 .. $#{$call->{args}}) {
  my $value = $call->{args}[$index];
  return 0 unless ref($value) eq 'HASH';
  my $kind = $value->{kind} // '';
  if ($kind eq 'regex') {
   return 0 unless $pattern_method && $index == $#{$call->{args}};
   next;
  }
  return 0 unless $kind =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
  return 0 if $kind eq 'call' && ($value->{name} // '') =~ /\A(?:flat|flat_array|flat_hash)\z/o;
 }
 return 1
}

# Count keeps its numeric result and existing non-array zero source policy.
# Only canonical ordinary one-value calls join result-kind dispatch.
sub _ordinary_free_count_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'count'
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Length keeps its existing scalar/Array producer and nullable numeric result.
# Only canonical ordinary one-value calls join result-kind dispatch.
sub _ordinary_free_length_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'length'
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# CountKeys keeps Hash counts and the initial non-Hash zero policy.
# Only canonical ordinary one-value calls join result-kind dispatch.
sub _ordinary_free_key_count_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'count_keys'
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Scalar numeric calls keep their numeric producer and strict input domains.
# The one-Array min/max reducer is a separate source role.
sub _ordinary_free_numeric_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\Anum_(?:abs|floor|ceil|round|add|sub|mul|div|mod|clamp|min|max|eq|ne|gt|ge|lt|le)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY';
 my $name = $call->{name};
 my $count = @{$call->{args}};
 my $valid_arity = $name =~ /\Anum_(?:add|mul|min|max)\z/o ? $count >= 2
  : $name eq 'num_clamp' ? $count == 3
  : $name =~ /\Anum_(?:sub|div|mod|eq|ne|gt|ge|lt|le)\z/o ? $count == 2
  : $count == 1;
 return 0 unless $valid_arity;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Lexical comparisons retain their existing producer, flag kinds and domains.
# Only ordinary canonical two-operand calls join result-kind guards.
sub _ordinary_free_lexical_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\Astr_(?:eq|ne|gt|ge|lt|le)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Definedness keeps native predicate scalars and null-versus-defined domains.
# Only canonical ordinary one-value calls join result-kind guards.
sub _ordinary_free_definedness_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\Ais_(?:defined|undefined)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Emptiness keeps numeric flags and actual empty-value domains.
# Only canonical ordinary one-value calls join result-kind guards.
sub _ordinary_free_emptiness_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\Ais_(?:empty|nonempty)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Presence flags keep their numeric producer and source/key domains.
# Only canonical ordinary two-value calls join result-kind guards.
sub _ordinary_free_has_key_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'has_key'
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 foreach my $value (@{$call->{args}}) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
 }
 return 1
}

# Retained constructors keep their typed payload and list-context producer.
# Only ordinary boxed forms join result guards; selectors and splices stay out.
sub _ordinary_constructor_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') =~ /\A(?:array|hash)\z/o
  && ($call->{source_method} // $call->{name}) eq $call->{name}
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY';
 my $args = $call->{args};
 return 0 if $call->{name} eq 'hash' && @$args % 2;
 return 0 if @$args == 1 && ref($args->[0]) eq 'HASH'
  && ($args->[0]{kind} // '') eq 'variable';
 foreach my $value (@$args) {
  return 0 unless ref($value) eq 'HASH'
   && ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o;
  return 0 if ($value->{kind} // '') eq 'call'
   && ($value->{name} // '') =~ /\Aflat(?:_array|_hash)?\z/o;
  if (($value->{kind} // '') eq 'fluent_chain' && ref($value->{calls}) eq 'ARRAY'
      && @{$value->{calls}}) {
   return 0 if ($value->{calls}[-1]{method} // '') =~ /\Aflat(?:_array|_hash)?\z/o;
  }
 }
 return 1
}

# Assignment results keep their original value ABI and alias/copy semantics.
# Only the canonical plain-target call gains computed/result source guards.
sub _ordinary_set_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'set' && ($call->{source_method} // 'set') eq 'set'
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 my ($target, $value) = @{$call->{args}};
 return 0 unless ref($target) eq 'HASH' && ($target->{kind} // '') eq 'variable'
  && defined($target->{name}) && $target->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o
  && ($target->{source} // '') eq $target->{name} && ref($value) eq 'HASH';
 return ($value->{kind} // '') =~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o ? 1 : 0
}

# Only unambiguous explicit values join the read source role. Bare and numeric
# operands retain static-child/indexed-child precedence and their result policy.
sub _ordinary_explicit_push_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'push' && ($call->{source_method} // 'push') eq 'push'
  && !$call->{trailing_block_arg}
  && defined($call->{source}) && length($call->{source})
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 2;
 my ($target, $value) = @{$call->{args}};
 return 0 unless ref($target) eq 'HASH' && ($target->{kind} // '') eq 'variable'
  && defined($target->{name}) && $target->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o
  && ($target->{source} // '') eq $target->{name} && ref($value) eq 'HASH';
 return ($value->{kind} // '') =~ /\A(?:string|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o ? 1 : 0
}

# Static data-helper ownership for ordinary computed reads. Reuse the same
# known-name resolver that reserves helpers against registered functions, and
# the semantic value families; trace labels are not a grammar contract. Registered
# functions use only the explicit current compilation registry, never a value kind.
sub _actionir_ast_computed_data_call_method {
 my ($name, $registry, $call) = @_;
 return _ordinary_set_result_source($call) ? 'set' : undef
  if defined($name) && $name eq 'set';
 return _ordinary_explicit_push_result_source($call) ? 'push' : undef
  if defined($name) && $name eq 'push';
 # Physical rewind effects stay in the existing ABI; expose one boxed Number.
 if (defined($name) && $name =~ /\Arewind_(?:entry|match)_start\z/o) {
  return undef unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
   && ($call->{name} // '') eq $name && ($call->{source_method} // $name) eq $name
   && !$call->{trailing_block_arg} && ref($call->{args}) eq 'ARRAY' && !@{$call->{args}};
  return $name;
 }
 # These readonly context helpers already return boxed records or Strings.
 # Reuse their value ABI only for the existing zero-argument source form;
 # Parser's deferred fence and the lowering function-state fence remain first.
 if (defined($name) && $name =~ /\A(?:entry_slot|gap_span|gap_text|gap_kind)\z/o) {
  return undef unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
   && ($call->{name} // '') eq $name && ($call->{source_method} // $name) eq $name
   && !$call->{trailing_block_arg} && ref($call->{args}) eq 'ARRAY' && !@{$call->{args}};
  return $name;
 }
 # A child return is one source value. Admit only the existing bare static
 # rule-label spelling; Parser's deferred-body fence remains first. Invocation
 # itself still uses the ordinary call value owner and original child handler.
 if (defined($name) && $name eq 'call') {
  return undef unless ref($call) eq 'HASH'
   && ($call->{kind} // '') eq 'call' && ($call->{name} // '') eq 'call'
   && ($call->{source_method} // 'call') eq 'call'
   && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
  my $label = $call->{args}[0];
  return undef unless ref($label) eq 'HASH' && ($label->{kind} // '') eq 'variable'
   && defined($label->{name}) && $label->{name} =~ /\A\w+\z/o
   && defined($label->{source}) && $label->{source} eq $label->{name};
  return 'call';
 }
 # Immediate contextual with has its own metadata-approved source role. Keep
 # explicit callable values and the global known-name/function lookup unchanged.
 if (defined($name) && $name eq 'with' && ref($call) eq 'HASH'
     && ($call->{kind} // '') eq 'call' && ($call->{name} // '') eq 'with'
     && ($call->{source_method} // 'with') eq 'with'
     && ref($call->{args}) eq 'ARRAY' && @{$call->{args}}) {
  my $block = $call->{args}[-1];
  if (ref($block) eq 'HASH'
      && ($block->{kind} // '') =~ /\A(?:block_value|codeblock_argument)\z/o) {
   LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::CallableContract');
   my $contract = LinkedSpec::CallableContract::builtin_contract('helper', 'with');
   return 'with' if LinkedSpec::CallableContract::accepts_argument_count(
    $contract, $#{$call->{args}},
   );
  }
 }
 my $method = _actionir_ast_known_value_call_method($name);
 if (!defined($method)
     && defined(_user_function_definition_for_name({user_function_registry => $registry}, $name))) {
  return $name;
 }
 return undef unless defined($method);
 # These helpers expose list splices rather than one boxed source value.
 return undef if $method =~ /\Aflat(?:_array|_hash)?\z/o;
 return undef if _is_tree_traversal_receiver_method($method);
 if ($method eq 'if' || $method eq 'switch') {
  # Only inline value calls join the read grammar; headers and aliases retain
  # their control roles. The parser owns that distinction before this predicate.
  return undef unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
   && ($call->{name} // '') eq $method && ($call->{source_method} // $method) eq $method
   && !$call->{trailing_block_arg} && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} >= 2;
  return $method;
 }
 # These read-only context helpers already return boxed Array/Hash snapshots.
 # Other context, cursor and control helpers keep their existing source grammar.
 return $method if $method =~ /\A(?:entry|match)_(?:groups|map|named_map)\z/o;
 return $method if $method =~ /\A(?:array|hash|and|or|not)\z/o
  || _is_string_receiver_value_chain_method($method)
  || _is_array_receiver_value_chain_method($method)
  || _is_hash_receiver_value_chain_method($method)
  || defined(LinkedSpec::Numeric::scalar_helper_name($method))
  || defined(LinkedSpec::Numeric::array_helper_name($method));
 return undef
}

sub _ordinary_input_cursor_result_source {
 my ($call) = @_;
 return 0 unless ref($call) eq 'HASH';
 return _ordinary_input_cursor_result_source($call->{receiver})
  if ($call->{kind} // '') eq 'fluent_chain';
 return 0 unless ($call->{kind} // '') eq 'call' && ref($call->{args}) eq 'ARRAY';
 my $name = $call->{name} // '';
 return _ordinary_input_cursor_result_source($call->{args}[0])
  if $name eq 'with' && $call->{trailing_block_arg} && @{$call->{args}} == 2;
 return 0 if $call->{trailing_block_arg};
 if ($name =~ /\A(?:rewind_(?:entry|match)_start|gap_(?:text|kind))\z/o) {
  return !@{$call->{args}} && ($call->{source_method} // $name) eq $name;
 }
 return @{$call->{args}} == 2 if $name eq 'input_slice';
 return @{$call->{args}} == 0 && $name =~ /\A(?:input_(?:text|len|end_pos|end_line|end_col)|cursor_(?:pos|line|col|rest|rest_len))\z/o;
}

sub _user_function_body_is_active {
 my ($deps) = @_;
 return ref($deps) eq 'HASH' && ref($deps->{__user_function_call_stack}) eq 'ARRAY'
  && @{$deps->{__user_function_call_stack}};
}

sub _parser_state_helper_is_forbidden_in_function {
 my ($method, $deps) = @_;
 return 0 unless _user_function_body_is_active($deps);
 return LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', 'is_parser_state_helper', $method,
 );
}

sub _lower_static_named_capture_call_expr {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
 my $method = $node->{name} // '';
 return undef unless $method =~ /\A(?:entry|match)_(?:named|has)\z/o;
 return _actionir_ast_unsupported_helper_expr($method)
  if _user_function_body_is_active($deps) || $node->{trailing_block_arg}
   || ref($node->{args}) ne 'ARRAY' || @{$node->{args}} != 1;
 my $argument = $node->{args}[0];
 my $name;
 if (ref($argument) eq 'HASH' && ($argument->{kind} // '') eq 'string') {
  $name = $argument->{value};
 } elsif (ref($argument) eq 'HASH' && defined($argument->{source})
   && $argument->{source} =~ /\A\w+\z/o) {
  # Bare names identify captures; they do not read a working binding.
  $name = $argument->{source};
 }
 return _actionir_ast_unsupported_helper_expr($method) unless defined $name;
 my $key_expr = _actionir_ast_quote_string_source($name, "'");
 return LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_static_named_capture_value_expr',
  $method, $key_expr,
 );
}

sub _user_function_definition_for_name {
 my ($deps, $name) = @_;
 return undef unless defined($name) && $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 my $by_name = _user_function_registry_by_name($deps);
 return undef unless ref($by_name) eq 'HASH';
 my $definition = $by_name->{$name};
 return undef unless ref($definition) eq 'HASH'
              && ($definition->{kind} // '') eq 'user_function_definition';
 return $definition
}

# Staged bodies precede the complete registry. Give analysis and emission the
# same contextual parse without modifying that stored AST or its parse job.
# Keep this separate from name lookup: the parser itself consults that lookup.
sub _user_function_definition_for_lowering {
 my ($deps, $definition) = @_;
 return $definition unless ref($definition) eq 'HASH';
 my $body = $definition->{body_ast};
 return $definition unless ref($body) eq 'HASH'
  && defined($body->{source}) && ref($body->{source_span}) eq 'HASH';
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST::Parser');
 no warnings 'once';
 local $LinkedSpec::ActionIR::AST::Parser::_registered_function_registry = $deps->{user_function_registry};
 my $contextual_body = LinkedSpec::ActionIR::AST::Parser::parse_action_block(
  $body->{source}, {base_start => $body->{source_span}{start}});
 return {%$definition, body_ast => $contextual_body}
}

# A registered function's contextual final block runs in CodeblockRuntime.
# Its existing vocabulary must not acquire ordinary registered-result reads.
sub _actionir_ast_registered_codeblock_argument {
 my ($registry, $name, $before_count) = @_;
 my $definition = _user_function_definition_for_name({user_function_registry => $registry}, $name);
 return 0 unless ref($definition) eq 'HASH';
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::CallableContract');
 return LinkedSpec::CallableContract::accepts_argument_count(
  LinkedSpec::CallableContract::user_function_contract($definition), $before_count)
}

sub _contextual_codeblock_contract {
 my ($deps, $surface, $name) = @_;
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::CallableContract');
 my $contract = LinkedSpec::CallableContract::builtin_contract($surface, $name);
 return $contract if ref($contract) eq 'HASH';
 return undef unless $surface eq 'helper';
 my $definition = _user_function_definition_for_name($deps, $name);
 return LinkedSpec::CallableContract::user_function_contract($definition)
}

sub _normalize_contextual_codeblock_call_node {
 my ($deps, $surface, $node, $name) = @_;
 return { node => $node } unless ref($node) eq 'HASH';
 my $args = $node->{args};
 return { node => $node } unless ref($args) eq 'ARRAY';
 my $contract = _contextual_codeblock_contract($deps, $surface, $name);
 my $attached = $surface eq 'receiver'
  ? ($node->{receiver_trailing_block_arg} ? 1 : 0)
  : ($node->{trailing_block_arg} ? 1 : 0);
 return { error => $name } if $attached && ref($contract) ne 'HASH';
 return { node => $node } unless ref($contract) eq 'HASH' && @$args;
 my $final = $args->[-1];
 my $kind = ref($final) eq 'HASH' ? ($final->{kind} // '') : '';
 my $before_count = @$args - 1;
 my $accepted_count = LinkedSpec::CallableContract::accepts_argument_count($contract, $before_count);
 if ($surface eq 'receiver' && $kind ne 'block_value' && $accepted_count) {
  my %normalized = %$node;
  $normalized{trailing_block_arg} = 1;
  $normalized{receiver_trailing_block_arg} = 1;
  return { node => \%normalized, contract => $contract }
 }
 return { node => $node } unless $kind eq 'block_value';
 return { error => $name } unless $accepted_count;
 my $argument = LinkedSpec::CallableContract::contextual_argument_from_block($final);
 return { error => $name } unless ref($argument) eq 'HASH';
 my %normalized = %$node;
 my @normalized_args = @$args;
 $normalized_args[-1] = $argument;
 $normalized{args} = \@normalized_args;
 $normalized{trailing_block_arg} = 1;
 $normalized{receiver_trailing_block_arg} = 1 if $surface eq 'receiver';
 $normalized{contextual_codeblock_arg} = 1;
 return { node => \%normalized, contract => $contract }
}

sub _contextual_codeblock_runtime_record {
 my ($node) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'codeblock_argument';
 LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::CallableContract');
 return LinkedSpec::CallableContract::runtime_record_from_argument($node)
}

sub _with_value_body_deps {
 my ($deps) = @_;
 my $scoped = ref($deps) eq 'HASH' ? { %$deps } : {};
 $scoped->{__codeblock_scoped_value_present} = 1;
 my $outer_kind = $scoped->{bare_symbol_kind};
 $scoped->{bare_symbol_kind} = sub {
  return 'scalar' if defined($_[0]) && $_[0] eq 'value';
  return _bind_emission_dependency($outer_kind)->(@_) if ref($outer_kind) eq 'CODE';
  return undef
 };
 my @names = ref($scoped->{bare_symbol_names}) eq 'ARRAY'
  ? @{$scoped->{bare_symbol_names}} : ();
 push @names, 'value' unless grep { defined($_) && $_ eq 'value' } @names;
 $scoped->{bare_symbol_names} = \@names;
 if (ref($scoped->{__user_function_scalar_value_names}) eq 'HASH') {
  $scoped->{__user_function_scalar_value_names} = {
   %{$scoped->{__user_function_scalar_value_names}}, value => 1,
  };
 }
 return $scoped
}

sub _codeblock_variable_call_candidate { # A pure function cannot borrow callable names from its rule caller.
 my ($deps, $name) = @_;
 return 0 unless defined($name) && $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 my $function_names = ref($deps) eq 'HASH' ? $deps->{__user_function_scalar_value_names} : undef;
 return $function_names->{$name} ? 1 : 0 if ref($function_names) eq 'HASH';
 my $parameter_kinds = ref($deps) eq 'HASH' ? $deps->{__user_function_parameter_kinds} : undef;
 return 1 if ref($parameter_kinds) eq 'HASH' && ($parameter_kinds->{$name} // '') eq 'codeblock';
 return 0 unless ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE';
 my $selected_kind = $deps->{bare_symbol_kind};
 my $kind_callback = ref($selected_kind) eq 'CODE' ? $selected_kind : sub { return $selected_kind->(@_) };
 return ((_bind_emission_dependency($kind_callback)->($name) // '') eq 'scalar') ? 1 : 0
}
sub _codeblock_runtime_binding_expr {
 my ($deps, $required_name) = @_;
 return $deps->{__user_function_codeblock_binding_frame}
  if ref($deps) eq 'HASH' && defined($deps->{__user_function_codeblock_binding_frame});
 my %names;
 if (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_names}) eq 'ARRAY') {
  foreach my $name (@{$deps->{bare_symbol_names}}) {
   next unless defined($name) && $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
   next unless _codeblock_variable_call_candidate($deps, $name);
   $names{$name} = 1;
  }
 }
 if (ref($deps) eq 'HASH' && ref($deps->{__user_function_scalar_value_names}) eq 'HASH') {
  $names{$_} = 1 for grep { defined($_) && /\A[A-Za-z_][A-Za-z0-9_]*\z/o }
   keys %{$deps->{__user_function_scalar_value_names}};
 }
 $names{$required_name} = 1
  if defined($required_name) && $required_name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return '{'.join(', ', map { _actionir_ast_quote_string_source($_).' => \\$'.$_ } sort keys %names).'}'
}

sub _codeblock_runtime_presence_expr {
 my ($deps) = @_;
 my @names = ref($deps) eq 'HASH' && ref($deps->{nested_write_target_names}) eq 'ARRAY'
  ? @{$deps->{nested_write_target_names}} : ();
 my $scoped_value = ref($deps) eq 'HASH' && $deps->{__codeblock_scoped_value_present};
 @names = grep { defined($_) && !ref($_) && /\A[A-Za-z_][A-Za-z0-9_]*\z/o
  && !($scoped_value && $_ eq 'value') } @names;
 my @entries = map { _actionir_ast_quote_string_source($_).' => \\$__ls_binding_presence{'
  ._actionir_ast_quote_string_source($_).'}' } @names;
 if ($scoped_value) {
  push @entries, '"value" => \\$__ls_scoped_present';
  return 'do { my $__ls_scoped_present = 1; {'.join(', ', @entries).'} }';
 }
 return '{'.join(', ', @entries).'}'
}

sub _codeblock_runtime_invocation_expr {
 my ($deps) = @_;
 return $deps->{__codeblock_runtime_invocation}
  if ref($deps) eq 'HASH' && defined($deps->{__codeblock_runtime_invocation});
 # The current rule context is supplied at invocation, never captured in the
 # plain codeblock record. It preserves ambiguous push(rule, destination).
 my $rule_label = ref($deps) eq 'HASH' ? $deps->{rule_label} : undef;
 my $source_id = _actionir_ast_quote_string_source('action:'.($rule_label // '<action>'));
 my $base = '{ descriptor => $descr, input => $STRING, match_info => $minfo, action_source_id => '.$source_id.' }';
 my $definitions = _user_function_registry_by_name($deps);
 return $base unless ref($definitions) eq 'HASH' && keys %$definitions;

 # Internal argument/context names must survive nested inlined function bodies.
 # Keep them outside the complete registry's authored local/parameter inventory.
 my %names = map { $_ => 1 } @{$deps->{bare_symbol_names} || []};
 foreach my $stored_definition (values %$definitions) {
  my $definition = _user_function_definition_for_lowering($deps, $stored_definition);
  my $signature = _user_function_call_signature($definition);
  next unless ref($signature) eq 'HASH';
  $names{$_} = 1 for @{$signature->{positional_params}};
  $names{$signature->{rest_param}} = 1 if defined($signature->{rest_param});
  foreach my $decl (@{_user_function_local_decl_statements($definition)}) {
   $names{$1} = 1 if $decl =~ /\Amy [\$\@\%]([A-Za-z_][A-Za-z0-9_]*);/o;
  }
 }
 my @private_names;
 foreach my $stem (qw(__ls_codeblock_invocation __ls_registered_fn_args __ls_registered_fn_context)) {
  my $name = $stem;
  $name .= '_' while $names{$name};
  $names{$name} = 1;
  push @private_names, '$'.$name;
 }
 my ($context, $arguments, $function_context) = @private_names;
 my @entries;
 foreach my $name (sort keys %$definitions) {
  my $definition = _user_function_definition_for_name($deps, $name);
  my $signature = _user_function_call_signature($definition);
  next unless ref($signature) eq 'HASH';
  my @rejections;
  my $body_deps = {
   %$deps,
   __user_function_call_stack => [],
   __user_function_lowering_rejections => \@rejections,
   __codeblock_runtime_invocation => $function_context,
   __user_function_runtime_arguments => { name => $name, expression => $arguments },
  };
  my $call_source = $name.'('.join(', ', map { 'undef' } @{$signature->{positional_params}}).')';
  my $body = _lower_method_value_expr($call_source, $body_deps);
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::Diagnostics');
  my $diagnostic = LinkedSpec::ActionIR::Diagnostics::_find_unresolved_action_helpers(
   $body // '', [], $body_deps,
  );
  my $contract = _contextual_codeblock_contract($deps, 'helper', $name);
  my $entry = 'signature => '._actionir_ast_plain_data_expr($signature)
   .', final_codeblock_contract => '._actionir_ast_plain_data_expr($contract);
  if (!defined($body) || !length($body) || $diagnostic->{unresolved_helper_count}) {
   # Deferred dispatch must reject unsupported lowering, without counting an
   # unrelated, unused definition as an unresolved call in the rule source.
   my $failure = @rejections ? $rejections[0] : {
    code => 'user_function_body_unsupported', function_name => $name,
    unresolved_helpers => $diagnostic->{unresolved_helpers},
   };
   $entry .= ', lowering_error => '._actionir_ast_plain_data_expr($failure);
  } else {
   $entry .= ', call => sub { my ('.$arguments.', '.$function_context.') = @_; '
    .'my ($descr, $STRING, $minfo) = @{'.$function_context.'}{qw(descriptor input match_info)}; '
    .'return '.$body.'; }';
  }
  push @entries, _actionir_ast_quote_string_source($name).' => { '.$entry.' }';
 }
 my $active = _actionir_ast_plain_data_expr($deps->{__user_function_call_stack} || []);
 return 'do { my '.$context.' = { descriptor => $descr, input => $STRING, match_info => $minfo, '
  .'action_source_id => '.$source_id.', active_functions => '.$active.' }; '.$context.'->{registered_functions} = { '
  .join(', ', @entries).' }; '.$context.' }'
}

sub _split_leading_call_suffix {
 my ($source) = @_;
 return undef unless defined($source)
  && $source =~ /\A\s*([A-Za-z_][A-Za-z0-9_]*)\s*\(/o;
 my $open = index($source, '(');
 return undef if $open < 0;
 my ($depth, $quote, $escape) = (0, '', 0);
 for (my $idx = $open; $idx < length($source); ++$idx) {
  my $ch = substr($source, $idx, 1);
  if (length($quote)) {
   if ($escape) { $escape = 0; next; }
   if ($ch eq '\\') { $escape = 1; next; }
   if ($ch eq $quote) { $quote = ''; }
   next;
  }
  if ($ch eq '"' || $ch eq "'") { $quote = $ch; next; }
  if ($ch eq '(') { ++$depth; next; }
  next unless $ch eq ')';
  --$depth;
  next unless $depth == 0;
  return {
   call_source => substr($source, 0, $idx + 1),
   suffix => substr($source, $idx + 1),
  }
 }
 return undef
}

sub _user_function_call_signature {
 my ($definition) = @_;
 return undef unless ref($definition) eq 'HASH';
 my $version = $definition->{version};
 if (defined($version) && !ref($version) && $version == 1) {
  my $params = $definition->{params};
  my $arity = $definition->{arity};
  return undef unless ref($params) eq 'ARRAY'
                   && defined($arity) && !ref($arity) && $arity =~ /\A\d+\z/o
                   && $arity == @$params;
  return {
   positional_params => $params,
   rest_param => undef,
   min_arity => 0 + $arity,
   max_arity => 0 + $arity,
  }
 }
 return undef unless defined($version) && !ref($version) && $version == 2;
 my $signature = $definition->{signature};
 return undef unless ref($signature) eq 'HASH'
                  && ($signature->{kind} // '') eq 'callable_signature'
                  && ($signature->{version} // 0) == 1;
 my $params = $signature->{positional_params};
 my $rest_param = $signature->{rest_param};
 my $min_arity = $signature->{min_arity};
 return undef unless ref($params) eq 'ARRAY'
                  && defined($rest_param) && !ref($rest_param)
                  && $rest_param =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o
                  && defined($min_arity) && !ref($min_arity) && $min_arity =~ /\A\d+\z/o
                  && $min_arity == @$params
                  && exists($signature->{max_arity}) && !defined($signature->{max_arity});
 return {
  positional_params => $params,
  rest_param => $rest_param,
  min_arity => 0 + $min_arity,
  max_arity => undef,
 }
}

sub _user_function_call_stack_contains {
 my ($deps, $name) = @_;
 return 0 unless defined($name) && length($name);
 my $stack = ref($deps) eq 'HASH' ? $deps->{__user_function_call_stack} : undef;
 return 0 unless ref($stack) eq 'ARRAY';
 foreach my $active_name (@$stack) {
  return 1 if defined($active_name) && $active_name eq $name;
 }
 return 0
}

sub _user_function_deps_with_call {
 my ($deps, $name) = @_;
 my $base = ref($deps) eq 'HASH' ? { %$deps } : {};
 my $stack = ref($base->{__user_function_call_stack}) eq 'ARRAY'
  ? [@{$base->{__user_function_call_stack}}]
  : [];
 push @$stack, $name if defined($name) && length($name);
 $base->{__user_function_call_stack} = $stack;
 return $base
}

sub _user_function_record_local_decl {
 my ($decls, $params, $sigil, $name) = @_;
 return unless ref($decls) eq 'HASH';
 return unless defined($sigil) && $sigil =~ /\A[\$\@\%]\z/o;
 return unless defined($name) && $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return if _is_reserved_actionir_value_symbol($name);
 return if ref($params) eq 'HASH' && $params->{$name};
 return if ref($decls->{$name}) eq 'HASH'
        && $decls->{$name}{sigil} eq '$'
        && $sigil ne '$';
 $decls->{$name} = { sigil => $sigil, name => $name };
}

sub _user_function_collect_local_decls_from_node {
 my ($node, $decls, $params) = @_;
 return unless ref($node) eq 'HASH';
 my $kind = $node->{kind} // '';

 if ($kind eq 'raw_perl') {
  my $grouped_value = _ordinary_grouped_value_node($node);
  _user_function_collect_local_decls_from_node($grouped_value, $decls, $params) if $grouped_value;
  return;
 }

 if ($kind eq 'variable') {
  _user_function_record_local_decl($decls, $params, '$', $node->{name});
  return;
 }

 if ($kind eq 'receiver_mutation_chain') {
  my $receiver = $node->{receiver};
  _user_function_record_local_decl($decls, $params, '$', $receiver->{name})
   if ref($receiver) eq 'HASH'
   && defined($receiver->{name})
   && $receiver->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  my $callback = $node->{mutation}{callback}{body};
  _user_function_collect_local_decls_from_node($callback, $decls, $params)
   if ref($callback) eq 'HASH';
  return;
 }
 if ($kind eq 'colon_scalar_slot_removed') {
  return;
 }
 if ($kind eq 'hash_literal_fat_arrow_removed') {
  return;
 }

 if ($kind eq 'indexed_var') {
  _user_function_record_local_decl($decls, $params, '$', $node->{name});
  _user_function_collect_local_decls_from_node($node->{index}, $decls, $params);
  return;
 }

 if ($kind eq 'nested_access' || $kind eq 'value_access') {
  if ($kind eq 'value_access') {
   _user_function_collect_local_decls_from_node($node->{receiver}, $decls, $params);
  } else {
   _user_function_record_local_decl($decls, $params, '$', $node->{base});
  }
  foreach my $segment (@{$node->{segments} || []}) {
   next unless ref($segment) eq 'HASH' && ($segment->{kind} // '') eq 'index';
   _user_function_collect_local_decls_from_node($segment->{expr}, $decls, $params);
  }
  return;
 }

 if ($kind eq 'assign_scalar') {
  _user_function_record_local_decl($decls, $params, '$', $node->{name});
  _user_function_collect_local_decls_from_node($node->{value}, $decls, $params);
  return;
 }

 if ($kind eq 'assign_array_append') {
  _user_function_record_local_decl($decls, $params, '$', $node->{name});
  _user_function_collect_local_decls_from_node($node->{value}, $decls, $params);
  return;
 }

 if ($kind eq 'assign_hash_index') {
  _user_function_record_local_decl($decls, $params, '$', $node->{name});
  _user_function_collect_local_decls_from_node($node->{key}, $decls, $params);
  _user_function_collect_local_decls_from_node($node->{value}, $decls, $params);
  return;
 }

 if ($kind eq 'assign_nested_access') {
  _user_function_record_local_decl($decls, $params, '$', $node->{base});
  foreach my $segment (@{$node->{segments} || []}) {
   next unless ref($segment) eq 'HASH' && ($segment->{kind} // '') eq 'path_segment';
   _user_function_collect_local_decls_from_node($segment->{expression}, $decls, $params);
  }
  _user_function_collect_local_decls_from_node($node->{value}, $decls, $params);
  return;
 }

 if ($kind eq 'call') {
  my $name = $node->{name} // '';
  my $args = $node->{args} || [];
  if ($name eq 'set' && ref($args) eq 'ARRAY' && @$args >= 2) {
   my $target = $args->[0];
   if (ref($target) eq 'HASH') {
    if (($target->{kind} // '') eq 'variable') {
     _user_function_record_local_decl($decls, $params, '$', $target->{name});
    } elsif (($target->{kind} // '') eq 'call') {
     my $target_name = $target->{name} // '';
     my $target_args = $target->{args} || [];
     if (ref($target_args) eq 'ARRAY' && @$target_args) {
      my $target_arg = $target_args->[0];
      if (ref($target_arg) eq 'HASH' && ($target_arg->{kind} // '') eq 'variable') {
       _user_function_record_local_decl($decls, $params, '$', $target_arg->{name})
        if $target_name eq 'array';
       _user_function_record_local_decl($decls, $params, '$', $target_arg->{name})
        if $target_name eq 'hash';
      }
     }
    }
   }
  } elsif ($name eq 'set_key' && ref($args) eq 'ARRAY' && @$args >= 1) {
   my $target = $args->[0];
   if (ref($target) eq 'HASH' && ($target->{kind} // '') eq 'variable') {
    _user_function_record_local_decl($decls, $params, '$', $target->{name});
   }
  } elsif ($name eq 'push' && ref($args) eq 'ARRAY' && @$args >= 1) {
   my $target = $args->[0];
   if (ref($target) eq 'HASH') {
    if (($target->{kind} // '') eq 'variable') {
     _user_function_record_local_decl($decls, $params, '$', $target->{name});
    } elsif (($target->{kind} // '') eq 'call' && ($target->{name} // '') eq 'array') {
     my $target_args = $target->{args} || [];
     my $target_arg = ref($target_args) eq 'ARRAY' ? $target_args->[0] : undef;
     _user_function_record_local_decl($decls, $params, '$', $target_arg->{name})
      if ref($target_arg) eq 'HASH' && ($target_arg->{kind} // '') eq 'variable';
    }
   }
  } elsif ($name =~ /^(?:array|flat_array|copy)$/o && ref($args) eq 'ARRAY' && @$args == 1) {
   my $arg = $args->[0];
   if (ref($arg) eq 'HASH' && ($arg->{kind} // '') eq 'variable') {
    _user_function_record_local_decl($decls, $params, '$', $arg->{name});
    return;
   }
  } elsif ($name =~ /^(?:hash|flat_hash)$/o && ref($args) eq 'ARRAY' && @$args == 1) {
   my $arg = $args->[0];
   if (ref($arg) eq 'HASH' && ($arg->{kind} // '') eq 'variable') {
    _user_function_record_local_decl($decls, $params, '$', $arg->{name});
    return;
   }
  }

  foreach my $arg (@$args) {
   _user_function_collect_local_decls_from_node($arg, $decls, $params);
  }
  return;
 }

 if ($kind eq 'fluent_chain') {
  _user_function_collect_local_decls_from_node($node->{receiver}, $decls, $params);
  foreach my $call (@{$node->{calls} || []}) {
   next unless ref($call) eq 'HASH';
   foreach my $arg (@{$call->{args} || []}) {
    _user_function_collect_local_decls_from_node($arg, $decls, $params);
   }
  }
  return;
 }

 if ($kind eq 'array_literal') {
  foreach my $item (@{$node->{items} || []}) {
   _user_function_collect_local_decls_from_node($item, $decls, $params);
  }
  return;
 }

 if ($kind eq 'hash_literal') {
  foreach my $entry (@{$node->{entries} || []}) {
   next unless ref($entry) eq 'HASH';
   _user_function_collect_local_decls_from_node($entry->{key}, $decls, $params);
   _user_function_collect_local_decls_from_node($entry->{value}, $decls, $params);
  }
  return;
 }

 if ($kind eq 'block_value') {
  my $block = $node->{block};
  return unless ref($block) eq 'HASH';
  foreach my $stmt (@{$block->{statements} || []}) {
   _user_function_collect_local_decls_from_node($stmt, $decls, $params);
  }
  return;
 }

 if ($kind eq 'action_stmt') {
  _user_function_collect_local_decls_from_node($node->{expr}, $decls, $params);
  return;
 }
}

sub _user_function_local_decl_statements {
 my ($definition) = @_;
 return [] unless ref($definition) eq 'HASH';
 my $signature = _user_function_call_signature($definition);
 my @binding_names = ref($signature) eq 'HASH'
  ? (@{$signature->{positional_params}}, defined($signature->{rest_param}) ? $signature->{rest_param} : ())
  : ();
 my %params = map { $_ => 1 } @binding_names;
 my $nested_write_targets = _user_function_presence_targets($definition);
 my %decls;
 my $body_ast = $definition->{body_ast};
 if (ref($body_ast) eq 'HASH') {
  foreach my $stmt (@{$body_ast->{statements} || []}) {
   _user_function_collect_local_decls_from_node($stmt, \%decls, \%params);
  }
 }
 my @ordered;
 foreach my $key (sort keys %decls) {
  my $decl = $decls{$key};
  push @ordered, 'my '.$decl->{sigil}.$decl->{name}.';';
 }
 if (keys %$nested_write_targets) {
  my @present_params = grep { $nested_write_targets->{$_} } @binding_names;
  my $initializer = @present_params
   ? ' = ('.join(', ', map { '"'.$_.'" => 1' } @present_params).')'
   : '';
  push @ordered, 'my %__ls_binding_presence'.$initializer.';';
 }
 return \@ordered
}

# A deferred body may arrive only at invocation, so a caller cannot infer all
# writable names from that body's syntax. Track every scalar slot in this fresh
# function frame, including null parameters, using the existing binding inventory.
sub _user_function_presence_targets {
 my ($definition) = @_;
 my $targets = _user_function_nested_write_targets($definition);
 my $signature = _user_function_call_signature($definition);
 my @parameters = ref($signature) eq 'HASH'
  ? (@{$signature->{positional_params}}, defined($signature->{rest_param}) ? $signature->{rest_param} : ())
  : ();
 my %parameters = map { $_ => 1 } @parameters;
 $targets->{$_} = 1 for @parameters;
 my %decls;
 my $body = ref($definition) eq 'HASH' ? $definition->{body_ast} : undef;
 if (ref($body) eq 'HASH') {
  _user_function_collect_local_decls_from_node($_, \%decls, \%parameters)
   for @{$body->{statements} || []};
 }
 $targets->{$_} = 1 for grep { $decls{$_}{sigil} eq '$' } keys %decls;
 return $targets
}

sub _user_function_nested_write_targets {
 my ($definition) = @_;
 my %targets;
 my $visit;
 $visit = sub {
  my ($value) = @_;
  if (ref($value) eq 'ARRAY') {
   $visit->($_) for @$value;
   return;
  }
  return unless ref($value) eq 'HASH';
  if (($value->{kind} // '') eq 'assign_nested_access'
   && defined($value->{base})
   && $value->{base} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o) {
   $targets{$value->{base}} = 1;
  }
  if (($value->{kind} // '') eq 'receiver_mutation_chain'
   && ref($value->{receiver}) eq 'HASH'
   && defined($value->{receiver}{name})
   && $value->{receiver}{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o) {
   $targets{$value->{receiver}{name}} = 1;
  }
  $visit->($_) for values %$value;
 };
 $visit->($definition->{body_ast}) if ref($definition) eq 'HASH';
 return \%targets
}

sub _user_function_receiver_mutation_targets {
 my ($definition) = @_;
 my %targets;
 my $visit;
 $visit = sub {
  my ($value) = @_;
  if (ref($value) eq 'ARRAY') {
   $visit->($_) for @$value;
   return;
  }
  return unless ref($value) eq 'HASH';
  if (($value->{kind} // '') eq 'receiver_mutation_chain'
   && ref($value->{receiver}) eq 'HASH'
   && defined($value->{receiver}{name})
   && $value->{receiver}{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o) {
   $targets{$value->{receiver}{name}} = 1;
  }
  $visit->($_) for values %$value;
 };
 $visit->($definition->{body_ast}) if ref($definition) eq 'HASH';
 return \%targets
}

sub _user_function_scalar_value_name {
 my ($deps, $name) = @_;
 return 0 unless defined($name) && length($name);
 my $names = ref($deps) eq 'HASH' ? $deps->{__user_function_scalar_value_names} : undef;
 return 0 unless ref($names) eq 'HASH';
 return $names->{$name} ? 1 : 0
}

sub _actionir_ast_first_unknown_value_call_name {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH';
 my $kind = $node->{kind} // '';

 if ($kind eq 'call') {
  if (($node->{name} // '') eq 'with'
      && defined(_actionir_ast_computed_data_call_method('with', undef, $node))) {
   # Match the immediate source role without making with a global value name.
   # Validate ordinary value operands here; the typed with owner validates its
   # contextual body, including unknown helpers and pure-function state fences.
   my $args = $node->{args};
   for (my $index = 0; $index + 1 < @$args; ++$index) {
    my $unknown = _actionir_ast_first_unknown_value_call_name($args->[$index], $deps);
    return $unknown if defined($unknown) && length($unknown);
   }
   return undef;
  }
  my $method = _actionir_ast_known_value_call_method($node->{name});
  my $definition = _user_function_definition_for_name($deps, $node->{name});
  return $node->{name}
   unless (defined($method) && length($method))
       || ref($definition) eq 'HASH'
       || _codeblock_variable_call_candidate($deps, $node->{name});
  foreach my $arg (@{$node->{args} || []}) {
   my $unknown = _actionir_ast_first_unknown_value_call_name($arg, $deps);
   return $unknown if defined($unknown) && length($unknown);
  }
  return undef
 }

 if ($kind eq 'fluent_chain') {
  my $unknown = _actionir_ast_first_unknown_value_call_name($node->{receiver}, $deps);
  return $unknown if defined($unknown) && length($unknown);
  foreach my $call (@{$node->{calls} || []}) {
   next unless ref($call) eq 'HASH';
   my $method = $call->{method};
   if (($method // '') eq 'with') {
    # A nested computed read still owns its immediate contextual block.
    # Let the same typed with lowerer validate the body and its helper names.
    my $normalized = _normalize_contextual_codeblock_call_node($deps, 'receiver', $call, $method);
    return $method if defined($normalized->{error})
     || !$normalized->{node}{receiver_trailing_block_arg};
    next;
   }
   return $method
    unless _is_array_receiver_value_chain_method($method)
        || _is_hash_receiver_value_chain_method($method)
        || _is_string_receiver_value_chain_method($method)
        || _is_number_receiver_value_chain_method($method)
        || defined(_actionir_ast_known_value_call_method($method));
   foreach my $arg (@{$call->{args} || []}) {
    my $arg_unknown = _actionir_ast_first_unknown_value_call_name($arg, $deps);
    return $arg_unknown if defined($arg_unknown) && length($arg_unknown);
   }
  }
  return undef
 }

 if ($kind eq 'array_literal') {
  foreach my $item (@{$node->{items} || []}) {
   my $unknown = _actionir_ast_first_unknown_value_call_name($item, $deps);
   return $unknown if defined($unknown) && length($unknown);
  }
  return undef
 }

 if ($kind eq 'hash_literal') {
  foreach my $entry (@{$node->{entries} || []}) {
   foreach my $slot (qw(key value)) {
    my $unknown = _actionir_ast_first_unknown_value_call_name($entry->{$slot}, $deps);
    return $unknown if defined($unknown) && length($unknown);
   }
  }
  return undef
 }

 if ($kind eq 'indexed_var') {
  return _actionir_ast_first_unknown_value_call_name($node->{index}, $deps)
 }

 if ($kind eq 'nested_access' || $kind eq 'value_access') {
  if ($kind eq 'value_access') {
   my $unknown = _actionir_ast_first_unknown_value_call_name($node->{receiver}, $deps);
   return $unknown if defined($unknown) && length($unknown);
  }
  foreach my $segment (@{$node->{segments} || []}) {
   next unless ref($segment) eq 'HASH' && ($segment->{kind} // '') eq 'index';
   my $unknown = _actionir_ast_first_unknown_value_call_name($segment->{expr}, $deps);
   return $unknown if defined($unknown) && length($unknown);
  }
  return undef
 }

 if ($kind eq 'block_value') {
  my $block = $node->{block};
  return undef unless ref($block) eq 'HASH';
  my $statements = $block->{statements};
  return undef unless ref($statements) eq 'ARRAY';
  foreach my $stmt (@$statements) {
   next unless ref($stmt) eq 'HASH';
   my $unknown = _actionir_ast_first_unknown_value_call_name($stmt->{expr}, $deps);
   return $unknown if defined($unknown) && length($unknown);
  }
  return undef
 }

 return undef
}

sub _lower_dropped_value_statement {
 my ($expr, $deps) = @_;
 return undef unless defined $expr;
 my $trim_action_ir_value = (ref($deps) eq 'HASH' && ref($deps->{trim_action_ir_value}) eq 'CODE')
  ? $deps->{trim_action_ir_value}
  : undef;
 die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback 'trim_action_ir_value'"
  unless ref($trim_action_ir_value) eq 'CODE';

 my $trimmed = _bind_emission_dependency($trim_action_ir_value)->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 my $mark_statement = _lower_named_mark_write_statement($trimmed, $deps);
 return $mark_statement if defined($mark_statement);
 my $ast_node = _parse_method_statement_ast_expr($expr, $trimmed, $deps);
 return undef unless ref($ast_node) eq 'HASH' && ($ast_node->{kind} // '') ne 'raw_perl';

 my @operands = ($ast_node);
 if (($ast_node->{kind} // '') eq 'call' && ($ast_node->{name} // '') eq 'with') {
  my $args = $ast_node->{args};
  my $contract = _contextual_codeblock_contract($deps, 'helper', 'with');
  if (LinkedSpec::CallableContract::accepts_argument_count($contract, $#$args)) {
   # Standalone with accepts callback operands through its value lowerer.
   # The computed-read precheck retains its narrower contextual contract.
   @operands = @$args;
   my $final = $operands[-1];
   pop @operands if ref($final) eq 'HASH'
    && ($final->{kind} // '') =~ /\A(?:block_value|codeblock_argument)\z/o;
  }
 }
 for my $operand (@operands) {
  my $unknown = _actionir_ast_first_unknown_value_call_name($operand, $deps);
  return _actionir_ast_unsupported_helper_expr($unknown)
   if defined($unknown) && length($unknown);
 }

 my $lowered = _lower_method_value_expr($trimmed, $deps, $ast_node);
 return undef unless defined($lowered) && length($lowered);
 return undef if $lowered eq $trimmed;
 $lowered = '+'.$lowered if $lowered =~ /^\s*\{/s;
 return 'do { my $__ls_receiver_mutation_dropped = '.$lowered.'; undef }'
  if ($ast_node->{kind} // '') eq 'receiver_mutation_chain';
 return 'do { '.$lowered.'; undef }'
}

sub _lower_ast_call_statement {
 my ($expr_or_node, $expected_method, $deps) = @_;
 my $node = ref($expr_or_node) eq 'HASH'
  ? $expr_or_node
  : _parse_method_statement_ast_expr($expr_or_node, $expr_or_node, $deps);
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';

 my $method = _actionir_ast_statement_method($node->{name}, $node->{source});
 return undef unless defined($method) && length($method);
 return undef unless _actionir_ast_expected_statement_method($method, $expected_method);

 my $args = _actionir_ast_call_arg_sources($node);
 return undef unless $args;
 _trace_method_decision(
  phase => 'lower_ast_call_statement',
  label => 'call',
  decision => 'ast_statement_'.$method,
  taken => 1,
  context => { method => $method, argc => scalar(@$args) },
 );

 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 if ($method eq 'return') {
  my $nodes = $node->{args} || [];
  _trace_method_decision(
   phase => 'lower_ast_call_statement',
   label => 'call',
   decision => 'ast_return_statement',
   taken => 1,
   context => { argc => scalar(@$args) },
  );
  if (@$args >= 2) {
   my $label = $trim_action_ir_value->($args->[0]);
   return _actionir_ast_unsupported_helper_expr($method)
    unless defined($label) && $label =~ /^\w+$/o;
   my @payloads;
   foreach my $index (1 .. $#$args) {
    my $payload = _lower_return_payload_expr($args->[$index], $deps, $nodes->[$index]);
    $payload = $trim_action_ir_value->($args->[$index]) unless defined($payload) && length($payload);
    return _actionir_ast_unsupported_helper_expr($method)
     unless defined($payload) && length($payload);
    push @payloads, $payload;
   }
   return "return ['?$label:',  ".join(', ', @payloads)."]"
  }

  return _actionir_ast_unsupported_helper_expr($method) unless @$args == 1;
  my $payload = _lower_return_payload_expr($args->[0], $deps, $nodes->[0]);
  return _actionir_ast_unsupported_helper_expr($method) unless defined($payload) && length($payload);
  return "return $payload"
 }

 if ($method eq 'return_undef') {
  _trace_method_decision(
   phase => 'lower_ast_call_statement',
   label => 'call',
   decision => 'ast_return_undef_statement',
   taken => 1,
   context => {},
  );
  my $effective_args = $normalize_method_args_with_optional_scope->($args, 0, 0);
  return _actionir_ast_unsupported_helper_expr($method) unless $effective_args;
  return 'return undef'
 }

 if ($method eq 'set') {
  _trace_method_decision(
   phase => 'lower_ast_call_statement',
   label => 'call',
   decision => 'ast_set_statement',
   taken => 1,
   context => {},
  );
  my $value_source = $args->[-1];
  my $effective_args = $normalize_method_args_with_optional_scope->($args, 2, 2);
  return _actionir_ast_unsupported_helper_expr($method) unless $effective_args;
  my $lower_assign_statement = (ref($deps) eq 'HASH' && ref($deps->{lower_assign_statement}) eq 'CODE')
   ? $deps->{lower_assign_statement}
   : sub { return _lower_assign_statement($_[0], $_[1], $deps) };
  my $nodes = $node->{args} || [];
  my $outer_set_value_input = $_set_value_input;
  local $_set_value_input = {source => $value_source, ast => $nodes->[-1]};
  my $lowered = _bind_emission_dependency(ref($lower_assign_statement) eq 'CODE' ? $lower_assign_statement : sub { return $lower_assign_statement->(@_) })->($effective_args->[0], $effective_args->[1]);
  $_set_value_input = $outer_set_value_input;
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($lowered) && length($lowered);
  my $target = $trim_action_ir_value->($effective_args->[0]);
  return $lowered unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  my $guarded = _receiver_write_guarded_expr(
   $target,
   'helper:set',
   $node->{source_span},
   $deps,
   $lowered,
  );
  return defined($guarded) && length($guarded) ? $guarded : $lowered
 }

 if ($method eq 'set_key') {
  _trace_method_decision(
   phase => 'lower_ast_call_statement',
   label => 'call',
   decision => 'ast_set_key_statement',
   taken => 1,
   context => {},
  );
  my $effective_args = $normalize_method_args_with_optional_scope->($args, 3, 3);
  return _actionir_ast_unsupported_helper_expr($method) unless $effective_args;
  my $extract_hash_symbol_name = $require_dep->('extract_hash_symbol_name');
  my $lower_scalar_access_key_expr = $require_dep->('lower_scalar_access_key_expr');
  my $target_expr = $trim_action_ir_value->($effective_args->[0]);
  my $key_expr = $trim_action_ir_value->($effective_args->[1]);
  my $value_expr = $trim_action_ir_value->($effective_args->[2]);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($target_expr) && length($target_expr)
       && defined($key_expr) && length($key_expr)
       && defined($value_expr) && length($value_expr);
  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($hash_symbol) && length($hash_symbol);
  my $key_lowered = _lower_eager_block_key_expr($key_expr, $deps);
  $key_lowered = $lower_scalar_access_key_expr->($key_expr)
   unless defined($key_lowered) && length($key_lowered);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($key_lowered) && length($key_lowered);
  my $value_lowered = _lower_mutation_slot_value_expr($value_expr, $deps);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($value_lowered) && length($value_lowered);
  my $binding_symbol = _uniform_binding_target_symbol($target_expr, 'hash', $deps);
  if (defined($binding_symbol)) {
   my $inner = _uniform_binding_hash_index_set_expr($binding_symbol, $key_lowered, $value_lowered);
   return _receiver_write_guarded_expr(
    $binding_symbol,
    'helper:set_key',
    $node->{source_span},
    $deps,
    $inner,
   );
  }
  my $operands = 'my $__ls_set_key_key = '.$key_lowered.'; '
   .'my $__ls_set_key_value = '.$value_lowered.'; ';
  return 'do { '.$operands.'$'.$hash_symbol.'{$__ls_set_key_key} = $__ls_set_key_value }'
 }

 if ($method eq 'push') {
  _trace_method_decision(
   phase => 'lower_ast_call_statement',
   label => 'call',
   decision => 'ast_push_statement',
   taken => 1,
   context => { method => $method },
  );
  my $extract_array_symbol_name = $require_dep->('extract_array_symbol_name');
  my $effective_args;
  if (@$args == 2) {
   $effective_args = $args;
  } elsif ($method eq 'push' && @$args == 3) {
   my $scoped_target_expr = $trim_action_ir_value->($args->[1]);
   return undef unless defined($scoped_target_expr) && length($scoped_target_expr);
   return undef unless defined($extract_array_symbol_name->($scoped_target_expr))
                    || $scoped_target_expr =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
   $effective_args = [ $args->[1], $args->[2] ];
  } else {
   return _actionir_ast_unsupported_helper_expr($method);
  }
  my $lower_primitive_literal_expr = $require_dep->('lower_primitive_literal_expr');
  my $first_expr = $trim_action_ir_value->($effective_args->[0]);
  my $second_expr = $trim_action_ir_value->($effective_args->[1]);
  my $second_literal = $lower_primitive_literal_expr->($second_expr);
  if (defined($first_expr) && defined($second_expr)
   && $first_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o
   && $second_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o
   && !defined($second_literal)) {
   my $inner = _uniform_binding_ambiguous_push_expr($first_expr, $second_expr);
   return _receiver_write_guarded_expr(
    $first_expr,
    'helper:push',
    $node->{source_span},
    $deps,
    $inner,
   )
  }

  my $target_expr = $trim_action_ir_value->($effective_args->[0]);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($target_expr) && length($target_expr);
  my $target_symbol = $extract_array_symbol_name->($target_expr);
  if (!defined($target_symbol) && $target_expr =~ /^(\w+)$/o) {
   $target_symbol = $1;
  }
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($target_symbol) && length($target_symbol);
  my $value_expr = $trim_action_ir_value->($effective_args->[1]);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($value_expr) && length($value_expr);
  my $lowered_value = _lower_method_value_expr($value_expr, $deps);
  $lowered_value = $value_expr unless defined($lowered_value) && length($lowered_value);
  my $binding_symbol = _uniform_binding_target_symbol($target_expr, 'array', $deps);
  if (defined($binding_symbol)) {
   my $inner = _uniform_binding_array_push_expr($binding_symbol, $lowered_value);
   return _receiver_write_guarded_expr(
    $binding_symbol,
    'helper:push',
    $node->{source_span},
    $deps,
    $inner,
   );
  }
  return "push \@$target_symbol, $lowered_value"
 }

 return undef
}

sub _lower_ast_array_end_mutation_method_statement {
 my ($node, $deps) = @_;
 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'fluent_chain';
 my $calls = $node->{calls};
 return undef unless ref($calls) eq 'ARRAY' && @$calls == 1;
 my $call = $calls->[0];
 return undef unless ref($call) eq 'HASH';
 my $method = $call->{method};
 return undef unless defined($method) && $method =~ /^(?:push_front|push_back|pop_front|pop_back)$/o;
 _trace_method_decision(
  phase => 'lower_ast_array_end_mutation_method_statement',
  label => 'fluent_chain',
  decision => 'ast_array_end_'.$method,
  taken => 1,
  context => { method => $method },
 );

 my $args = $call->{args} || [];
 return _actionir_ast_unsupported_helper_expr($method)
  if $method =~ /^push_/o && @$args != 1;
 return _actionir_ast_unsupported_helper_expr($method)
  if $method =~ /^pop_/o && @$args != 0;

 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $extract_array_symbol_name = $require_dep->('extract_array_symbol_name');

 my $receiver_expr = _actionir_ast_value_source_expr($node->{receiver});
 return _actionir_ast_unsupported_helper_expr($method)
  unless defined($receiver_expr) && length($receiver_expr);
 my $target_symbol = $extract_array_symbol_name->($receiver_expr);
 if (!defined($target_symbol) && $receiver_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
  $target_symbol = $1;
 }
 return _actionir_ast_unsupported_helper_expr($method)
  unless defined($target_symbol) && length($target_symbol);

 if ($method eq 'push_back' || $method eq 'push_front') {
  my $value_expr = _actionir_ast_value_source_expr($args->[0]);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($value_expr) && length($value_expr);
  my $lowered_value = _lower_mutation_slot_value_expr($value_expr, $deps);
  return _actionir_ast_unsupported_helper_expr($method)
   unless defined($lowered_value) && length($lowered_value);
  my $binding_symbol = _uniform_binding_target_symbol($receiver_expr, 'array', $deps);
  if (defined($binding_symbol)) {
   my $inner = _uniform_binding_array_end_expr($binding_symbol, $method, $lowered_value);
   return _receiver_write_guarded_expr(
    $binding_symbol,
    $method,
    $node->{receiver}{source_span},
    $deps,
    $inner,
   );
  }
  return ($method eq 'push_back' ? 'push @' : 'unshift @').$target_symbol.', '.$lowered_value
 }

 my $binding_symbol = _uniform_binding_target_symbol($receiver_expr, 'array', $deps);
 if (defined($binding_symbol)) {
  my $inner = _uniform_binding_array_end_expr($binding_symbol, $method, undef);
  return _receiver_write_guarded_expr(
   $binding_symbol,
   $method,
   $node->{receiver}{source_span},
   $deps,
   $inner,
  );
 }
 return 'pop @'.$target_symbol if $method eq 'pop_back';
 return 'shift @'.$target_symbol if $method eq 'pop_front';
 return undef
}

sub _lower_ast_assignment_operator_statement {
 my ($node, $deps, $expected_kind) = @_;
 return undef unless ref($node) eq 'HASH';
 my $kind = $node->{kind} // '';
 return undef unless defined($expected_kind) && $kind eq $expected_kind;
 # Canonical source may omit malformed slots. Keep that RHS on its original
 # fallback rather than granting the new early boundary-value owner to it.
 if (_actionir_ast_has_unrecognized_boundary_call($node->{value})) {
  $deps = ref($deps) eq 'HASH'
   ? { %$deps, __actionir_boundary_source_fallback => 1 }
   : { __actionir_boundary_source_fallback => 1 };
 }
 _trace_method_decision(
  phase => 'lower_ast_assignment_operator_statement',
  label => 'assignment',
  decision => 'ast_'.$kind,
  taken => 1,
  context => { kind => $kind },
 );

 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $ast_value_source = sub {
  my ($value_node) = @_;
  return undef unless ref($value_node) eq 'HASH';
  if (($value_node->{kind} // '') eq 'variable' && _user_function_scalar_value_name($deps, $value_node->{name})) {
   my $scalar_read = _lower_source_slot_bare_scalar_read_expr($value_node->{name}, $deps);
   return $scalar_read if defined($scalar_read) && length($scalar_read);
  }
  return _actionir_ast_value_source_expr($value_node)
 };
 my $guarded = sub {
  my ($target, $attempt, $inner_expr) = @_;
  return undef unless defined($inner_expr) && length($inner_expr);
  return $inner_expr unless _receiver_mutation_target_is_tracked($target, $deps);
  my $span = $node->{source_span};
  return undef unless ref($span) eq 'HASH';
  return _receiver_write_guarded_expr(
   $target,
   $attempt,
   {
    start => $span->{start},
    end => $span->{start} + length($target),
   },
   $deps,
   $inner_expr,
  )
 };

 if ($kind eq 'assign_scalar') {
  _trace_method_decision(
   phase => 'lower_ast_assignment_operator_statement',
   label => 'assignment',
   decision => 'ast_scalar_assignment',
   taken => 1,
   context => { target => $node->{name} },
  );
  my $target = $node->{name};
  return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  my $source = $ast_value_source->($node->{value});
  return undef unless defined($source) && length($source);
  my $source_expr = _lower_value_binding_source_expr($source, $deps, $node->{value});
  return undef unless defined($source_expr) && length($source_expr);
  my $inner = _tracked_scalar_assignment_expr($target, $source_expr, $deps, 0);
  return $guarded->($target, 'assign', $inner)
 }

 if ($kind eq 'assign_array_append') {
  _trace_method_decision(
   phase => 'lower_ast_assignment_operator_statement',
   label => 'assignment',
   decision => 'ast_array_append_assignment',
   taken => 1,
   context => { target => $node->{name} },
  );
  my $target = $node->{name};
  return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  my $value = $ast_value_source->($node->{value});
  return undef unless defined($value) && length($value);
  my $lowered_value = _lower_mutation_slot_value_expr($value, $deps);
  return undef unless defined($lowered_value) && length($lowered_value);
  my $inner = _uniform_binding_array_push_expr($target, $lowered_value);
  return $guarded->($target, 'append', $inner)
 }

 if ($kind eq 'assign_hash_index') {
  _trace_method_decision(
   phase => 'lower_ast_assignment_operator_statement',
   label => 'assignment',
   decision => 'ast_hash_index_assignment',
   taken => 1,
   context => { target => $node->{name} },
  );
  my $target = $node->{name};
  return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  my $scalar_held = _lower_ast_scalar_held_hash_index_assignment_value_node($node, $deps);
  return $guarded->($target, 'nested_write', $scalar_held)
   if defined($scalar_held) && length($scalar_held);
  my $key = $ast_value_source->($node->{key});
  my $value = $ast_value_source->($node->{value});
  return undef unless defined($key) && length($key);
  return undef unless defined($value) && length($value);
  my $lower_scalar_access_key_expr = $require_dep->('lower_scalar_access_key_expr');
  my $key_lowered = $lower_scalar_access_key_expr->($key);
  return undef unless defined($key_lowered) && length($key_lowered);
	  my $value_lowered = _lower_mutation_slot_value_expr($value, $deps);
	  return undef unless defined($value_lowered) && length($value_lowered);
	  my $inner = '$'.$target.'{'.$key_lowered.'} = '.$value_lowered;
	  return $guarded->($target, 'nested_write', $inner)
 }

 if ($kind eq 'assign_nested_access') {
  _trace_method_decision(
   phase => 'lower_ast_assignment_operator_statement',
   label => 'assignment',
   decision => 'ast_nested_access_assignment',
   taken => 1,
   context => { target => $node->{base} },
  );
  return _lower_ast_nested_access_assignment_value_node($node, $deps)
 }

 return undef
}

sub _is_reserved_actionir_value_symbol {
 my ($name) = @_;
 return 0 unless defined($name) && length($name);
 return $name =~ /^(?:undef|true|false|descr|STRING|info|minfo|IMATCH|IMATCH_LIST|IMATCH_HASH|IINDEX|IPOS|LMATCH|LMATCH_LIST|LMATCH_HASH|LINDEX|LSPOS|CAPTURE)$/o ? 1 : 0
}

# Test the evaluated value once, independently of source spelling or host truthiness.
sub _lower_emptiness_value_test {
 my ($method, $value) = @_;
 return undef unless defined($value) && length($value);
 my $empty = 'do { my $__ls_is_empty_value = '.$value.'; '
  .'(!defined($__ls_is_empty_value) '
  .'|| (ref($__ls_is_empty_value) eq \'ARRAY\' && !@{$__ls_is_empty_value}) '
  .'|| (ref($__ls_is_empty_value) eq \'HASH\' && !scalar(keys %{$__ls_is_empty_value})) '
  .'|| (!ref($__ls_is_empty_value) && $__ls_is_empty_value eq \'\')) ? 1 : 0 }';
 return $empty if $method eq 'is_empty';
 return 'do { my $__ls_is_nonempty_empty = '.$empty.'; $__ls_is_nonempty_empty ? 0 : 1 }';
}

# Construct lazy selection from already-lowered values. Never reparse host
# container syntax as authored DSL; preserve each operand's typed AST lowering.
sub _lower_lazy_default_value_args {
 my ($method, $args) = @_;
 return undef unless defined($method) && $method =~ /\Acoalesce(?:_nonempty)?\z/o;
 return undef unless ref($args) eq 'ARRAY' && @$args >= 2;
 my @parts = @$args;
 my $tail = $method eq 'coalesce' ? pop(@parts) : 'undef';
 while (@parts) {
  my $head = pop @parts;
  if ($method eq 'coalesce') {
   $tail = 'do { my $__ls_coalesce = '.$head.'; defined($__ls_coalesce) ? $__ls_coalesce : '.$tail.' }';
  } else {
   # Compare a copy so numeric selections retain their original validity.
   $tail = 'do { my $__ls_coalesce_nonempty = '.$head.'; my $__ls_coalesce_nonempty_text = $__ls_coalesce_nonempty; (defined($__ls_coalesce_nonempty) && $__ls_coalesce_nonempty_text ne \'\') ? $__ls_coalesce_nonempty : '.$tail.' }';
  }
 }
 return $tail
}

#------------------------------------------------------------------------------
# Function: _lower_method_value_expr
# Purpose : Lower method DSL value expressions (`call(...)`, bare scalar reads,
#           `array(...)`, `input_slice(...)`, `copy(...)`, `merge_hash(...)`, `set_key(...)`,
#           `rename_key(...)`, `drop_keys(...)`, `pick_keys(...)`, `sorted(...)`, `reversed(...)`, `sorted_keys(...)`, `sorted_values(...)`,
#           `length(...)`, `substr(...)`, `replace_substr(...)`, `rm_prefix(...)`, `rm_suffix(...)`, `cat(...)`, `split(...)`, `num_abs(...)`, `num_floor(...)`, `num_ceil(...)`, `num_round(...)`, `num_sum(...)`, `num_avg(...)`, `num_median(...)`, `num_range(...)`, `num_add(...)`, `num_sub(...)`, `num_mul(...)`, `num_div(...)`, `num_mod(...)`, `num_clamp(...)`, `num_min(...)`, `num_max(...)`, `starts_with(...)`, `ends_with(...)`, `contains_substr(...)`, `matches(...)`, `coalesce_nonempty(...)`, `is_empty(...)`, `is_nonempty(...)`, `first(...)`, `last(...)`, `drop_front(...)`, `take(...)`, `slice(...)`, `take_last(...)`, `drop_back(...)`, `concat_arrays(...)`, `sorted(...)`, `reversed(...)`, `contains(...)`, `index_of(...)`,
#           `split_tagged_records(...)`, `flat(...)`, and typed eager
#           `and(...)` / `or(...)` / `not(...)`)
#           into Perl value expressions.
# Args    : ($expr, $deps)
# Returns : Perl expression string or undef
#------------------------------------------------------------------------------
sub _lower_method_value_expr {
 my ($expr, $deps, $provided_ast) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $split_action_ir_statements = $require_dep->('split_action_ir_statements');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');
 my $normalize_collection_args = sub {
  my ($args, $min_arity, $max_arity) = @_;
  return $normalize_method_args_with_optional_scope->($args, $min_arity, $max_arity, 1)
 };
 my $lower_direct_nested_access_value_expr = $require_dep->('lower_direct_nested_access_value_expr');
 my $raw_extract_array_symbol_name = $require_dep->('extract_array_symbol_name');
 my $raw_extract_hash_symbol_name = $require_dep->('extract_hash_symbol_name');
 my $extract_scalar_symbol_name = $require_dep->('extract_scalar_symbol_name');
 my $lower_scalar_access_key_expr = $require_dep->('lower_scalar_access_key_expr');
 my $lower_primitive_literal_expr = $require_dep->('lower_primitive_literal_expr');
 my $infer_scalar_container_kind = $require_dep->('infer_scalar_container_kind');
 my $split_top_level_csv = $require_dep->('split_top_level_csv');
 my $lower_array_pipeline_expr = $require_dep->('lower_array_pipeline_expr');
 my $strip_literal_delimiters = $require_dep->('strip_literal_delimiters');
 my $base_bare_symbol_kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
  ? $deps->{bare_symbol_kind}
  : sub { return undef };
 my $bare_symbol_kind = sub {
  my ($name) = @_;
  return 'scalar' if _user_function_scalar_value_name($deps, $name);
  return _bind_emission_dependency(ref($base_bare_symbol_kind) eq 'CODE' ? $base_bare_symbol_kind : sub { return $base_bare_symbol_kind->(@_) })->($name)
 };
 my $extract_array_symbol_name = sub {
  my ($candidate_expr) = @_;
  my $candidate = $trim_action_ir_value->($candidate_expr);
  if (defined($candidate) && $candidate =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
   return undef if (($bare_symbol_kind->($1) // '') eq 'scalar');
  }
  if (defined($candidate) && $candidate =~ /^array\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/o) {
   return undef if (($bare_symbol_kind->($1) // '') eq 'scalar');
  }
  return $raw_extract_array_symbol_name->($candidate_expr);
 };
 my $extract_hash_symbol_name = sub {
  my ($candidate_expr) = @_;
  my $candidate = $trim_action_ir_value->($candidate_expr);
  if (defined($candidate) && $candidate =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
   return undef if (($bare_symbol_kind->($1) // '') eq 'scalar');
  }
  if (defined($candidate) && $candidate =~ /^hash\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/o) {
   return undef if (($bare_symbol_kind->($1) // '') eq 'scalar');
  }
  return $raw_extract_hash_symbol_name->($candidate_expr);
 };
 my $remembered_bare_symbol_kind = sub {
  my ($candidate_expr) = @_;
  my $candidate = $trim_action_ir_value->($candidate_expr);
  return undef unless defined($candidate) && $candidate =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o;
  return $bare_symbol_kind->($1)
 };
 my $lower_scalar_bound_array_snapshot_expr = sub {
  my ($name) = @_;
  return undef unless defined($name) && $name =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
  return 'do { my $__ls_array_value = $'.$name.'; (defined($__ls_array_value) && ref($__ls_array_value) eq \'ARRAY\') ? [@{$__ls_array_value}] : [] }'
 };
 my $lower_scalar_bound_hash_snapshot_expr = sub {
  my ($name) = @_;
  return undef unless defined($name) && $name =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
  return 'do { my $__ls_hash_value = $'.$name.'; (defined($__ls_hash_value) && ref($__ls_hash_value) eq \'HASH\') ? { %{$__ls_hash_value} } : {} }'
 };
 my $array_container_prefix_re = qr/^array\s*\(/;
 my $hash_container_prefix_re = qr/^hash\s*\(/;
 my $array_symbol_expr_re = qr/^(?:array\s*\(\s*\w+\s*\)|\w+)$/;
 my $hash_symbol_expr_re = qr/^(?:hash\s*\(\s*\w+\s*\)|\w+)$/;
 my ($looks_like_array_value_expr, $looks_like_hash_value_expr);
 my ($lower_shape_literal_value_expr, $lower_shape_member_expr);
 my $split_top_level_fat_arrow = sub {
  my ($text) = @_;
  return undef unless defined $text;

  my $paren_depth = 0;
  my $brace_depth = 0;
  my $bracket_depth = 0;
  my $in_single_quote = 0;
  my $in_double_quote = 0;
  my $escape_next = 0;
  my $len = length($text);
  for (my $idx = 0; $idx < $len; ++$idx) {
   my $char = substr($text, $idx, 1);
   if ($in_single_quote) {
    if ($escape_next) { $escape_next = 0; }
    elsif ($char eq '\\') { $escape_next = 1; }
    elsif ($char eq "'") { $in_single_quote = 0; }
    next;
   }
   if ($in_double_quote) {
    if ($escape_next) { $escape_next = 0; }
    elsif ($char eq '\\') { $escape_next = 1; }
    elsif ($char eq '"') { $in_double_quote = 0; }
    next;
   }
   if ($char eq "'") { $in_single_quote = 1; next; }
   if ($char eq '"') { $in_double_quote = 1; next; }
   if ($char eq '(') { ++$paren_depth; next; }
   if ($char eq ')') { --$paren_depth if $paren_depth > 0; next; }
   if ($char eq '{') { ++$brace_depth; next; }
   if ($char eq '}') { --$brace_depth if $brace_depth > 0; next; }
   if ($char eq '[') { ++$bracket_depth; next; }
   if ($char eq ']') { --$bracket_depth if $bracket_depth > 0; next; }
   next unless $paren_depth == 0 && $brace_depth == 0 && $bracket_depth == 0;
   my $separator_len;
   if ($char eq '=' && $idx + 1 < $len && substr($text, $idx + 1, 1) eq '>') {
    return { retired_hash_literal_fat_arrow => 1 };
   } elsif ($char eq ':') {
    my $prev = $idx > 0 ? substr($text, $idx - 1, 1) : '';
    my $next = $idx + 1 < $len ? substr($text, $idx + 1, 1) : '';
    next if $prev eq ':' || $next eq ':';
    $separator_len = 1;
   } else {
    next;
   }
   my $lhs = $trim_action_ir_value->(substr($text, 0, $idx));
   my $rhs = $trim_action_ir_value->(substr($text, $idx + $separator_len));
   return undef unless defined($lhs) && length($lhs);
   return undef unless defined($rhs) && length($rhs);
   return [$lhs, $rhs];
  }
  return undef;
 };
 $lower_shape_member_expr = sub {
  my ($member_expr) = @_;
  return undef unless defined $member_expr;
  my $member = $trim_action_ir_value->($member_expr);
  return undef unless defined($member) && length($member);

  my $shape = $lower_shape_literal_value_expr->($member);
  return $shape if defined($shape) && length($shape);

  my $block = _lower_block_value_expr($member, $deps);
  return $block if defined($block) && length($block);

  my $bare_scalar_read = _lower_source_slot_bare_scalar_read_expr($member, $deps);
  return $bare_scalar_read if defined($bare_scalar_read) && length($bare_scalar_read);

  my $literal = $lower_primitive_literal_expr->($member);
  return $literal if defined($literal);

  my $direct_access = $lower_direct_nested_access_value_expr->($member);
  return $direct_access if defined($direct_access) && length($direct_access);

  my $member_call = $parse_method_function_expr->($member);
  if ($member_call) {
   my $lowered_call = _lower_method_value_expr($member, $deps);
   return $lowered_call if defined($lowered_call) && length($lowered_call) && $lowered_call ne $member;
  }

  return undef;
 };
 $lower_shape_literal_value_expr = sub {
  my ($shape_expr) = @_;
  return undef unless defined $shape_expr;
  my $shape = $trim_action_ir_value->($shape_expr);
  return undef unless defined($shape) && length($shape);
  return undef unless length($shape) >= 2;

  my $open = substr($shape, 0, 1);
  my $close = $open eq '[' ? ']' : $open eq '{' ? '}' : undef;
  return undef unless defined $close && substr($shape, -1, 1) eq $close;
  my $payload = substr($shape, 1, length($shape) - 2);
  $payload = $trim_action_ir_value->($payload);

  if ($open eq '[') {
   return '[]' unless defined($payload) && length($payload);
   my $items = $split_top_level_csv->($payload);
   return undef unless $items;
   my @lowered_items;
   foreach my $item (@$items) {
    my $lowered_item = $lower_shape_member_expr->($item);
    return undef unless defined($lowered_item) && length($lowered_item);
    push @lowered_items, _materialize_list_operand_expr($lowered_item);
   }
   return '['.join(', ', @lowered_items).']';
  }

  return '{}' unless defined($payload) && length($payload);
  my $entries = $split_top_level_csv->($payload);
  return undef unless $entries;
  my @lowered_pairs;
  foreach my $entry (@$entries) {
   my $pair = $split_top_level_fat_arrow->($entry);
   return _actionir_ast_retired_hash_literal_fat_arrow_expr()
    if ref($pair) eq 'HASH' && $pair->{retired_hash_literal_fat_arrow};
   return undef unless ref($pair) eq 'ARRAY';
   my $key_expr = $lower_shape_member_expr->($pair->[0]);
   my $value_expr = $lower_shape_member_expr->($pair->[1]);
   return undef unless defined($key_expr) && length($key_expr);
   return undef unless defined($value_expr) && length($value_expr);
   push @lowered_pairs, _materialize_list_operand_expr($key_expr).' => '._materialize_list_operand_expr($value_expr);
  }
  return '{'.join(', ', @lowered_pairs).'}';
 };
 my $lower_flat_list_value_expr = sub {
  my ($flat_expr) = @_;
  return undef unless defined $flat_expr;
  my $flat_trimmed = $trim_action_ir_value->($flat_expr);
  return undef unless defined($flat_trimmed) && length($flat_trimmed);
  my $flat_call = $parse_method_function_expr->($flat_trimmed);
  return undef unless $flat_call;

  my $method = $flat_call->{method} // '';
  if ($method eq 'flat') {
   my $flat_args = $normalize_method_args_with_optional_scope->($flat_call->{args} || [], 1, 1);
   return undef unless $flat_args;
   my $container_expr = $trim_action_ir_value->($flat_args->[0]);
   return undef unless defined($container_expr) && length($container_expr);

   if ($container_expr =~ $array_container_prefix_re) {
    if ($container_expr =~ /^array\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/o
     && (($bare_symbol_kind->($1) // '') eq 'scalar')) {
     return 'do { my $__ls_flat_array = $'.$1.'; (defined($__ls_flat_array) && ref($__ls_flat_array) eq \'ARRAY\') ? @{$__ls_flat_array} : () }';
    }
    my $array_symbol = $extract_array_symbol_name->($container_expr);
    return '@'.$array_symbol if defined($array_symbol) && length($array_symbol);
   }
   if ($looks_like_array_value_expr->($container_expr)) {
    my $lowered_array = _lower_method_value_expr($container_expr, $deps);
    return undef unless defined($lowered_array) && length($lowered_array);
    return 'do { my $__ls_flat_array = '.$lowered_array.'; (defined($__ls_flat_array) && ref($__ls_flat_array) eq \'ARRAY\') ? @{$__ls_flat_array} : () }';
   }
   if ($container_expr =~ $hash_container_prefix_re) {
    if ($container_expr =~ /^hash\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/o
     && (($bare_symbol_kind->($1) // '') eq 'scalar')) {
     return 'do { my $__ls_flat_hash = $'.$1.'; (defined($__ls_flat_hash) && ref($__ls_flat_hash) eq \'HASH\') ? %{$__ls_flat_hash} : () }';
    }
    my $hash_symbol = $extract_hash_symbol_name->($container_expr);
    return '%'.$hash_symbol if defined($hash_symbol) && length($hash_symbol);
   }
   if ($looks_like_hash_value_expr->($container_expr)) {
    my $lowered_hash = _lower_method_value_expr($container_expr, $deps);
    return undef unless defined($lowered_hash) && length($lowered_hash);
    return 'do { my $__ls_flat_hash = '.$lowered_hash.'; (defined($__ls_flat_hash) && ref($__ls_flat_hash) eq \'HASH\') ? %{$__ls_flat_hash} : () }';
   }
   return undef;
  }

  if ($method eq 'flat_array') {
   my $flat_args = $normalize_method_args_with_optional_scope->($flat_call->{args} || [], 1, 1);
   return undef unless $flat_args;
   my $array_expr = $trim_action_ir_value->($flat_args->[0]);
   return undef unless defined($array_expr) && length($array_expr);
   if ($array_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o
    && (($bare_symbol_kind->($1) // '') eq 'scalar')) {
    return 'do { my $__ls_flat_array = $'.$1.'; (defined($__ls_flat_array) && ref($__ls_flat_array) eq \'ARRAY\') ? @{$__ls_flat_array} : () }';
   }
   my $array_symbol = $extract_array_symbol_name->($array_expr);
   return '@'.$array_symbol if defined($array_symbol) && length($array_symbol);
   my $lowered_array = _lower_method_value_expr($array_expr, $deps);
   $lowered_array = $array_expr unless defined($lowered_array) && length($lowered_array);
   return undef unless defined($lowered_array) && length($lowered_array);
   return 'do { my $__ls_flat_array = '.$lowered_array.'; (defined($__ls_flat_array) && ref($__ls_flat_array) eq \'ARRAY\') ? @{$__ls_flat_array} : () }';
  }

  if ($method eq 'flat_hash') {
   my $flat_args = $normalize_method_args_with_optional_scope->($flat_call->{args} || [], 1, 1);
   return undef unless $flat_args;
   my $hash_expr = $trim_action_ir_value->($flat_args->[0]);
   return undef unless defined($hash_expr) && length($hash_expr);
   if ($hash_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o
    && (($bare_symbol_kind->($1) // '') eq 'scalar')) {
    return 'do { my $__ls_flat_hash = $'.$1.'; (defined($__ls_flat_hash) && ref($__ls_flat_hash) eq \'HASH\') ? %{$__ls_flat_hash} : () }';
   }
   my $hash_symbol = $extract_hash_symbol_name->($hash_expr);
   return '%'.$hash_symbol if defined($hash_symbol) && length($hash_symbol);
   my $lowered_hash = _lower_method_value_expr($hash_expr, $deps);
   $lowered_hash = $hash_expr unless defined($lowered_hash) && length($lowered_hash);
   return undef unless defined($lowered_hash) && length($lowered_hash);
   return 'do { my $__ls_flat_hash = '.$lowered_hash.'; (defined($__ls_flat_hash) && ref($__ls_flat_hash) eq \'HASH\') ? %{$__ls_flat_hash} : () }';
  }

 return undef;
 };
 my ($block_exit_looks_array_like, $block_value_exit_exprs);
 $block_value_exit_exprs = sub {
  my ($block_expr) = @_;
  my $payload = _extract_outer_brace_payload($block_expr, $trim_action_ir_value);
  return undef unless defined $payload;
  $payload = $trim_action_ir_value->($payload);
  return undef unless defined($payload) && length($payload);
  return undef if _has_top_level_fat_arrow($payload);

  my $statements = $split_action_ir_statements->($payload);
  return undef unless ref($statements) eq 'ARRAY' && @$statements;

  my @statements;
  foreach my $raw_statement (@$statements) {
   my $statement = $trim_action_ir_value->($raw_statement);
   push @statements, $statement if defined($statement) && length($statement);
  }
  return undef unless @statements;

  my @exits;
  for (my $idx = 0; $idx < @statements; ++$idx) {
   my $statement = $statements[$idx];
   my $call = $parse_method_function_expr->($statement);
   if ($call && ($call->{method} // '') eq 'return') {
    my $return_args = $normalize_method_args_with_optional_scope->($call->{args} || [], 1, 1);
    return undef unless $return_args;
    push @exits, $return_args->[0];
    next;
   }
   push @exits, $statement if $idx == $#statements;
  }

  return @exits ? \@exits : undef;
 };
 $block_exit_looks_array_like = sub {
  my ($exit_expr) = @_;
  return 0 unless defined $exit_expr;
  my $exit_trimmed = $trim_action_ir_value->($exit_expr);
  return 0 unless defined($exit_trimmed) && length($exit_trimmed);

  if (substr($exit_trimmed, 0, 1) eq '[') {
   my $shape = $lower_shape_literal_value_expr->($exit_trimmed);
   return 1 if defined($shape) && length($shape);
   return 0;
  }

  if (substr($exit_trimmed, 0, 1) eq '{') {
   my $nested_exits = $block_value_exit_exprs->($exit_trimmed);
   return 0 unless $nested_exits && @$nested_exits;
   foreach my $nested_exit (@$nested_exits) {
    return 0 unless $block_exit_looks_array_like->($nested_exit);
   }
   return 1;
  }

  return 1 if $exit_trimmed =~ $array_container_prefix_re;

  my $exit_call = $parse_method_function_expr->($exit_trimmed);
  return 0 unless $exit_call;
  my $exit_method = $exit_call->{method} // '';
  return 1 if $exit_method =~ /^(?:array|sorted|reversed|sorted_keys|sorted_values|drop_front|take|slice|take_last|drop_back|concat_arrays|split_tagged_records|split|split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match|__array_value_split_each|__array_value_trim_each|__array_value_filter_nonempty|__array_value_lowercase_each|__array_value_uppercase_each|__array_value_uniq|__array_value_filter_match|entry_groups|match_groups)$/o;
  if ($exit_method eq 'copy') {
   my $copy_args = $normalize_method_args_with_optional_scope->($exit_call->{args} || [], 1, 1);
   return 0 unless $copy_args;
   return $looks_like_array_value_expr->($copy_args->[0]) ? 1 : 0;
  }

  if ($exit_method eq 'coalesce') {
   my $exit_args = $normalize_method_args_with_optional_scope->($exit_call->{args} || [], 2, undef, 1);
   return 0 unless $exit_args && @$exit_args;
   foreach my $arg (@$exit_args) {
    next unless defined $arg;
    return 0 unless $block_exit_looks_array_like->($arg);
   }
   return 1;
  }

  return 0;
 };
 $looks_like_array_value_expr = sub {
  my ($candidate_expr) = @_;
  return 0 unless defined $candidate_expr;
  my $candidate_trimmed = $trim_action_ir_value->($candidate_expr);
  return 0 unless defined($candidate_trimmed) && length($candidate_trimmed);

  if (substr($candidate_trimmed, 0, 1) eq '{') {
   my $exits = $block_value_exit_exprs->($candidate_trimmed);
   return 0 unless $exits && @$exits;
   foreach my $exit (@$exits) {
    return 0 unless $block_exit_looks_array_like->($exit);
   }
   return 1;
  }

  if (substr($candidate_trimmed, 0, 1) eq '[') {
   my $shape = $lower_shape_literal_value_expr->($candidate_trimmed);
   return 1 if defined($shape) && length($shape);
  }

  return 1 if $candidate_trimmed =~ $array_container_prefix_re;

  my $remembered_kind = $remembered_bare_symbol_kind->($candidate_trimmed);
  return 0 if defined($remembered_kind) && $remembered_kind eq 'hash';
  return 1 if defined($remembered_kind) && $remembered_kind eq 'array';

  my $array_symbol = $extract_array_symbol_name->($candidate_trimmed);
  if (defined($array_symbol) && length($array_symbol) && $candidate_trimmed =~ /^\w+$/o) {
   return 1;
  }

  my $candidate_call = $parse_method_function_expr->($candidate_trimmed);
  return 0 unless $candidate_call;

  my $candidate_method = $candidate_call->{method} // '';
  return 1 if $candidate_method =~ /^(?:array|sorted|reversed|sorted_keys|sorted_values|drop_front|take|slice|take_last|drop_back|concat_arrays|split_tagged_records|split|split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match|__array_value_split_each|__array_value_trim_each|__array_value_filter_nonempty|__array_value_lowercase_each|__array_value_uppercase_each|__array_value_uniq|__array_value_filter_match|entry_groups|match_groups)$/o;

  if ($candidate_method eq 'coalesce') {
   my $candidate_args = $normalize_method_args_with_optional_scope->($candidate_call->{args} || [], 2, undef, 1);
   return 0 unless $candidate_args && @$candidate_args;

   my $saw_array_like = 0;
   foreach my $arg (@$candidate_args) {
    next unless defined $arg;
    return 0 if $looks_like_hash_value_expr->($arg);
    $saw_array_like ||= $looks_like_array_value_expr->($arg);
   }
   return $saw_array_like ? 1 : 0;
  }

  # `copy(X)` remains admissible to array-consuming helpers when X is known as
  # an array or is not statically typed; the emitted copy itself still checks
  # the one runtime binding's actual reference kind.
  if ($candidate_method eq 'copy') {
   my $copy_args = $normalize_method_args_with_optional_scope->($candidate_call->{args} || [], 1, 1);
   return 0 unless $copy_args;
   my $inner = $trim_action_ir_value->($copy_args->[0]);
   return 0 unless defined($inner) && length($inner);
   my $inner_kind = $remembered_bare_symbol_kind->($inner);
   return 0 if defined($inner_kind) && $inner_kind eq 'hash';
   return 1 if defined($inner_kind) && $inner_kind eq 'array';
   my $sym = $extract_array_symbol_name->($inner);
   return 1 if defined($sym) && length($sym) && $inner =~ $array_symbol_expr_re;
   return 0;
  }

  return 0;
 };
 $looks_like_hash_value_expr = sub {
  my ($candidate_expr) = @_;
  return 0 unless defined $candidate_expr;
  my $candidate_trimmed = $trim_action_ir_value->($candidate_expr);
  return 0 unless defined($candidate_trimmed) && length($candidate_trimmed);

  if (substr($candidate_trimmed, 0, 1) eq '{') {
   my $shape = $lower_shape_literal_value_expr->($candidate_trimmed);
   return 1 if defined($shape) && length($shape);
  }

  return 1 if $candidate_trimmed =~ $hash_container_prefix_re;

  my $remembered_kind = $remembered_bare_symbol_kind->($candidate_trimmed);
  return 0 if defined($remembered_kind) && $remembered_kind eq 'array';
  return 1 if defined($remembered_kind) && $remembered_kind eq 'hash';

  my $hash_symbol = $extract_hash_symbol_name->($candidate_trimmed);
  if (defined($hash_symbol) && length($hash_symbol) && $candidate_trimmed =~ /^\w+$/o) {
   return 1;
  }

  my $candidate_call = $parse_method_function_expr->($candidate_trimmed);
  return 0 unless $candidate_call;

  my $candidate_method = $candidate_call->{method} // '';
  return 1 if $candidate_method =~ /^(?:hash|merge_hash|set_key|rename_key|drop_keys|pick_keys|entry_map|entry_named_map|match_map|match_named_map)$/o;

  if ($candidate_method eq 'coalesce') {
   my $candidate_args = $normalize_method_args_with_optional_scope->($candidate_call->{args} || [], 2, undef, 1);
   return 0 unless $candidate_args && @$candidate_args;

   my $saw_hash_like = 0;
   foreach my $arg (@$candidate_args) {
    next unless defined $arg;
    return 0 if $looks_like_array_value_expr->($arg);
    $saw_hash_like ||= $looks_like_hash_value_expr->($arg);
   }
   return $saw_hash_like ? 1 : 0;
  }

  # Hash-consuming contexts accept `copy(X)` when X is statically known as a
  # hash. Untyped copies remain runtime-checked and explicit `flat_hash(...)`
  # supplies the hash-consuming context when needed.
  if ($candidate_method eq 'copy') {
   my $copy_args = $normalize_method_args_with_optional_scope->($candidate_call->{args} || [], 1, 1);
   return 0 unless $copy_args;
   my $inner = $trim_action_ir_value->($copy_args->[0]);
   return 0 unless defined($inner) && length($inner);
   my $inner_kind = $remembered_bare_symbol_kind->($inner);
   return 0 if defined($inner_kind) && $inner_kind eq 'array';
   return 1 if defined($inner_kind) && $inner_kind eq 'hash';
   my $array_sym = $extract_array_symbol_name->($inner);
   return 0 if defined($array_sym) && length($array_sym) && $inner =~ $array_symbol_expr_re;
   my $hash_sym = $extract_hash_symbol_name->($inner);
   return 1 if defined($hash_sym) && length($hash_sym) && $inner =~ $hash_symbol_expr_re;
   return 0;
  }

 return 0;
 };
 my $normalize_array_value_regex_expr = sub {
  my ($pattern_expr) = @_;
  my $pattern = $trim_action_ir_value->($pattern_expr // '');
  return undef unless defined($pattern) && length($pattern);
  return $pattern if $pattern =~ m{^/(?:\\.|[^/])*/[a-z]*$}io;

  my $literal = $strip_literal_delimiters->($pattern);
  return undef unless defined $literal;
  return '/'.quotemeta($literal).'/'
 };
 my $lower_array_value_source_expr = sub {
  my ($source_expr) = @_;
  my $target_expr = $trim_action_ir_value->($source_expr);
  return undef unless defined($target_expr) && length($target_expr);

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
    && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return '[@'.$array_symbol.']';
  }

  # Nested calls can serialize an already emitted function slot. Recover only
  # bindings known to this function's scalar-value scope before reading it.
  my ($scalar_slot) = $target_expr =~ /^\$([A-Za-z_][A-Za-z0-9_]*)$/o;
  my $source_name = defined($scalar_slot) && _user_function_scalar_value_name($deps, $scalar_slot)
   ? $scalar_slot : $target_expr;
  my $lowered_target = _lower_source_slot_bare_scalar_read_expr($source_name, $deps);
  unless (defined($lowered_target) && length($lowered_target)) {
   # An extracted or computed value can be an array without a static source
   # family. Lower the value once; the snapshot below checks its runtime kind.
   $lowered_target = _lower_method_value_expr($target_expr, $deps);
  }
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_array_value_source = '.$lowered_target.'; (defined($__ls_array_value_source) && ref($__ls_array_value_source) eq \'ARRAY\') ? [@{$__ls_array_value_source}] : [] }'
 };
 my $lower_array_pipeline_value_expr = sub {
  my ($call) = @_;
  return undef unless $call;
  my $method = $call->{method} // '';
  $method = '__array_value_'.$method
   if $method =~ /^(?:split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)$/o;
  return undef unless $method =~ /^__array_value_(split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)$/o;
  my $op = $1;

  my $args = $call->{args} || [];
  return undef unless ref($args) eq 'ARRAY';

  if ($op eq 'split_each') {
   my $effective_args = $normalize_method_args_with_optional_scope->($args, 2, 2);
   return undef unless $effective_args;
   my $source_expr = $lower_array_value_source_expr->($effective_args->[0]);
   return undef unless defined($source_expr) && length($source_expr);
   my $delimiter_source = $trim_action_ir_value->($effective_args->[1]);
   return undef unless defined($delimiter_source) && length($delimiter_source);
   # Keep authored literal/regex compatibility; dynamic scalar operands are values,
   # not pattern source. Evaluate once after the source snapshot, outside the map.
   unless ($delimiter_source =~ m{^/(?:\\.|[^/])*/[a-z]*$}io
     || $delimiter_source =~ /\A(?:"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')\z/s) {
    my $delimiter_value = _lower_method_value_expr($delimiter_source, $deps);
    return undef unless defined($delimiter_value) && length($delimiter_value);
    return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; my $__ls_array_pipeline_delimiter = '.$delimiter_value.'; (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\' && defined($__ls_array_pipeline_delimiter)) ? [map { split /\Q$__ls_array_pipeline_delimiter\E/, (defined($_) ? $_ : \'\') } @{$__ls_array_pipeline_source}] : [] }';
   }
   my $delimiter_expr = $normalize_array_value_regex_expr->($delimiter_source);
   return undef unless defined($delimiter_expr) && length($delimiter_expr);
   return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\') ? [map { split '.$delimiter_expr.', (defined($_) ? $_ : \'\') } @{$__ls_array_pipeline_source}] : [] }';
  }

  if ($op eq 'filter_match') {
   my $effective_args = $normalize_method_args_with_optional_scope->($args, 2, 2);
   return undef unless $effective_args;
   my $source_expr = $lower_array_value_source_expr->($effective_args->[0]);
   my $pattern_expr = $normalize_array_value_regex_expr->($effective_args->[1]);
   return undef unless defined($source_expr) && length($source_expr);
   return undef unless defined($pattern_expr) && length($pattern_expr);
   return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\') ? [grep { my $__ls_array_pipeline_candidate = $_; defined($__ls_array_pipeline_candidate) && $__ls_array_pipeline_candidate =~ '.$pattern_expr.' } @{$__ls_array_pipeline_source}] : [] }';
  }

  my $effective_args = $normalize_method_args_with_optional_scope->($args, 1, 1);
  return undef unless $effective_args;
  my $source_expr = $lower_array_value_source_expr->($effective_args->[0]);
  return undef unless defined($source_expr) && length($source_expr);

  if ($op eq 'trim_each') {
   return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\') ? [map { my $__ls_array_pipeline_item = defined($_) ? $_ : \'\'; $__ls_array_pipeline_item =~ s/^\s+|\s+$//g; $__ls_array_pipeline_item } @{$__ls_array_pipeline_source}] : [] }';
  }
  if ($op eq 'filter_nonempty') {
   return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\') ? [grep { my $__ls_array_pipeline_candidate = $_; defined($__ls_array_pipeline_candidate) && length($__ls_array_pipeline_candidate) } @{$__ls_array_pipeline_source}] : [] }';
  }
  if ($op eq 'lowercase_each') {
   return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\') ? [map { defined($_) ? LinkedSpec::UnicodeCaseMapping::lowercase($_) : undef } @{$__ls_array_pipeline_source}] : [] }';
  }
  if ($op eq 'uppercase_each') {
   return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\') ? [map { defined($_) ? LinkedSpec::UnicodeCaseMapping::uppercase($_) : undef } @{$__ls_array_pipeline_source}] : [] }';
  }
  if ($op eq 'uniq') {
   return 'do { my $__ls_array_pipeline_source = '.$source_expr.'; if (defined($__ls_array_pipeline_source) && ref($__ls_array_pipeline_source) eq \'ARRAY\') { my %__ls_array_pipeline_seen; [grep { my $__ls_array_pipeline_candidate = $_; my $__ls_array_pipeline_key = defined($__ls_array_pipeline_candidate) ? "S$__ls_array_pipeline_candidate" : "U"; !$__ls_array_pipeline_seen{$__ls_array_pipeline_key}++ } @{$__ls_array_pipeline_source}] } else { [] } }';
 }

 return undef
};
my $lower_internal_array_pipeline_target_expr = sub {
 my ($target_expr) = @_;
 return undef unless defined($target_expr) && $target_expr =~ /^\s*__array_value_/o;
 my $pipeline_deps = ref($deps) eq 'HASH' ? { %$deps } : {};
 delete $pipeline_deps->{__actionir_ast_value_lowering_compat_bridge};
 return _lower_method_value_expr($target_expr, $pipeline_deps)
};
# Copy each operand before numeric use so Perl caches representations locally.
my $lower_numeric_array_reducer_source_expr = sub {
 my ($method, $source_expr) = @_;
 return undef unless defined($method) && defined($source_expr) && length($source_expr);
 return 'do { my $__ls_num_sum_source = '.$source_expr.'; if (defined($__ls_num_sum_source) && ref($__ls_num_sum_source) eq \'ARRAY\') { my $__ls_num_sum_total = 0; my $__ls_num_sum_ok = 1; for my $__ls_num_sum_operand (@{$__ls_num_sum_source}) { my $__ls_num_sum_term = $__ls_num_sum_operand; if (!(defined($__ls_num_sum_term) && $__ls_num_sum_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_sum_ok = 0; last; } $__ls_num_sum_total += $__ls_num_sum_term; } $__ls_num_sum_ok ? $__ls_num_sum_total : undef } else { undef } }'
  if $method eq 'num_sum';
 return 'do { my $__ls_num_avg_source = '.$source_expr.'; if (defined($__ls_num_avg_source) && ref($__ls_num_avg_source) eq \'ARRAY\') { my $__ls_num_avg_total = 0; my $__ls_num_avg_count = 0; my $__ls_num_avg_ok = 1; for my $__ls_num_avg_operand (@{$__ls_num_avg_source}) { my $__ls_num_avg_term = $__ls_num_avg_operand; if (!(defined($__ls_num_avg_term) && $__ls_num_avg_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_avg_ok = 0; last; } $__ls_num_avg_total += $__ls_num_avg_term; $__ls_num_avg_count++; } $__ls_num_avg_ok ? ($__ls_num_avg_count ? ($__ls_num_avg_total / $__ls_num_avg_count) : undef) : undef } else { undef } }'
  if $method eq 'num_avg';
 return 'do { my $__ls_num_median_source = '.$source_expr.'; if (defined($__ls_num_median_source) && ref($__ls_num_median_source) eq \'ARRAY\') { my @__ls_num_median_terms = @{$__ls_num_median_source}; my $__ls_num_median_ok = 1; for my $__ls_num_median_term (@__ls_num_median_terms) { if (!(defined($__ls_num_median_term) && $__ls_num_median_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_median_ok = 0; last; } } if ($__ls_num_median_ok && @__ls_num_median_terms) { @__ls_num_median_terms = sort { $a <=> $b } @__ls_num_median_terms; my $__ls_num_median_count = scalar(@__ls_num_median_terms); my $__ls_num_median_mid = int($__ls_num_median_count / 2); ($__ls_num_median_count % 2) ? LinkedSpec::Numeric::array_selected_value($__ls_num_median_terms[$__ls_num_median_mid]) : (($__ls_num_median_terms[$__ls_num_median_mid - 1] + $__ls_num_median_terms[$__ls_num_median_mid]) / 2) } else { undef } } else { undef } }'
  if $method eq 'num_median';
 return 'do { my $__ls_num_range_source = '.$source_expr.'; if (defined($__ls_num_range_source) && ref($__ls_num_range_source) eq \'ARRAY\') { my $__ls_num_range_min; my $__ls_num_range_max; my $__ls_num_range_seen = 0; my $__ls_num_range_ok = 1; for my $__ls_num_range_operand (@{$__ls_num_range_source}) { my $__ls_num_range_term = $__ls_num_range_operand; if (!(defined($__ls_num_range_term) && $__ls_num_range_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_range_ok = 0; last; } if ($__ls_num_range_seen) { $__ls_num_range_min = $__ls_num_range_term if $__ls_num_range_term < $__ls_num_range_min; $__ls_num_range_max = $__ls_num_range_term if $__ls_num_range_term > $__ls_num_range_max; } else { $__ls_num_range_min = $__ls_num_range_term; $__ls_num_range_max = $__ls_num_range_term; $__ls_num_range_seen = 1; } } $__ls_num_range_ok ? ($__ls_num_range_seen ? ($__ls_num_range_max - $__ls_num_range_min) : undef) : undef } else { undef } }'
  if $method eq 'num_range';
 return 'do { my $__ls_num_min_source = '.$source_expr.'; if (defined($__ls_num_min_source) && ref($__ls_num_min_source) eq \'ARRAY\') { my $__ls_num_min_value; my $__ls_num_min_ok = 1; for my $__ls_num_min_operand (@{$__ls_num_min_source}) { my $__ls_num_min_term = $__ls_num_min_operand; if (!(defined($__ls_num_min_term) && $__ls_num_min_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_min_ok = 0; last; } $__ls_num_min_value = defined($__ls_num_min_value) ? ($__ls_num_min_term < $__ls_num_min_value ? $__ls_num_min_term : $__ls_num_min_value) : $__ls_num_min_term; } $__ls_num_min_ok ? LinkedSpec::Numeric::array_selected_value($__ls_num_min_value) : undef } else { undef } }'
  if $method eq 'num_min';
 return 'do { my $__ls_num_max_source = '.$source_expr.'; if (defined($__ls_num_max_source) && ref($__ls_num_max_source) eq \'ARRAY\') { my $__ls_num_max_value; my $__ls_num_max_ok = 1; for my $__ls_num_max_operand (@{$__ls_num_max_source}) { my $__ls_num_max_term = $__ls_num_max_operand; if (!(defined($__ls_num_max_term) && $__ls_num_max_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_max_ok = 0; last; } $__ls_num_max_value = defined($__ls_num_max_value) ? ($__ls_num_max_term > $__ls_num_max_value ? $__ls_num_max_term : $__ls_num_max_value) : $__ls_num_max_term; } $__ls_num_max_ok ? LinkedSpec::Numeric::array_selected_value($__ls_num_max_value) : undef } else { undef } }'
  if $method eq 'num_max';
 return undef
};
 my $legacy_method_value_expr = sub {
  my ($source_expr, $source_span) = @_;
  return undef unless defined $source_expr;
  my $source_trimmed = $trim_action_ir_value->($source_expr);
  return undef unless defined($source_trimmed) && length($source_trimmed);
  my $compat_deps = ref($deps) eq 'HASH'
   ? { %$deps, __actionir_ast_value_lowering_compat_bridge => 1 }
   : { __actionir_ast_value_lowering_compat_bridge => 1 };
  my $effective_source_span = ref($deps) eq 'HASH'
   && ref($deps->{actionir_source_span}) eq 'HASH'
   ? $deps->{actionir_source_span}
   : $source_span;
  $compat_deps->{actionir_source_span} = $effective_source_span
   if ref($effective_source_span) eq 'HASH';
  return _lower_method_value_expr($source_trimmed, $compat_deps)
 };
 my %ast_value_only_call_arity = (
  input_slice      => [2, 2],
  trim             => [1, 1],
  lowercase        => [1, 1],
  uppercase        => [1, 1],
  length           => [1, 1],
  substr           => [2, 3],
  replace_substr   => [3, 3],
  rm_prefix        => [2, 2],
  rm_suffix        => [2, 2],
  cat              => [2, undef],
  str_eq           => [2, 2],
  str_ne           => [2, 2],
  str_gt           => [2, 2],
  str_ge           => [2, 2],
  str_lt           => [2, 2],
  str_le           => [2, 2],
  starts_with      => [2, 2],
  ends_with        => [2, 2],
  contains_substr  => [2, 2],
  matches          => [2, 2],
  coalesce         => [2, undef],
  coalesce_nonempty => [2, undef],
  is_empty         => [1, 1],
  is_nonempty      => [1, 1],
  is_defined       => [1, 1],
  is_undefined     => [1, 1],
  num_abs          => [1, 1],
  num_floor        => [1, 1],
  num_ceil         => [1, 1],
  num_round        => [1, 1],
  num_add          => [2, undef],
  num_sub          => [2, 2],
  num_mul          => [2, undef],
  num_div          => [2, 2],
  num_mod          => [2, 2],
  num_clamp        => [3, 3],
  num_min          => [2, undef],
  num_max          => [2, undef],
  num_eq           => [2, 2],
  num_ne           => [2, 2],
  num_gt           => [2, 2],
  num_ge           => [2, 2],
  num_lt           => [2, 2],
  num_le           => [2, 2],
 );
 my %ast_aggregate_call_arity = (
  array                => [0, undef],
  hash                 => [0, undef],
  copy                 => [1, 1],
  flat                 => [1, 1],
  flat_array           => [1, 1],
  flat_hash            => [1, 1],
  count                => [1, 1],
  first                => [1, 1],
  last                 => [1, 1],
  drop_front           => [1, 2],
  take                 => [1, 2],
  slice                => [2, 3],
  take_last            => [1, 2],
  drop_back            => [1, 2],
  concat_arrays        => [1, undef],
  split                => [2, 2],
  split_tagged_records => [3, undef],
  sorted               => [1, 1],
  reversed             => [1, 1],
  contains             => [2, 2],
  index_of             => [2, 2],
  split_each           => [2, 2],
  trim_each            => [1, 1],
  filter_nonempty      => [1, 1],
  lowercase_each       => [1, 1],
  uppercase_each       => [1, 1],
  uniq                 => [1, 1],
  filter_match         => [2, 2],
  count_keys           => [1, 1],
  sorted_keys          => [1, 1],
  sorted_values        => [1, 1],
  has_key              => [2, 2],
  merge_hash           => [1, undef],
  set_key              => [3, 3],
  rename_key           => [3, 3],
  drop_keys            => [2, undef],
  pick_keys            => [2, undef],
  join_values          => [2, 2],
  entry_groups         => [0, 0],
  match_groups         => [0, 0],
  entry_map            => [0, 0],
  entry_named_map      => [0, 0],
  match_map            => [0, 0],
  match_named_map      => [0, 0],
  num_sum              => [1, 1],
  num_avg              => [1, 1],
  num_median           => [1, 1],
  num_range            => [1, 1],
  num_min              => [1, undef],
  num_max              => [1, undef],
 );
 my $normalize_ast_call_method = sub {
  my ($method) = @_;
  return undef unless defined($method) && length($method);
  my $numeric_alias = _numeric_word_alias_helper_name($method);
  return $numeric_alias if defined($numeric_alias) && length($numeric_alias);
  return $method
 };
 my $ast_call_method_with_arity = sub {
  my ($method, $argc, $arity_map) = @_;
  $method = $normalize_ast_call_method->($method);
  return undef unless defined($method) && length($method);
  my $arity = $arity_map->{$method};
  return undef unless ref($arity) eq 'ARRAY';
  return undef if $argc < $arity->[0];
  return undef if defined($arity->[1]) && $argc > $arity->[1];
  return $method
 };
 my $ast_value_only_call_method = sub {
  my ($method, $argc) = @_;
  return $ast_call_method_with_arity->($method, $argc, \%ast_value_only_call_arity)
 };
 my $ast_aggregate_call_method = sub {
  my ($method, $argc) = @_;
  return $ast_call_method_with_arity->($method, $argc, \%ast_aggregate_call_arity)
 };
 my $ast_known_call_method = sub {
  my ($method) = @_;
  $method = $normalize_ast_call_method->($method);
  return undef unless defined($method) && length($method);
  return $method
   if exists $ast_value_only_call_arity{$method}
   || exists $ast_aggregate_call_arity{$method};
  return undef
 };
 my $unsupported_ast_helper_expr = sub {
  my ($method) = @_;
  $method = $ast_known_call_method->($method);
  return undef unless defined($method) && $method =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  return 'do { my $__ls_actionir_unsupported_helper = "LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:'.$method.'"; undef }'
 };
 my $lower_ast_value_node;
 my $lower_ast_value_only_call_node;
 my $lower_ast_aggregate_call_node;
 my $lower_ast_fluent_chain_node;
 my $lower_ast_receiver_mutation_chain_node;
 my $lower_ast_scalar_assignment_value_node;
 my $lower_ast_user_function_call_node;
 my $lower_ast_codeblock_variable_call_node;
 my $lower_ast_with_trailing_block_call_node;
 my $lower_ast_logical_call_node;
 my $ast_expr_source_node;
 my $lower_ast_supported_call_source_node;
 $lower_ast_logical_call_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
  my $helper = $node->{name} // '';
  return undef unless $helper eq 'and' || $helper eq 'or' || $helper eq 'not';
  my $args = $node->{args};
  return undef unless ref($args) eq 'ARRAY';
  my $argc = scalar @$args;
  my $valid = $helper eq 'not' ? ($argc == 1) : ($argc >= 1);
  unless ($valid) {
   _trace_method_decision(
    phase => 'lower_ast_logical_call_node',
    label => 'logical',
    decision => 'arity_rejected_before_operands',
    taken => 1,
    context => { helper => $helper, actual_arity => $argc },
   );
   return _runtime_logical_arity_expr($helper, $argc, $deps)
  }

  my @lowered_args;
  foreach my $arg (@$args) {
   my $arg_expr = ref($lower_ast_value_node) eq 'CODE'
    ? $lower_ast_value_node->($arg, { bare_scalar_read => 1 })
    : undef;
   my $source = _actionir_ast_value_source_expr($arg);
   $source = $arg->{source}
    if ref($arg) eq 'HASH' && !(defined($source) && length($source));
   $arg_expr = _lower_method_value_expr($source, $deps)
    unless defined($arg_expr) && length($arg_expr);
   $arg_expr = $source unless defined($arg_expr) && length($arg_expr);
   return undef unless defined($arg_expr) && length($arg_expr);
   $arg_expr = '+'.$arg_expr if $arg_expr =~ /^\s*\{/s;
   push @lowered_args, $arg_expr;
  }
  _trace_method_decision(
   phase => 'lower_ast_logical_call_node',
   label => 'logical',
   decision => 'typed_eager_logical',
   taken => 1,
   context => { helper => $helper, actual_arity => $argc },
  );
  return _runtime_logical_evaluate_expr($helper, \@lowered_args)
 };
 my $lower_user_function_node_source_expr = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH';
  my $source = _actionir_ast_value_source_expr($node);
  $source = $node->{source} if !(defined($source) && length($source)) && defined($node->{source});
  return $source
 };
 my $lower_user_function_body_value_expr = sub {
  my ($node, $body_deps) = @_;
  return undef unless ref($node) eq 'HASH';
  return undef if ($node->{kind} // '') eq 'raw_perl';
  if (($node->{kind} // '') eq 'variable' && _user_function_scalar_value_name($body_deps, $node->{name})) {
   my $scalar_read = _lower_source_slot_bare_scalar_read_expr($node->{name}, $body_deps);
   return $scalar_read if defined($scalar_read) && length($scalar_read);
  }
  my $source = $lower_user_function_node_source_expr->($node);
  return undef unless defined($source) && length($source);
  my $value_expr = _lower_method_value_expr($source, $body_deps, $node);
  $value_expr = $source unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);
  $value_expr = '+'.$value_expr if $value_expr =~ /^\s*\{/s;
  return $value_expr
 };
 my $lower_user_function_body_return_payload = sub {
  my ($stmt, $body_deps) = @_;
  return undef unless ref($stmt) eq 'HASH';
  my $expr_node = $stmt->{expr};
  return undef unless ref($expr_node) eq 'HASH'
              && ($expr_node->{kind} // '') eq 'call'
              && ($expr_node->{name} // '') eq 'return';
  my $args = $expr_node->{args} || [];
  return undef unless ref($args) eq 'ARRAY' && @$args == 1;
  return $lower_user_function_body_value_expr->($args->[0], $body_deps)
 };
 $lower_ast_user_function_call_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
  my $name = $node->{name};
  my $definition = _user_function_definition_for_name($deps, $name);
  return undef unless ref($definition) eq 'HASH';
  my $normalized = _normalize_contextual_codeblock_call_node($deps, 'helper', $node, $name);
  return _actionir_ast_unsupported_helper_expr($name) if defined($normalized->{error});
  $node = $normalized->{node};
  if (_user_function_call_stack_contains($deps, $name)) {
   my $rejections = $deps->{__user_function_lowering_rejections};
   push @$rejections, {
    code => 'user_function_recursion_unsupported', function_name => $name,
    cycle => [@{$deps->{__user_function_call_stack}}, $name],
   } if ref($rejections) eq 'ARRAY';
   return _actionir_ast_unsupported_helper_expr($name);
  }

  my $args = $node->{args} || [];
  my $signature = _user_function_call_signature($definition);
  my $params = ref($signature) eq 'HASH' ? $signature->{positional_params} : undef;
  my $rest_param = ref($signature) eq 'HASH' ? $signature->{rest_param} : undef;
  return _actionir_ast_unsupported_helper_expr($name)
   unless ref($args) eq 'ARRAY' && ref($params) eq 'ARRAY'
       && @$args >= $signature->{min_arity}
       && (!defined($signature->{max_arity}) || @$args <= $signature->{max_arity});

  my $runtime = $deps->{__user_function_runtime_arguments};
  my $runtime_arguments = ref($runtime) eq 'HASH' && ($runtime->{name} // '') eq $name
   ? $runtime->{expression} : undef;
  my @lowered_args;
  for (my $arg_idx = 0; $arg_idx < @$args; ++$arg_idx) {
   if (defined($runtime_arguments)) {
    push @lowered_args, $runtime_arguments.'->['.$arg_idx.']';
    next;
   }
   my $arg = $args->[$arg_idx];
   my $arg_source = $lower_user_function_node_source_expr->($arg);
   my $arg_expr;
   if (ref($arg) eq 'HASH' && ($arg->{kind} // '') eq 'codeblock_argument') {
    my $record = _contextual_codeblock_runtime_record($arg);
    $arg_expr = _actionir_codeblock_record_expr($record, $deps) if ref($record) eq 'HASH';
   } elsif (ref($arg) eq 'HASH'
    && ($arg->{kind} // '') eq 'variable'
    && _user_function_scalar_value_name($deps, $arg->{name})) {
    $arg_expr = _lower_source_slot_bare_scalar_read_expr($arg->{name}, $deps);
   }
   $arg_expr = _lower_method_value_expr($arg_source, $deps, $arg)
    unless defined($arg_expr) && length($arg_expr);
   $arg_expr = $arg_source unless defined($arg_expr) && length($arg_expr);
   return _actionir_ast_unsupported_helper_expr($name)
    unless defined($arg_expr) && length($arg_expr);
   $arg_expr = '+'.$arg_expr if $arg_expr =~ /^\s*\{/s;
   my $parameter_kinds = $definition->{parameter_kinds};
   if (ref($parameter_kinds) eq 'HASH'
    && $arg_idx == $#$args
    && ($parameter_kinds->{$params->[-1]} // '') eq 'codeblock') {
    $arg_expr = 'do { require LinkedSpec::CodeblockRuntime; '
     .'LinkedSpec::CodeblockRuntime::require_codeblock_value('.$arg_expr.') }';
   }
   push @lowered_args, $arg_expr;
  }

  $definition = _user_function_definition_for_lowering($deps, $definition);
  my $body_ast = $definition->{body_ast};
  my $statements = ref($body_ast) eq 'HASH' ? $body_ast->{statements} : undef;
  return _actionir_ast_unsupported_helper_expr($name)
   unless ref($statements) eq 'ARRAY';
  # Conditional value blocks own their returns. Direct statement controls use
  # the unsupported-call path before source fallback can emit a caller return.
  return _actionir_ast_unsupported_helper_expr($name)
   if grep { ref($_) eq 'HASH' && ref($_->{expr}) eq 'HASH'
       && ($_->{expr}{kind} // '') =~ /\Acontrol_/ } @$statements;

  my $body_deps = _user_function_deps_with_call($deps, $name);
  delete $body_deps->{__user_function_runtime_arguments};
  my $nested_write_targets = _user_function_presence_targets($definition);
  $body_deps->{nested_write_target} = sub {
   my ($target) = @_;
   return defined($target) && $nested_write_targets->{$target} ? 1 : 0;
  };
  $body_deps->{nested_write_target_names} = [sort keys %$nested_write_targets];
  my $receiver_mutation_targets = _user_function_receiver_mutation_targets($definition);
  $body_deps->{receiver_mutation_target} = sub {
   my ($target) = @_;
   return defined($target) && $receiver_mutation_targets->{$target} ? 1 : 0;
  };
  $body_deps->{receiver_mutation_target_names} = [sort keys %$receiver_mutation_targets];
  my $local_decl_statements = _user_function_local_decl_statements($definition);
  my %scalar_value_names = map { $_ => 1 } @$params;
  $scalar_value_names{$rest_param} = 1 if defined($rest_param);
  foreach my $decl (@$local_decl_statements) {
   $scalar_value_names{$1} = 1 if defined($decl) && $decl =~ /\Amy \$([A-Za-z_][A-Za-z0-9_]*);/o;
  }
  $body_deps->{__user_function_scalar_value_names} = \%scalar_value_names;
  $body_deps->{__user_function_parameter_kinds} = ref($definition->{parameter_kinds}) eq 'HASH'
   ? { %{$definition->{parameter_kinds}} } : {};
  # One map per function invocation keeps callback-created working slots live,
  # while known slots refer to the actual function locals and parameters.
  # Replace any enclosing function's frame before lowering this body.
  delete $body_deps->{__user_function_codeblock_binding_frame};
  my $frame_name = '__ls_user_fn_codeblock_bindings';
  $frame_name .= '_' while $scalar_value_names{$frame_name};
  my $frame_initializer = _codeblock_runtime_binding_expr($body_deps, undef);
  $body_deps->{__user_function_codeblock_binding_frame} = '$'.$frame_name;
  my @lowered = @$local_decl_statements;
  for (my $idx = 0; $idx < @lowered_args; ++$idx) {
   push @lowered, 'my $__ls_user_fn_arg_'.$idx.' = '.$lowered_args[$idx].';';
  }
  for (my $idx = 0; $idx < @$params; ++$idx) {
   push @lowered, 'my $'.$params->[$idx].' = $__ls_user_fn_arg_'.$idx.';';
  }
  if (defined($rest_param)) {
   my @rest_args = map { '$__ls_user_fn_arg_'.$_ } @$params .. $#lowered_args;
   my $rest = defined($runtime_arguments)
    ? '[@{'.$runtime_arguments.'}['.scalar(@$params).' .. $#{'.$runtime_arguments.'}]]'
    : '['.join(', ', @rest_args).']';
   push @lowered, 'my $'.$rest_param.' = '.$rest.';';
  }
  if (defined($deps->{__codeblock_runtime_invocation})) {
   my $context = $deps->{__codeblock_runtime_invocation};
   push @lowered, 'local '.$context.'->{active_functions} = '
    .'LinkedSpec::CodeblockRuntime::enter_function('.$context.', '
    ._actionir_ast_quote_string_source($name).');';
  }
  push @lowered, 'my $'.$frame_name.' = '.$frame_initializer.';';

  unless (@$statements) {
   push @lowered, 'undef';
   return 'do { '.join(' ', @lowered).' }'
  }

  my @return_payloads;
  my $has_nonfinal_return = 0;
  for (my $idx = 0; $idx < @$statements; ++$idx) {
   my $stmt = $statements->[$idx];
   my $expr_node = ref($stmt) eq 'HASH' ? $stmt->{expr} : undef;
   next unless ref($expr_node) eq 'HASH'
    && ($expr_node->{kind} // '') eq 'call'
    && ($expr_node->{name} // '') eq 'return';
   my $payload_expr = $lower_user_function_body_return_payload->($stmt, $body_deps);
   return _actionir_ast_unsupported_helper_expr($name)
    unless defined($payload_expr) && length($payload_expr);
   $return_payloads[$idx] = $payload_expr;
   $has_nonfinal_return = 1 if $idx < $#$statements;
  }

  if ($has_nonfinal_return) {
   push @lowered, (
    'my $__ls_user_fn_done = 0;',
    'my $__ls_user_fn_value;',
   );
   for (my $idx = 0; $idx < @$statements; ++$idx) {
    if (defined $return_payloads[$idx]) {
     push @lowered,
      'unless ($__ls_user_fn_done) { $__ls_user_fn_value = '.$return_payloads[$idx].'; $__ls_user_fn_done = 1; };';
     next;
    }
    my $stmt = $statements->[$idx];
    my $is_last = ($idx == $#$statements);
    if ($is_last) {
     my $value_expr = $lower_user_function_body_value_expr->($stmt->{expr}, $body_deps);
     return _actionir_ast_unsupported_helper_expr($name)
      unless defined($value_expr) && length($value_expr);
     push @lowered,
      'unless ($__ls_user_fn_done) { $__ls_user_fn_value = '.$value_expr.'; $__ls_user_fn_done = 1; };';
     next;
    }
    my $lowered_statement = _lower_ast_block_side_effect_statement($stmt, $body_deps);
    $lowered_statement = _lower_block_side_effect_statement($stmt->{source}, $body_deps)
     unless defined($lowered_statement) && length($lowered_statement);
    return _actionir_ast_unsupported_helper_expr($name)
     unless defined($lowered_statement) && length($lowered_statement);
    push @lowered, 'unless ($__ls_user_fn_done) { '.$lowered_statement.'; };';
   }
   push @lowered, '$__ls_user_fn_value';
   return 'do { '.join(' ', @lowered).' }'
  }

  for (my $idx = 0; $idx < @$statements; ++$idx) {
   my $stmt = $statements->[$idx];
   my $is_last = ($idx == $#$statements);
   if ($is_last) {
    if (defined $return_payloads[$idx]) {
     push @lowered, $return_payloads[$idx];
     next;
    }
    my $value_expr = $lower_user_function_body_value_expr->($stmt->{expr}, $body_deps);
    return _actionir_ast_unsupported_helper_expr($name)
     unless defined($value_expr) && length($value_expr);
    push @lowered, $value_expr;
    next;
   }

   my $lowered_statement = _lower_ast_block_side_effect_statement($stmt, $body_deps);
   $lowered_statement = _lower_block_side_effect_statement($stmt->{source}, $body_deps)
    unless defined($lowered_statement) && length($lowered_statement);
   return _actionir_ast_unsupported_helper_expr($name)
    unless defined($lowered_statement) && length($lowered_statement);
   push @lowered, $lowered_statement.';';
  }

  return 'do { '.join(' ', @lowered).' }'
 };
 $lower_ast_codeblock_variable_call_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
  my $name = $node->{name};
  # Invalid cat arities still name the governed helper, never a bound callable.
  return undef if defined($name) && $name eq 'cat';
  return undef unless _codeblock_variable_call_candidate($deps, $name);

  my $keyword_count = grep {
   ref($_) eq 'HASH'
    && ($_->{kind} // '') eq 'raw_perl'
    && defined($_->{source})
    && $_->{source} =~ /\A\s*[A-Za-z_][A-Za-z0-9_]*\s*:/s
  } @{$node->{args} || []};
  if ($keyword_count) {
   return 'do { require LinkedSpec::CodeblockRuntime; '
    .'LinkedSpec::CodeblockRuntime::reject_keyword_arguments('.$keyword_count.') }'
  }

  my @lowered_args;
  foreach my $arg (@{$node->{args} || []}) {
   my $arg_expr = $lower_ast_value_node->($arg, { bare_scalar_read => 1 })
    if ref($lower_ast_value_node) eq 'CODE';
   $arg_expr = $ast_expr_source_node->($arg)
    if !(defined($arg_expr) && length($arg_expr)) && ref($ast_expr_source_node) eq 'CODE';
   $arg_expr = $arg->{source}
    if ref($arg) eq 'HASH' && !(defined($arg_expr) && length($arg_expr));
   return _actionir_ast_unsupported_helper_expr($name)
    unless defined($arg_expr) && length($arg_expr);
   $arg_expr = '+'.$arg_expr if $arg_expr =~ /^\s*\{/s;
   push @lowered_args, _materialize_list_operand_expr($arg_expr);
  }

  my $bindings = _codeblock_runtime_binding_expr($deps, $name);
  return 'do { require LinkedSpec::CodeblockRuntime; '
   .'LinkedSpec::CodeblockRuntime::invoke($'.$name.', ['.join(', ', @lowered_args).'], '
   .$bindings.', '._actionir_ast_quote_string_source($name).', undef, '
   ._codeblock_runtime_invocation_expr($deps).', '._codeblock_runtime_presence_expr($deps).') }'
 };
 my $ast_string_source_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH';
  my $source = $node->{source};
  return $source if defined($source) && $source =~ /\A(['"])(?:\\.|(?!\1).)*\1\z/s;
  my $quote = $node->{quote};
  $quote = '"' unless defined($quote) && ($quote eq '"' || $quote eq "'");
  my $payload = defined($node->{value}) ? $node->{value} : '';
  $payload =~ s/\\/\\\\/g;
  $payload =~ s/\Q$quote\E/\\$quote/g;
  return $quote.$payload.$quote
 };
 my $ast_regex_source_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH';
  my $source = $node->{source};
  return $source if defined($source) && $source =~ m{\A/(?:\\.|[^/])*/[A-Za-z]*\z}s;
  my $pattern = defined($node->{pattern}) ? $node->{pattern} : '';
  my $flags = defined($node->{flags}) ? $node->{flags} : '';
  $pattern =~ s{/}{\\/}g;
  return '/'.$pattern.'/'.$flags
 };
 $ast_expr_source_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH';
  my $kind = $node->{kind} // '';

  if ($kind eq 'number') {
   my $source = $node->{source};
   return $source if defined($source) && $source =~ /\A-?\d+(?:\.\d+)?\z/o;
   return defined($node->{value}) ? (''.$node->{value}) : undef;
  }
  return $ast_string_source_node->($node) if $kind eq 'string';
  return $ast_regex_source_node->($node) if $kind eq 'regex';
  return 'undef' if $kind eq 'undef';
  return $node->{value} ? 'true' : 'false' if $kind eq 'boolean';
  if ($kind eq 'variable' && defined($node->{name}) && length($node->{name})) {
   my $scalar_read = _lower_source_slot_bare_scalar_read_expr($node->{name}, $deps)
    if _user_function_scalar_value_name($deps, $node->{name});
   return $scalar_read if defined($scalar_read) && length($scalar_read);
   return $node->{name}
  }
  return ':'.$node->{name}
   if $kind eq 'colon_scalar_slot_removed'
   && defined($node->{name})
   && $node->{name} =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  return _actionir_ast_retired_hash_literal_fat_arrow_expr()
   if $kind eq 'hash_literal_fat_arrow_removed';
  return $node->{source_text}
   if $kind eq 'codeblock_literal'
   && defined($node->{source_text})
   && length($node->{source_text});
  return _actionir_ast_unsupported_helper_expr($node->{code})
   if $kind eq 'codeblock_literal_error';
  if ($kind eq 'assign_scalar') {
   return undef unless defined($node->{name}) && $node->{name} =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
   my $value_expr = $ast_expr_source_node->($node->{value});
   return undef unless defined($value_expr) && length($value_expr);
   return $node->{name}.' = '.$value_expr;
  }
  if ($kind eq 'indexed_var') {
   return undef unless defined($node->{name}) && length($node->{name});
   my $index_expr = $ast_expr_source_node->($node->{index});
   return undef unless defined($index_expr) && length($index_expr);
   return $node->{name}.'['.$index_expr.']';
  }
  if ($kind eq 'nested_access' || $kind eq 'value_access') {
   my $expr = $kind eq 'value_access' ? $ast_expr_source_node->($node->{receiver}) : $node->{base};
   return undef unless defined($expr) && length($expr);
   foreach my $segment (@{$node->{segments} || []}) {
    my $segment_kind = $segment->{kind} // '';
    if ($segment_kind eq 'key') {
     my $segment_source = $segment->{source};
     if (defined($segment_source) && $segment_source =~ /\A\[(?:['"])(?:\\.|.)*(?:['"])\]\z/s) {
      $expr .= $segment_source;
      next;
     }
     my $key_node = {
      kind => 'string',
      value => $segment->{value},
      quote => '"',
      source => undef,
     };
     my $key_expr = $ast_string_source_node->($key_node);
     return undef unless defined($key_expr) && length($key_expr);
     $expr .= '['.$key_expr.']';
     next;
    }
    return undef unless $segment_kind eq 'index';
    my $index_expr = $ast_expr_source_node->($segment->{expr});
    return undef unless defined($index_expr) && length($index_expr);
    $expr .= '['.$index_expr.']';
   }
   return $expr
  }
  if ($kind eq 'array_literal') {
   my @items;
   foreach my $item (@{$node->{items} || []}) {
    my $item_expr = $ast_expr_source_node->($item);
    return undef unless defined($item_expr) && length($item_expr);
    push @items, $item_expr;
   }
   return '['.join(', ', @items).']';
  }
  if ($kind eq 'hash_literal') {
   my @pairs;
   foreach my $entry (@{$node->{entries} || []}) {
    my $key_expr = $ast_expr_source_node->($entry->{key});
    my $value_expr = $ast_expr_source_node->($entry->{value});
    return undef unless defined($key_expr) && length($key_expr);
    return undef unless defined($value_expr) && length($value_expr);
    push @pairs, $key_expr.' : '.$value_expr;
   }
   return '{'.join(', ', @pairs).'}';
  }
  if ($kind eq 'block_value') {
   my $source = $node->{source};
   return $source if defined($source) && length($source);
   return undef;
  }
  if ($kind eq 'call') {
   return $node->{source}
    if $node->{trailing_block_arg}
    && defined($node->{source})
    && length($node->{source});
   if (($node->{name} // '') eq '=') {
    my @args;
    foreach my $arg (@{$node->{args} || []}) {
     my $arg_expr = $ast_expr_source_node->($arg);
     $arg_expr = $arg->{source}
      if ref($arg) eq 'HASH' && !(defined($arg_expr) && length($arg_expr));
     return undef unless defined($arg_expr) && length($arg_expr);
     push @args, $arg_expr;
    }
    return '=('.join(', ', @args).')';
   }
   my $logical_call = $lower_ast_logical_call_node->($node);
   return $logical_call if defined($logical_call) && length($logical_call);
   my $user_function_call = $lower_ast_user_function_call_node->($node);
   return $user_function_call if defined($user_function_call) && length($user_function_call);
   my $call_expr = $lower_ast_supported_call_source_node->($node);
   return $call_expr if defined($call_expr) && length($call_expr);
   my $codeblock_call = $lower_ast_codeblock_variable_call_node->($node);
   return $codeblock_call if defined($codeblock_call) && length($codeblock_call);
   my $unsupported_call = $unsupported_ast_helper_expr->($node->{name});
   return $unsupported_call if defined($unsupported_call) && length($unsupported_call);
   my $legacy_call = $legacy_method_value_expr->($node->{source});
   return $legacy_call
    if defined($legacy_call) && length($legacy_call) && $legacy_call ne ($node->{source} // '');
   unless (defined(_actionir_ast_known_value_call_method($node->{name}))) {
    my $unknown_call = _actionir_ast_unsupported_helper_expr($node->{name});
    return $unknown_call if defined($unknown_call) && length($unknown_call);
   }
   my $source = $node->{source};
   return $source if defined($source) && length($source);
  }
  if ($kind eq 'fluent_chain') {
   my $chain_expr = ref($lower_ast_fluent_chain_node) eq 'CODE'
    ? $lower_ast_fluent_chain_node->($node)
    : undef;
   return $chain_expr if defined($chain_expr) && length($chain_expr);
   my $unknown = _actionir_ast_first_unknown_value_call_name($node, $deps);
   my $unknown_expr = _actionir_ast_unsupported_helper_expr($unknown);
   return $unknown_expr if defined($unknown_expr) && length($unknown_expr);
   my $legacy_chain = $legacy_method_value_expr->($node->{source});
   return $legacy_chain
    if defined($legacy_chain) && length($legacy_chain) && $legacy_chain ne ($node->{source} // '');
   my $source = $node->{source};
   return $source if defined($source) && length($source);
  }
  return undef
 };
 $lower_ast_scalar_assignment_value_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH';

  my ($target_name, $target_sigil, $value_node);
  my $kind = $node->{kind} // '';
  my $guarded = sub {
   my ($target, $attempt, $inner_expr, $whole_call) = @_;
   return undef unless defined($inner_expr) && length($inner_expr);
   return $inner_expr unless _receiver_mutation_target_is_tracked($target, $deps);
   my $span = $node->{source_span};
   return undef unless ref($span) eq 'HASH';
   $span = {
    start => $span->{start},
    end => $span->{start} + length($target),
   } unless $whole_call;
   return _receiver_write_guarded_expr($target, $attempt, $span, $deps, $inner_expr)
  };
  if ($kind eq 'assign_array_append') {
   my $target = $node->{name};
   return undef unless defined($target) && $target =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
   my $value_source = $ast_expr_source_node->($node->{value});
   $value_source = $node->{value}{source}
    if ref($node->{value}) eq 'HASH' && !(defined($value_source) && length($value_source));
   return undef unless defined($value_source) && length($value_source);
   my $lowered_value = _lower_mutation_slot_value_expr($value_source, $deps);
   return undef unless defined($lowered_value) && length($lowered_value);
   my $inner = _uniform_binding_array_push_expr($target, $lowered_value);
   return $guarded->($target, 'append', $inner, 0)
  }

  if ($kind eq 'assign_hash_index') {
   my $target = $node->{name};
   return undef unless defined($target) && $target =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
   my $scalar_held = _lower_ast_scalar_held_hash_index_assignment_value_node($node, $deps);
   return $guarded->($target, 'nested_write', $scalar_held, 0)
    if defined($scalar_held) && length($scalar_held);
   my $key_source = $ast_expr_source_node->($node->{key});
   $key_source = $node->{key}{source}
    if ref($node->{key}) eq 'HASH' && !(defined($key_source) && length($key_source));
   my $value_source = $ast_expr_source_node->($node->{value});
   $value_source = $node->{value}{source}
    if ref($node->{value}) eq 'HASH' && !(defined($value_source) && length($value_source));
   return undef unless defined($key_source) && length($key_source);
   return undef unless defined($value_source) && length($value_source);
   my $lower_scalar_access_key_expr = $require_dep->('lower_scalar_access_key_expr');
   my $key_lowered = $lower_scalar_access_key_expr->($key_source);
   return undef unless defined($key_lowered) && length($key_lowered);
   my $value_lowered = _lower_mutation_slot_value_expr($value_source, $deps);
   return undef unless defined($value_lowered) && length($value_lowered);
   my $inner = 'do { $'.$target.'{'.$key_lowered.'} = '.$value_lowered.'; +{%'.$target.'} }';
   return $guarded->($target, 'nested_write', $inner, 0)
  }

  if ($kind eq 'assign_nested_access') {
   return _lower_ast_nested_access_assignment_value_node($node, $deps)
  }

  if ($kind eq 'assign_scalar') {
   my $recognition = _lower_recognition_intrinsic_ast($node, $deps, 0);
   return $recognition if defined($recognition);
   $target_name = $node->{name};
   $target_sigil = '$';
   $value_node = $node->{value};
  } elsif ($kind eq 'call') {
   my $method = $node->{name} // '';
   return undef unless $method eq '=' || $method eq 'set';
   my $args = $node->{args} || [];
   return undef unless ref($args) eq 'ARRAY' && @$args == 2;
   my $target_node = $args->[0];
   $value_node = $args->[1];

   if (ref($target_node) eq 'HASH' && ($target_node->{kind} // '') eq 'variable') {
    $target_name = $target_node->{name};
    $target_sigil = '$';
   } elsif (ref($target_node) eq 'HASH'
       && ($target_node->{kind} // '') eq 'colon_scalar_slot_removed') {
    return _actionir_ast_retired_colon_scalar_slot_expr($target_node->{name});
   } elsif (ref($target_node) eq 'HASH'
       && ($target_node->{kind} // '') eq 'call'
       && (($target_node->{name} // '') eq 'array' || ($target_node->{name} // '') eq 'hash')) {
    my $target_args = $target_node->{args} || [];
    if (ref($target_args) eq 'ARRAY'
     && @$target_args == 1
     && ref($target_args->[0]) eq 'HASH'
     && ($target_args->[0]{kind} // '') eq 'variable') {
     $target_name = $target_args->[0]{name};
     $target_sigil = ($target_node->{name} // '') eq 'array' ? '@' : '%';
     my $bare_symbol_kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
      ? $deps->{bare_symbol_kind}
      : sub { return undef };
     $target_sigil = '$' if ((_bind_emission_dependency(ref($bare_symbol_kind) eq 'CODE' ? $bare_symbol_kind : sub { return $bare_symbol_kind->(@_) })->($target_name) // '') eq 'scalar');
    }
   }

   unless (defined($target_name) && length($target_name)) {
    my $target_source = $ast_expr_source_node->($target_node);
    $target_source = $target_node->{source}
     if ref($target_node) eq 'HASH' && !(defined($target_source) && length($target_source));
    $target_name = $extract_scalar_symbol_name->($target_source)
     if defined($target_source) && length($target_source);
    $target_sigil = '$' if defined($target_name) && length($target_name);
   }
  } else {
   return undef;
  }

  return undef unless defined($target_name) && $target_name =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
  return undef unless ref($value_node) eq 'HASH';
  $target_sigil = '$' unless defined($target_sigil) && $target_sigil =~ /^[\$\@\%]$/o;

  my $value_kind = $value_node->{kind} // '';
  my $direct_shape_sigil = $value_kind eq 'array_literal' ? '@'
                         : $value_kind eq 'hash_literal'  ? '%'
                         : undef;
  if (defined($direct_shape_sigil)) {
   return undef if $target_sigil eq '@' && $direct_shape_sigil ne '@';
   return undef if $target_sigil eq '%' && $direct_shape_sigil ne '%';

   my $source_expr = $ast_expr_source_node->($value_node);
   $source_expr = $value_node->{source}
    unless defined($source_expr) && length($source_expr);
   return undef unless defined($source_expr) && length($source_expr);

   if ($target_sigil eq '$') {
    my $value_expr = $lower_ast_value_node->($value_node, { bare_scalar_read => 1 });
    $value_expr = $legacy_method_value_expr->($value_node->{source})
     unless defined($value_expr) && length($value_expr);
    $value_expr = $source_expr unless defined($value_expr) && length($value_expr);
    return undef unless defined($value_expr) && length($value_expr);
    my $inner = _tracked_scalar_assignment_expr($target_name, $value_expr, $deps, 1);
    my $attempt = $kind eq 'call' && ($node->{name} // '') eq 'set' ? 'helper:set' : 'assign';
    return $guarded->($target_name, $attempt, $inner, $kind eq 'call')
   }

   my $lower_declare_initializer_expr = $require_dep->('lower_declare_initializer_expr');
   if ($target_sigil eq '@') {
    my $initializer = $lower_declare_initializer_expr->('array', $source_expr);
    return undef unless defined($initializer) && length($initializer);
   return 'do { @'.$target_name.' = '.$initializer.'; [@'.$target_name.'] }'
   }
   if ($target_sigil eq '%') {
    my $initializer = $lower_declare_initializer_expr->('hash', $source_expr);
    return undef unless defined($initializer) && length($initializer);
    return 'do { %'.$target_name.' = '.$initializer.'; +{%'.$target_name.'} }'
   }
  }

  return undef unless $target_sigil eq '$';
  my $value_expr = $lower_ast_value_node->($value_node, { bare_scalar_read => 1 });
  $value_expr = $legacy_method_value_expr->($value_node->{source})
   unless defined($value_expr) && length($value_expr);
  $value_expr = $value_node->{source}
   if !(defined($value_expr) && length($value_expr)) && defined($value_node->{source});
  return undef unless defined($value_expr) && length($value_expr);

  my $inner = _tracked_scalar_assignment_expr($target_name, $value_expr, $deps, 1);
  my $attempt = $kind eq 'call' && ($node->{name} // '') eq 'set' ? 'helper:set' : 'assign';
  return $guarded->($target_name, $attempt, $inner, $kind eq 'call')
 };
	$lower_ast_supported_call_source_node = sub {
	 my ($node) = @_;
	 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
	 my $args = $node->{args} || [];
  return undef unless ref($args) eq 'ARRAY';
  my $method = $ast_value_only_call_method->($node->{name}, scalar(@$args));
  $method = $ast_aggregate_call_method->($node->{name}, scalar(@$args))
   unless defined($method) && length($method);
  return undef unless defined($method) && length($method);

  my @arg_exprs;
  foreach my $arg (@$args) {
   my $arg_expr = $ast_expr_source_node->($arg);
   return undef unless defined($arg_expr) && length($arg_expr);
   push @arg_exprs, $arg_expr;
  }
	 return $method.'('.join(', ', @arg_exprs).')'
 };
 my $lower_ast_direct_access_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH';
  my $kind = $node->{kind} // '';
  my $base = $kind eq 'indexed_var' ? $node->{name} : $node->{base};
  return undef if _is_reserved_actionir_value_symbol($base);
  return undef unless defined($base) && $base =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;

  my @segments;
  if ($kind eq 'indexed_var') {
   push @segments, { kind => 'index', expr => $node->{index} };
  } elsif ($kind eq 'nested_access') {
   @segments = @{$node->{segments} || []};
  } else {
   return undef;
  }
  return undef unless @segments;

  my @read_segments;
  foreach my $segment (@segments) {
   my $segment_kind = $segment->{kind} // '';
   if ($segment_kind eq 'key') {
    my $segment_source = $segment->{source};
    return undef unless defined($segment_source) && length($segment_source) >= 2;
    my $key_source = substr($segment_source, 1, length($segment_source) - 2);
    return undef unless defined($key_source) && length($key_source);
    push @read_segments, { kind => 'HASH', expr => $key_source };
    next;
   }
   return undef unless $segment_kind eq 'index';
   my $index_node = $segment->{expr};
   if (ref($index_node) eq 'HASH') {
    my $index_kind = $index_node->{kind} // '';
    return undef if $index_kind eq 'undef' || $index_kind eq 'boolean';
    return undef if $index_kind eq 'variable' && _is_reserved_actionir_value_symbol($index_node->{name});
   }
   my $index_expr = $lower_ast_value_node->($segment->{expr}, { bare_scalar_read => 1 });
   $index_expr = $legacy_method_value_expr->($segment->{expr}{source})
    unless defined($index_expr) && length($index_expr);
   return undef unless defined($index_expr) && length($index_expr);
   push @read_segments, { kind => 'ARRAY', expr => $index_expr };
  }
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::ValueExpr', '_emit_guarded_direct_read_expr',
   $base, \@read_segments,
  )
 };
 my $lower_ast_block_value_node;
 $lower_ast_block_value_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'block_value';
  my $statements = $node->{block}{statements};
  return undef unless ref($statements) eq 'ARRAY' && @$statements;
  my $lower_final_substitution = sub {
   my ($statement) = @_;
   return undef unless $node->{map_leaves_callback};
   my $lowered = _lower_ast_regex_subst_statement($statement->{expr}, $deps);
   return defined($lowered) ? 'do { '.$lowered.'; undef }' : undef
  };

  if (grep { ref($_->{expr}) eq 'HASH'
      && (($_->{expr}{kind} // '') =~ /\Acontrol_/
       || (($_->{expr}{kind} // '') eq 'call' && ($_->{expr}{name} // '') eq 'return_undef'))
     } @$statements) {
   my $lower_value = sub {
    my ($expr) = @_;
    my $value = $lower_ast_value_node->($expr, { bare_scalar_read => 1 });
    $value = $legacy_method_value_expr->($expr->{source})
     unless defined($value) && length($value);
    return $value;
   };
   my $lower_statement = sub {
    my ($statement) = @_;
    my $lowered = _lower_ast_block_side_effect_statement($statement, $deps);
    $lowered = _lower_block_side_effect_statement($statement->{source}, $deps)
     unless defined($lowered) && length($lowered);
    return $lowered;
   };
   my $lower_case = sub {
    my ($match) = @_;
    return undef unless ref($match) eq 'HASH';
    my $kind = $match->{kind} // '';
    if ($kind eq 'regex') {
     return undef unless defined($match->{pattern}) && defined($match->{flags});
     return {mode=>'regex', expr=>'/'.$match->{pattern}.'/'.$match->{flags}};
    }
    my $value = $kind eq 'variable' || $kind eq 'undef'
     ? _normalize_method_tag_expr($kind eq 'undef' ? 'undef' : $match->{name}, $deps)
     : $lower_value->($match);
    return defined($value) && length($value) ? {mode=>'eq', expr=>$value} : undef;
   };
   my $normalize_return = sub {
    my ($return) = @_;
    my $args = $return->{args};
    return undef unless ref($args) eq 'ARRAY';
    # Only typed bare tokens may act as the optional leading scope. Payloads
    # remain their original AST nodes; poisoned source text is never reparsed.
    my @tokens = map {
     my $kind = ref($_) eq 'HASH' ? ($_->{kind} // '') : '';
     $kind eq 'variable' ? (($_->{sigil} // '').($_->{name} // ''))
      : $kind eq 'boolean' ? ($_->{value} ? 'true' : 'false')
      : $kind eq 'undef' ? 'undef' : '()';
    } @$args;
    my $effective = $normalize_method_args_with_optional_scope->(
     \@tokens, 0, $return->{name} eq 'return_undef' ? 0 : 1, 1,
    );
    return undef unless $effective;
    my @nodes = @$args;
    splice(@nodes, 0, @$args - @$effective);
    return \@nodes;
   };
   return _lower_ast_control_block_value(
    $node, $lower_value, $lower_statement, $lower_case, $normalize_return, $lower_final_substitution);
  }

  my @return_payloads;
  my $has_nonfinal_return = 0;
  for (my $idx = 0; $idx < @$statements; ++$idx) {
   my $stmt = $statements->[$idx];
   my $expr_node = ref($stmt) eq 'HASH' ? $stmt->{expr} : undef;
   next unless ref($expr_node) eq 'HASH'
    && ($expr_node->{kind} // '') eq 'call'
    && ($expr_node->{name} // '') eq 'return';
   my $args = $expr_node->{args} || [];
   my $payload_expr;
   if (ref($args) eq 'ARRAY' && @$args == 1) {
    $payload_expr = $lower_ast_value_node->($args->[0], { bare_scalar_read => 1 });
    $payload_expr = $legacy_method_value_expr->($args->[0]{source})
     unless defined($payload_expr) && length($payload_expr);
   } else {
    $payload_expr = _lower_block_local_return_payload_expr($stmt->{source}, $deps);
   }
   return undef unless defined($payload_expr) && length($payload_expr);
   $payload_expr = '+'.$payload_expr if $payload_expr =~ /^\s*\{/s;
   $return_payloads[$idx] = $payload_expr;
   $has_nonfinal_return = 1 if $idx < $#$statements;
  }

  if ($has_nonfinal_return) {
   my @lowered = (
    'my $__ls_block_done = 0;',
    'my $__ls_block_value;',
   );
   for (my $idx = 0; $idx < @$statements; ++$idx) {
    if (defined $return_payloads[$idx]) {
     push @lowered,
      'unless ($__ls_block_done) { $__ls_block_value = '.$return_payloads[$idx].'; $__ls_block_done = 1; };';
     next;
    }

    my $stmt = $statements->[$idx];
    my $is_last = ($idx == $#$statements);
    if ($is_last) {
     my $value_expr = $lower_final_substitution->($stmt)
      // $lower_ast_value_node->($stmt->{expr}, { bare_scalar_read => 1 });
     $value_expr = $legacy_method_value_expr->($stmt->{expr}{source})
      unless defined($value_expr) && length($value_expr);
     return undef unless defined($value_expr) && length($value_expr);
     $value_expr = '+'.$value_expr if $value_expr =~ /^\s*\{/s;
     push @lowered,
      'unless ($__ls_block_done) { $__ls_block_value = '.$value_expr.'; $__ls_block_done = 1; };';
     next;
    }

    my $lowered_statement = _lower_ast_block_side_effect_statement($stmt, $deps);
    $lowered_statement = _lower_block_side_effect_statement($stmt->{source}, $deps)
     unless defined($lowered_statement) && length($lowered_statement);
    return undef unless defined($lowered_statement) && length($lowered_statement);
    push @lowered, 'unless ($__ls_block_done) { '.$lowered_statement.'; };';
   }
   return 'do { '.join(' ', @lowered).' $__ls_block_value }'
  }

  my @lowered;
  for (my $idx = 0; $idx < @$statements; ++$idx) {
   my $stmt = $statements->[$idx];
   my $is_last = ($idx == $#$statements);

   if ($is_last) {
    if (defined $return_payloads[$idx]) {
     push @lowered, $return_payloads[$idx];
     next;
    }
    my $value_expr = $lower_final_substitution->($stmt)
     // $lower_ast_value_node->($stmt->{expr}, { bare_scalar_read => 1 });
    $value_expr = $legacy_method_value_expr->($stmt->{expr}{source})
     unless defined($value_expr) && length($value_expr);
    return undef unless defined($value_expr) && length($value_expr);
    $value_expr = '+'.$value_expr if $value_expr =~ /^\s*\{/s;
    push @lowered, $value_expr;
    next;
   }

   my $lowered_statement = _lower_ast_block_side_effect_statement($stmt, $deps);
   $lowered_statement = _lower_block_side_effect_statement($stmt->{source}, $deps)
    unless defined($lowered_statement) && length($lowered_statement);
   return undef unless defined($lowered_statement) && length($lowered_statement);
   push @lowered, $lowered_statement.';';
  }
  return undef unless @lowered;
  return 'do { '.join(' ', @lowered).' }'
 };
 $lower_ast_with_trailing_block_call_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
  my $name = $node->{name} // '';
  return undef unless $name eq 'with';

  my $normalized = _normalize_contextual_codeblock_call_node($deps, 'helper', $node, $name);
  return _actionir_ast_unsupported_helper_expr($name) if defined($normalized->{error});
  $node = $normalized->{node};

  my $args = $node->{args} || [];
  return _actionir_ast_unsupported_helper_expr('with')
   unless ref($args) eq 'ARRAY' && (@$args == 1 || @$args == 2);

  my $block_node = $args->[-1];
  return _actionir_ast_unsupported_helper_expr('with') unless ref($block_node) eq 'HASH';

  my $value_expr = 'undef';
  if (@$args == 2) {
   $value_expr = $lower_ast_value_node->($args->[0], { bare_scalar_read => 1 });
   $value_expr = $legacy_method_value_expr->($args->[0]{source})
    unless defined($value_expr) && length($value_expr);
   $value_expr = $args->[0]{source}
    if !(defined($value_expr) && length($value_expr)) && defined($args->[0]{source});
   return _actionir_ast_unsupported_helper_expr('with')
    unless defined($value_expr) && length($value_expr);
   $value_expr = '+'.$value_expr if $value_expr =~ /^\s*\{/s;
  }

  my $block_kind = $block_node->{kind} // '';
  my $bindings = _codeblock_runtime_binding_expr($deps, 'value');
  my $shadow_value = ref($deps) eq 'HASH' && defined($deps->{__user_function_codeblock_binding_frame})
   ? 'local '.$bindings.'->{"value"} = \\$value; ' : '';
  if ($block_kind eq 'codeblock_argument') {
   my $block_value = {
    kind => 'block_value',
    block => $block_node->{body_ast},
    source => $block_node->{source_text},
    source_span => $block_node->{source_span},
   };
   # Lower the same typed body with its local vocabulary, retaining authored spans.
   my $block_expr = _lower_method_value_expr(
    $block_value->{source}, _with_value_body_deps($deps), $block_value,
   );
   return _actionir_ast_unsupported_helper_expr('with')
    unless defined($block_expr) && length($block_expr);
   return 'do { my $__ls_with_value = '.$value_expr.'; my $value = $__ls_with_value; '
    .$shadow_value.$block_expr.' }'
  }

  my $record_expr;
  if ($block_kind eq 'codeblock_literal') {
   my $record = $block_node;
   return _actionir_ast_unsupported_helper_expr('with') unless ref($record) eq 'HASH';
   $record_expr = _actionir_codeblock_record_expr($record, $deps);
  } else {
   my $candidate_expr = $lower_ast_value_node->($block_node, { bare_scalar_read => 1 });
   $candidate_expr = $ast_expr_source_node->($block_node)
    unless defined($candidate_expr) && length($candidate_expr);
   return _actionir_ast_unsupported_helper_expr('with')
    unless defined($candidate_expr) && length($candidate_expr);
   $candidate_expr = '+'.$candidate_expr if $candidate_expr =~ /^\s*\{/s;
   $record_expr = 'LinkedSpec::CodeblockRuntime::require_codeblock_value('.$candidate_expr.')';
  }
  my $invoke_args = $block_kind ne 'codeblock_argument' && @$args == 2
   ? '[$__ls_with_value]' : '[]';
  return 'do { my $__ls_with_value = '.$value_expr.'; '
   .'require LinkedSpec::CodeblockRuntime; my $__ls_with_callback = '.$record_expr.'; '
   .'my $value = $__ls_with_value; '
   .$shadow_value
   .'LinkedSpec::CodeblockRuntime::invoke('
   .'$__ls_with_callback, '.$invoke_args.', '.$bindings.', "with", undef, '
   ._codeblock_runtime_invocation_expr($deps).', '._codeblock_runtime_presence_expr(_with_value_body_deps($deps)).') }'
 };
 $lower_ast_value_node = sub {
  my ($node, $opts) = @_;
  $opts = {} unless ref($opts) eq 'HASH';
  return undef unless ref($node) eq 'HASH';
  my $kind = $node->{kind} // '';

  if ($kind eq 'number') {
   my $source = $node->{source};
   if (defined($source) && $source =~ /\A-?\d+(?:\.\d+)?\z/o) {
    # DSL numerals are decimal even when Perl would read an octal integer.
    $source =~ s/\A(-?)0+(?=[0-9])/$1/;
    return LinkedSpec::ActionIR::ValueExpr::emit_decimal_literal($source);
   }
   return defined($node->{value}) ? (''.$node->{value}) : undef;
  }
  return $ast_string_source_node->($node) if $kind eq 'string';
  return $ast_regex_source_node->($node) if $kind eq 'regex';
  return 'undef' if $kind eq 'undef';
  return $node->{value} ? 'do { require JSON::PP; JSON::PP::true }' : 'do { require JSON::PP; JSON::PP::false }'
   if $kind eq 'boolean';
  if ($kind eq 'raw_perl') {
   my $grouped_value = _ordinary_grouped_value_node($node, $deps);
   return $lower_ast_value_node->($grouped_value, $opts) if $grouped_value;
   my $grouped_access_error = _ordinary_grouped_binding_access_error_expr($node);
   return $grouped_access_error if defined $grouped_access_error;
   my $source = $node->{source};
   if (defined($source) && $source =~ /^\((.*)\)$/s) {
    my $inner = $trim_action_ir_value->($1);
    if (defined($inner) && length($inner) && $inner ne $source) {
     my $inner_node = _parse_method_value_ast_expr($inner, $deps);
     my $inner_expr = $lower_ast_value_node->($inner_node, $opts)
      if ref($inner_node) eq 'HASH';
     return $inner_expr if defined($inner_expr) && length($inner_expr);
    }
   }
   my $bare_scalar_read = _lower_source_slot_bare_scalar_read_expr($node->{source}, $deps);
   return $bare_scalar_read if defined($bare_scalar_read) && length($bare_scalar_read);
   return undef;
  }
  return $node->{source}
   if $kind eq 'variable' && $opts->{variable_source};
  return $opts->{bare_scalar_read} ? _lower_source_slot_bare_scalar_read_expr($node->{name}, $deps) : undef
   if $kind eq 'variable';
	  return _actionir_ast_retired_colon_scalar_slot_expr($node->{name})
	   if $kind eq 'colon_scalar_slot_removed'
	   && defined($node->{name}) && length($node->{name});
  return _actionir_ast_retired_hash_literal_fat_arrow_expr()
   if $kind eq 'hash_literal_fat_arrow_removed';
  return _actionir_codeblock_record_expr($node, $deps)
   if $kind eq 'codeblock_literal';
  return _actionir_ast_unsupported_helper_expr($node->{code})
   if $kind eq 'codeblock_literal_error';
  return $lower_ast_scalar_assignment_value_node->($node)
   if $kind eq 'assign_scalar' || $kind eq 'assign_array_append' || $kind eq 'assign_hash_index' || $kind eq 'assign_nested_access';
  return $lower_ast_direct_access_node->($node)
   if $kind eq 'indexed_var' || $kind eq 'nested_access';
  if ($kind eq 'value_access') {
   my $receiver = _ordinary_explicit_push_result_source($node->{receiver})
    ? _lower_push_statement($node->{receiver}{source}, $deps)
    : $lower_ast_value_node->($node->{receiver}, { bare_scalar_read => 1 });
   return undef unless defined($receiver) && length($receiver);
   my @segments;
   foreach my $segment (@{$node->{segments} || []}) {
    my $segment_kind = $segment->{kind} // '';
    my $expression;
    if ($segment_kind eq 'key') {
     $expression = _actionir_ast_quote_string_source($segment->{value}, '"');
    } elsif ($segment_kind eq 'index') {
     $expression = $lower_ast_value_node->($segment->{expr}, { bare_scalar_read => 1 });
    } else {
     return undef;
    }
    return undef unless defined($expression) && length($expression);
    push @segments, { kind => $segment_kind eq 'key' ? 'HASH' : 'ARRAY', expr => $expression };
   }
   return LinkedSpec::OwnerDispatch::dispatch_owner_call(
    __PACKAGE__, 'LinkedSpec::ActionIR::ValueExpr', '_emit_guarded_value_read_expr',
    $receiver, \@segments,
   );
  }
  if ($kind eq 'array_literal') {
   my @lowered_items;
   foreach my $item (@{$node->{items} || []}) {
    my $lowered_item = $lower_ast_value_node->($item, { bare_scalar_read => 1 });
    $lowered_item = $legacy_method_value_expr->($item->{source})
     unless defined($lowered_item) && length($lowered_item);
    return undef unless defined($lowered_item) && length($lowered_item);
    push @lowered_items, _materialize_list_operand_expr($lowered_item);
   }
   return '['.join(', ', @lowered_items).']';
  }
  if ($kind eq 'hash_literal') {
   my @lowered_pairs;
   foreach my $entry (@{$node->{entries} || []}) {
    my $key_expr = $lower_ast_value_node->($entry->{key}, { bare_scalar_read => 1 });
    $key_expr = $legacy_method_value_expr->($entry->{key}{source})
     unless defined($key_expr) && length($key_expr);
    my $value_expr = $lower_ast_value_node->($entry->{value}, { bare_scalar_read => 1 });
    $value_expr = $legacy_method_value_expr->($entry->{value}{source})
     unless defined($value_expr) && length($value_expr);
    return undef unless defined($key_expr) && length($key_expr);
    return undef unless defined($value_expr) && length($value_expr);
    push @lowered_pairs, _materialize_list_operand_expr($key_expr).' => '._materialize_list_operand_expr($value_expr);
   }
   return '{'.join(', ', @lowered_pairs).'}';
  }
  return $lower_ast_block_value_node->($node)
   if $kind eq 'block_value';
  return $lower_ast_fluent_chain_node->($node)
   if $kind eq 'fluent_chain';
  return $lower_ast_receiver_mutation_chain_node->($node)
   if $kind eq 'receiver_mutation_chain';
  if ($kind eq 'call') {
   my $recognition = _lower_recognition_intrinsic_ast($node, $deps, 0);
   return $recognition if defined($recognition);
   my $output = _lower_ast_diagnostic_output_call($node, $deps);
   return $output if defined($output);
   my $push_value = _lower_aggregate_push_value_call($node, $deps);
   return $push_value if defined($push_value) && length($push_value);
   # Typed prefixes also feed the existing logical/copy folding paths.
   $push_value = _lower_push_statement($node->{source}, $deps)
    if _ordinary_explicit_push_result_source($node);
   return $push_value if defined($push_value) && length($push_value);
   my $logical_call = $lower_ast_logical_call_node->($node);
   return $logical_call if defined($logical_call) && length($logical_call);
   my $normalized = _normalize_contextual_codeblock_call_node($deps, 'helper', $node, $node->{name});
   return _actionir_ast_unsupported_helper_expr($node->{name}) if defined($normalized->{error});
   $node = $normalized->{node};
   my $with_call = $lower_ast_with_trailing_block_call_node->($node);
   return $with_call if defined($with_call) && length($with_call);
   my $scalar_assignment = $lower_ast_scalar_assignment_value_node->($node);
   return $scalar_assignment if defined($scalar_assignment) && length($scalar_assignment);
   my $user_function_call = $lower_ast_user_function_call_node->($node);
   return $user_function_call if defined($user_function_call) && length($user_function_call);
   my $lowered_call = $lower_ast_value_only_call_node->($node, $opts);
   return $lowered_call if defined($lowered_call) && length($lowered_call);
   $lowered_call = $lower_ast_aggregate_call_node->($node);
   return $lowered_call if defined($lowered_call) && length($lowered_call);
   my $codeblock_call = $lower_ast_codeblock_variable_call_node->($node);
   return $codeblock_call if defined($codeblock_call) && length($codeblock_call);
   my $unsupported_call = $unsupported_ast_helper_expr->($node->{name});
   return $unsupported_call if defined($unsupported_call) && length($unsupported_call);
   my $legacy_call = $legacy_method_value_expr->($node->{source});
   return $legacy_call
    if defined($legacy_call) && length($legacy_call) && $legacy_call ne ($node->{source} // '');
	  return _actionir_ast_unsupported_helper_expr($node->{name})
	   unless defined(_actionir_ast_known_value_call_method($node->{name}));
   return undef;
  }
  return undef
 };
	$lower_ast_value_only_call_node = sub {
	 my ($node, $opts) = @_;
	 $opts = {} unless ref($opts) eq 'HASH';
	 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
	 return _actionir_ast_unsupported_helper_expr($node->{name})
	  if _parser_state_helper_is_forbidden_in_function($node->{name}, $deps);
	 my $named_capture = _lower_static_named_capture_call_expr($node, $deps);
	 return $named_capture if defined($named_capture) && length($named_capture);
	 my $args = $node->{args} || [];
  return undef unless ref($args) eq 'ARRAY';
  if (($node->{name} // '') eq 'input_slice') {
   my $arity_error = _input_slice_arity_error_expr($args, $deps);
   return $arity_error if defined $arity_error;
  }
  my $method = $ast_value_only_call_method->($node->{name}, scalar(@$args));
  return undef unless defined($method) && length($method);

  if ($method eq 'is_defined' || $method eq 'is_undefined') {
   my $value = $lower_ast_value_node->($args->[0], { bare_scalar_read => 1 });
   $value = $legacy_method_value_expr->($args->[0]{source})
    unless defined($value) && length($value);
   return undef unless defined($value) && length($value);
   return $method eq 'is_defined' ? 'defined('.$value.')' : '(!defined('.$value.'))';
  }

  if ($method eq 'is_empty' || $method eq 'is_nonempty') {
   my $value = $lower_ast_value_node->($args->[0], { bare_scalar_read => 1 });
   $value = $legacy_method_value_expr->($args->[0]{source})
    unless defined($value) && length($value);
   return _lower_emptiness_value_test($method, $value);
  }

  if ($method eq 'coalesce' || $method eq 'coalesce_nonempty') {
   my @values;
   foreach my $arg (@$args) {
    my $value = $lower_ast_value_node->($arg, { bare_scalar_read => 1 });
    $value = $legacy_method_value_expr->($arg->{source})
     if !(defined($value) && length($value)) && defined($arg->{source});
    return undef unless defined($value) && length($value);
    push @values, $value;
   }
   return _lower_lazy_default_value_args($method, \@values);
  }

  my @lowered_args;
  foreach my $arg (@$args) {
   my $lowered_arg;
   if (ref($arg) eq 'HASH' && ($arg->{kind} // '') eq 'call') {
    $lowered_arg = $lower_ast_scalar_assignment_value_node->($arg);
    $lowered_arg = $lower_ast_value_node->($arg, { bare_scalar_read => 1 })
     if !(defined($lowered_arg) && length($lowered_arg)) && $arg->{trailing_block_arg};
    $lowered_arg = $lower_ast_value_only_call_node->($arg, $opts)
     unless defined($lowered_arg) && length($lowered_arg);
    $lowered_arg = $lower_ast_aggregate_call_node->($arg)
     if !(defined($lowered_arg) && length($lowered_arg)) && ($arg->{name} // '') eq 'has_key';
    $lowered_arg = $ast_expr_source_node->($arg)
     unless defined($lowered_arg) && length($lowered_arg);
    $lowered_arg = $arg->{source} unless defined($lowered_arg) && length($lowered_arg);
   } else {
    if (ref($arg) eq 'HASH'
     && ($arg->{kind} // '') eq 'variable'
     && _user_function_scalar_value_name($deps, $arg->{name})) {
     $lowered_arg = _lower_source_slot_bare_scalar_read_expr($arg->{name}, $deps);
    } else {
     my $arg_opts = $opts->{bare_scalar_read} ? { bare_scalar_read => 1 } : { variable_source => 1 };
     $lowered_arg = $lower_ast_value_node->($arg, $arg_opts);
    }
    $lowered_arg = $ast_expr_source_node->($arg)
     unless defined($lowered_arg) && length($lowered_arg);
    $lowered_arg = $arg->{source} unless defined($lowered_arg) && length($lowered_arg);
   }
   return undef unless defined($lowered_arg) && length($lowered_arg);
   push @lowered_args, $lowered_arg;
  }

	 return $legacy_method_value_expr->($method.'('.join(', ', @lowered_args).')')
	};
	$lower_ast_aggregate_call_node = sub {
	 my ($node) = @_;
	 return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'call';
	 my $args = $node->{args} || [];
  return undef unless ref($args) eq 'ARRAY';
  my $method = $ast_aggregate_call_method->($node->{name}, scalar(@$args));
  return undef unless defined($method) && length($method);

  if ($method eq 'has_key') {
   my @values;
   foreach my $arg (@$args) {
    my $value = $lower_ast_value_node->($arg, { bare_scalar_read => 1 });
    $value = $legacy_method_value_expr->($arg->{source})
     unless defined($value) && length($value);
    return undef unless defined($value) && length($value);
    push @values, $value;
   }
   # Keep completed function/Hash operands out of the DSL compatibility parser.
   return 'do { my $__ls_has_key = '.$values[0].'; my $__ls_has_key_key = '.$values[1].'; defined($__ls_has_key) ? ((exists $__ls_has_key->{$__ls_has_key_key}) ? 1 : 0) : 0 }';
  }

  if ($method eq 'flat' && @$args == 1 && ref($args->[0]) eq 'HASH') {
   my $value = $args->[0];
   my $kind = $value->{kind} // '';
   if ($kind eq 'variable' && ($value->{name} // '') =~ /\A[IL]MATCH_(LIST|HASH)\z/o) {
    # Reserved capture storage is not an ordinary scalar binding. Reuse the
    # explicit helpers' existing sigil-aware compatibility lowering.
    my $helper = $1 eq 'LIST' ? 'flat_array' : 'flat_hash';
    return $lower_flat_list_value_expr->($helper.'('.$value->{name}.')');
   }
   my $binding_kind = $kind eq 'variable' ? $bare_symbol_kind->($value->{name}) : undef;
   # Legacy rule accumulators still use their aggregate slots. Ordinary bound
   # and computed values need runtime dispatch: their container kind cannot be
   # inferred from the source spelling. Evaluate the argument once in scalar
   # context, then expose its elements to the enclosing list context.
   if ((!defined($binding_kind) || $binding_kind eq 'scalar')
       && $kind =~ /\A(?:variable|array_literal|hash_literal|indexed_var|nested_access|call|fluent_chain|block_value|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access)\z/o) {
    my $value_expr = $lower_ast_value_node->($value, { bare_scalar_read => 1 });
    if (defined($value_expr) && length($value_expr)) {
     return 'do { my $__ls_flat_value = '.$value_expr.'; '
      .'(defined($__ls_flat_value) && ref($__ls_flat_value) eq \'ARRAY\') ? @{$__ls_flat_value} : '
      .'(defined($__ls_flat_value) && ref($__ls_flat_value) eq \'HASH\') ? %{$__ls_flat_value} : () }';
    }
   }
  }

  if ($method eq 'copy' && @$args == 1 && ref($args->[0]) eq 'HASH'
   && ($args->[0]{kind} // '') eq 'call') {
   my $container = $args->[0];
   my $container_args = $container->{args} || [];
   if (ref($container_args) eq 'ARRAY'
    && @$container_args == 1
    && ref($container_args->[0]) eq 'HASH'
    && ($container_args->[0]{kind} // '') eq 'variable'
    && (($bare_symbol_kind->($container_args->[0]{name}) // '') eq 'scalar')) {
    return $lower_scalar_bound_array_snapshot_expr->($container_args->[0]{name})
     if ($container->{name} // '') eq 'array';
    return $lower_scalar_bound_hash_snapshot_expr->($container_args->[0]{name})
     if ($container->{name} // '') eq 'hash';
   }
  }

  if ($method eq 'copy' && @$args == 1 && ref($args->[0]) eq 'HASH'
      && ($args->[0]{kind} // '') ne 'variable'
      && !(($args->[0]{kind} // '') eq 'call'
           && ($args->[0]{name} // '') =~ /\Aflat(?:_array|_hash)?\z/o)) {
   # Typed literals and computed producers must not be reconstructed as bare
   # compatibility names (notably true/undef and numeric rule-array spellings).
   # Variables retain the legacy kind-provider/storage path; flat keeps its
   # existing list materialization rather than being scalarized here.
   my $value = $lower_ast_value_node->($args->[0], { bare_scalar_read => 1 });
   return _value_copy_expr($value) if defined($value) && length($value);
  }

  if ($method eq 'hash'
      && !(@$args == 1 && ref($args->[0]) eq 'HASH' && ($args->[0]{kind} // '') eq 'variable')) {
   # Constructor values must stay on the typed AST path. Reconstructing DSL
   # shapes while lowering their calls mixes bare names with host code; sending
   # a fully lowered shape back through the DSL parser also misreads Perl's =>.
   my @pairs;
   for (my $index = 0; $index < @$args; ) {
    my $key = $args->[$index];
    if (($key->{kind} // '') eq 'call' && ($key->{name} // '') =~ /\Aflat(?:_array|_hash)?\z/o) {
     if ($key->{name} eq 'flat') {
      my $flat = $lower_ast_value_node->($key, { bare_scalar_read => 1 });
      return undef unless defined($flat) && length($flat);
      push @pairs, _materialize_list_operand_expr($flat);
      ++$index;
      next;
     }
     my @flat_args;
     foreach my $arg (@{$key->{args} || []}) {
      my $source = $ast_expr_source_node->($arg);
      return undef unless defined($source) && length($source);
      push @flat_args, $source;
     }
     my $flat = $lower_flat_list_value_expr->($key->{name}.'('.join(', ', @flat_args).')');
     return undef unless defined($flat) && length($flat);
     push @pairs, _materialize_list_operand_expr($flat);
     ++$index;
     next;
    }
    return undef unless $index + 1 < @$args;
    my $key_source = $ast_expr_source_node->($key);
    # Computed keys need the same typed value lowering as values, including
    # block-local returns. Bare and literal tags keep their existing policy.
    my $key_expr = ($key->{kind} // '') =~ /\A(?:block_value|call|fluent_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access)\z/o
     ? $lower_ast_value_node->($key, { bare_scalar_read => 1 })
     : _normalize_method_tag_expr($key_source, $deps);
    my $value = $args->[$index + 1];
    my $value_expr = $lower_ast_value_node->($value, { bare_scalar_read => 1 });
    $value_expr = $legacy_method_value_expr->($value->{source})
     unless defined($value_expr) && length($value_expr);
    return undef unless defined($key_expr) && length($key_expr);
    return undef unless defined($value_expr) && length($value_expr);
    push @pairs, _materialize_list_operand_expr($key_expr).' => '._materialize_list_operand_expr($value_expr);
    $index += 2;
   }
   return '{'.join(', ', @pairs).'}';
  }

  my @arg_exprs;
  my @internal_array_pipeline_arg_exprs;
  foreach my $arg (@$args) {
   my $arg_expr = $lower_ast_scalar_assignment_value_node->($arg);
   my $internal_array_pipeline_arg_expr;
   if (!(defined($arg_expr) && length($arg_expr))
       && !($method eq 'array' && @$args != 1)
       && ref($arg) eq 'HASH'
       && ($arg->{kind} // '') eq 'variable'
       && _user_function_scalar_value_name($deps, $arg->{name})) {
    # Aggregate helpers own the runtime typed-value interpretation of a bare
    # binding. Preserve its spec-level name here instead of exposing the Perl
    # scalar spelling to the compatibility lowerer. Multi-argument array
    # constructors emit values directly; let their value lowerer handle names.
    $arg_expr = $arg->{name};
   }
   if (!(defined($arg_expr) && length($arg_expr))
       && ref($arg) eq 'HASH'
       && ($arg->{kind} // '') eq 'call'
       && defined($arg->{name})
       && $arg->{name} =~ /^__array_value_/o) {
    my @pipeline_args;
    foreach my $pipeline_arg (@{$arg->{args} || []}) {
     my $pipeline_arg_expr = $ast_expr_source_node->($pipeline_arg);
     $pipeline_arg_expr = $pipeline_arg->{source}
      if ref($pipeline_arg) eq 'HASH' && !(defined($pipeline_arg_expr) && length($pipeline_arg_expr));
     return undef unless defined($pipeline_arg_expr) && length($pipeline_arg_expr);
     push @pipeline_args, $pipeline_arg_expr;
    }
    $internal_array_pipeline_arg_expr = $lower_array_pipeline_value_expr->({
     method => $arg->{name},
     args => \@pipeline_args,
    });
   }
   if (!(defined($arg_expr) && length($arg_expr))
       && ($method eq 'contains' || $method eq 'index_of' || $method eq 'count' || $method eq 'count_keys')
       && ref($arg) eq 'HASH'
       && ($arg->{kind} // '') eq 'block_value') {
    # Keep block statements on their typed owner. Reconstructing their source
    # can turn a mutation-yielding value block into a Perl Hash or invalid code.
    $arg_expr = $lower_ast_value_node->($arg, { bare_scalar_read => 1 });
   }
   if (!(defined($arg_expr) && length($arg_expr)) && $method eq 'array' && @$args != 1) {
    $arg_expr = $lower_ast_value_node->($arg, { bare_scalar_read => 1 })
     if ref($arg) eq 'HASH';
   }
   $arg_expr = $ast_expr_source_node->($arg)
    unless defined($arg_expr) && length($arg_expr);
   $arg_expr = $arg->{source} unless defined($arg_expr) && length($arg_expr);
   return undef unless defined($arg_expr) && length($arg_expr);
   push @arg_exprs, $arg_expr;
   push @internal_array_pipeline_arg_exprs, $internal_array_pipeline_arg_expr;
  }

  if (@arg_exprs == 1 && $method =~ /^(?:num_sum|num_avg|num_median|num_range|num_min|num_max)$/o) {
   my $pipeline_target = $internal_array_pipeline_arg_exprs[0];
   $pipeline_target = $lower_internal_array_pipeline_target_expr->($arg_exprs[0])
    unless defined($pipeline_target) && length($pipeline_target);
   my $pipeline_reducer = $lower_numeric_array_reducer_source_expr->($method, $pipeline_target);
   return $pipeline_reducer if defined($pipeline_reducer) && length($pipeline_reducer);
  }

  if (@$args == 1
   && ref($args->[0]) eq 'HASH'
   && ($args->[0]{kind} // '') eq 'variable'
   && (($bare_symbol_kind->($args->[0]{name}) // '') eq 'scalar')) {
   return $lower_scalar_bound_array_snapshot_expr->($args->[0]{name}) if $method eq 'array';
   return $lower_scalar_bound_hash_snapshot_expr->($args->[0]{name}) if $method eq 'hash';
  }

  return '['.join(', ', map { _materialize_list_operand_expr($_) } @arg_exprs).']'
   if $method eq 'array' && @arg_exprs != 1;

  return $legacy_method_value_expr->(
   $method.'('.join(', ', @arg_exprs).')',
   $node->{source_span},
  )
 };
 $lower_ast_fluent_chain_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH' && ($node->{kind} // '') eq 'fluent_chain';
  my $receiver = $node->{receiver};
  my $calls = $node->{calls} || [];
  return undef unless ref($receiver) eq 'HASH' && ref($calls) eq 'ARRAY' && @$calls;
  my @normalized_calls;
  foreach my $call (@$calls) {
   return undef unless ref($call) eq 'HASH';
   my $method = $call->{method} // '';
   my $normalized = _normalize_contextual_codeblock_call_node($deps, 'receiver', $call, $method);
   return _actionir_ast_unsupported_helper_expr($method) if defined($normalized->{error});
   push @normalized_calls, $normalized->{node};
  }
  $calls = \@normalized_calls;

  # Invalid call shapes and terminal continuations are complete null
  # expressions; reject them before lowering any receiver or operand effects.
  for (my $index = 0; $index < @$calls; ++$index) {
   my $call = $calls->[$index];
   my $method = $call->{method} // '';
   # input_slice is function-only in typed chains. A raw-Perl receiver keeps
   # its compatibility concatenation path and remains an explicit dependency.
   return _actionir_ast_unsupported_helper_expr($method)
    if $method eq 'input_slice' && ($receiver->{kind} // '') ne 'raw_perl';
   my $aggregate_args = $call->{args} || [];
   # A function receiver supplies the first free-helper operand. Reject a bad
   # initial pipeline signature before legacy folding can manufacture host calls.
   if ($index == 0
       && $method =~ /\A(?:split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)\z/o
       && ($call->{source_method} // $method) eq $method
       && ($receiver->{kind} // '') eq 'call'
       && _user_function_definition_for_name($deps, $receiver->{name})) {
    return _actionir_ast_unsupported_helper_expr($method)
     unless defined($ast_aggregate_call_method->($method, 1 + @$aggregate_args));
   }
   return 'undef' if $method eq 'sorted' && @$aggregate_args;
   return 'undef' if $method eq 'take' && @$aggregate_args > 1;
   return 'undef' if $method eq 'join_values' && @$aggregate_args != 1;
   return 'undef' if $method eq 'coalesce' && !@$aggregate_args;
   return 'undef' if $method eq 'split_tagged_records' && @$aggregate_args < 2;
   return 'undef' if ($method eq 'and' || $method eq 'or') && !@$aggregate_args;
   return 'undef' if $method eq 'not' && @$aggregate_args;
   return _actionir_ast_unsupported_helper_expr('copy') if $method eq 'copy' && @$aggregate_args;
   if (_is_scalar_string_receiver_value_chain_method($method)) {
    return 'undef' unless defined($ast_value_only_call_method->($method, 1 + @$aggregate_args));
   }
   return 'undef' if $method =~ /^(?:contains|index_of|has_key|starts_with|ends_with|contains_substr|matches|str_eq|str_ne|str_gt|str_ge|str_lt|str_le)$/o && @$aggregate_args != 1;
   return 'undef' if $method =~ /^(?:first|last|count|count_keys|length|is_empty|is_nonempty|is_defined|is_undefined)$/o && @$aggregate_args;
   if ($method =~ /\A(?:sum|avg|median|range)\z/) {
    return 'undef' if @$aggregate_args;
   }
   my $family = _number_receiver_value_chain_return_family($method);
   next unless defined($family);
   return 'undef' if $family eq 'terminal' && $index < $#$calls;
   my $args = $call->{args} || [];
   next if ($method eq 'min' || $method eq 'max') && !@$args;
   my $helper = _number_receiver_method_helper_name($method);
   return 'undef' unless defined($ast_value_only_call_method->($helper, 1 + @$args));
  }

  # A terminal Count or CountKeys on a value block uses the same typed owner as
  # its free form, rather than rebuilding the block through the legacy bridge.
  my $terminal_count_call = @$calls == 1 ? $calls->[0] : undef;
  if (($receiver->{kind} // '') eq 'block_value'
      && ref($terminal_count_call) eq 'HASH'
      && ($terminal_count_call->{method} // '') =~ /\A(?:count|count_keys)\z/o
      && ($terminal_count_call->{source_method} // $terminal_count_call->{method}) eq $terminal_count_call->{method}
      && ref($terminal_count_call->{args}) eq 'ARRAY'
      && !@{$terminal_count_call->{args}}
      && !$terminal_count_call->{trailing_block_arg}
      && !$terminal_count_call->{receiver_trailing_block_arg}) {
   return $lower_ast_value_node->({
    kind => 'call', name => $terminal_count_call->{method}, source_method => $terminal_count_call->{method},
    args => [$receiver], source_span => $node->{source_span},
   }, { bare_scalar_read => 1 });
  }

  # Presence sources and one-key prefixes retain rejection across kind
  # transitions while preserving source-before-key evaluation and snapshots.
  my $ordinary_has_key_result_chain = (_ordinary_free_has_key_result_source($receiver)
    || (($calls->[0]{method} // '') eq 'has_key'
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq 'has_key'
     && ref($calls->[0]{args}) eq 'ARRAY' && @{$calls->[0]{args}} == 1
     && !(grep { ref($_) ne 'HASH'
       || ($_->{kind} // '') !~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o } @{$calls->[0]{args}})))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Canonical membership prefixes retain source/needle effects and snapshots,
  # then dispatch every continuation using the actual result kind.
  my $ordinary_contains_result_chain = (_ordinary_free_contains_result_source($receiver)
    || (($calls->[0]{method} // '') eq 'contains'
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq 'contains'
     && ref($calls->[0]{args}) eq 'ARRAY' && @{$calls->[0]{args}} == 1
     && !(grep { ref($_) ne 'HASH'
       || ($_->{kind} // '') !~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o } @{$calls->[0]{args}})))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Canonical index sources retain source/needle effects and actual result kinds.
  my $ordinary_index_result_chain = (_ordinary_free_index_result_source($receiver)
    || (($calls->[0]{method} // '') eq 'index_of'
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq 'index_of'
     && ref($calls->[0]{args}) eq 'ARRAY' && @{$calls->[0]{args}} == 1
     && !(grep { ref($_) ne 'HASH'
       || ($_->{kind} // '') !~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o } @{$calls->[0]{args}})))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Canonical Count sources retain zero and snapshot their source before
  # every continuation. The first receiver count keeps its source-domain policy.
  my $ordinary_count_result_chain = (_ordinary_free_count_result_source($receiver)
    || (($calls->[0]{method} // '') eq 'count'
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq 'count'
     && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}}))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Length keeps its scalar/Array producer; only its numeric result gains
  # the existing actual-kind continuation guards.
  my $ordinary_length_result_chain = (_ordinary_free_length_result_source($receiver)
    || (($calls->[0]{method} // '') eq 'length'
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq 'length'
     && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}}))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Canonical free CountKeys and zero-extra prefixes retain result kinds,
  # including registered functions lowered by their existing typed value owner.
  my $ordinary_key_count_result_chain = (_ordinary_free_key_count_result_source($receiver)
    || (($calls->[0]{method} // '') eq 'count_keys'
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq 'count_keys'
     && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}}))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Canonical copy results and zero-extra prefixes keep rejection distinct from
  # legitimate null. Do not fold later logical/copy steps out of this chain.
  my $ordinary_copy_result_chain = (_ordinary_copy_result_source($receiver)
    || (($calls->[0]{method} // '') eq 'copy'
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq 'copy'
     && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}}))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Ordinary Hash views yield Arrays, then dispatch each consumer by its actual
  # result kind. A terminal first view keeps its original producer/input policy.
  # Keep compatibility callable receivers on their existing route.
  my $ordinary_hash_view_result_chain = (_ordinary_free_hash_view_result_source($receiver)
    || (@$calls > 1 && ($receiver->{kind} // '') ne 'raw_perl'
     && !(($receiver->{kind} // '') eq 'call'
       && _user_function_definition_for_name($deps, $receiver->{name}))
     && ($calls->[0]{method} // '') =~ /\A(?:sorted_keys|sorted_values)\z/o
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq $calls->[0]{method}
     && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}}))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  my $ordinary_hash_value_result_chain = (_ordinary_hash_value_result_call($receiver, 0)
    || (@$calls > 1 && ($receiver->{kind} // '') ne 'raw_perl'
     && !(($receiver->{kind} // '') eq 'call'
       && _user_function_definition_for_name($deps, $receiver->{name}))
     && _ordinary_hash_value_result_call($calls->[0], 1)))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Valid function sources reuse the terminal transform producer; wrong fixed
  # or variadic signatures keep their existing unresolved rejection path.
  my $array_transform_receiver_signature_valid = 1;
  if (@$calls > 1 && _ordinary_array_transform_result_call($calls->[0], 1)
      && ($receiver->{kind} // '') eq 'call') {
   my $definition = _user_function_definition_for_name($deps, $receiver->{name});
   if (ref($definition) eq 'HASH') {
    my $signature = _user_function_call_signature($definition);
    my $args = $receiver->{args} || [];
    $array_transform_receiver_signature_valid = ref($signature) eq 'HASH' && ref($args) eq 'ARRAY'
     && @$args >= $signature->{min_arity}
     && (!defined($signature->{max_arity}) || @$args <= $signature->{max_arity});
   }
  }
  my $ordinary_array_transform_result_chain = (_ordinary_array_transform_result_call($receiver, 0)
    || (@$calls > 1 && ($receiver->{kind} // '') ne 'raw_perl'
     && $array_transform_receiver_signature_valid
     && _ordinary_array_transform_result_call($calls->[0], 1)))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Reuse the terminal producer for valid function sources. Invalid signatures
  # retain their existing rejection instead of becoming a valid empty Array.
  my $array_pipeline_receiver_signature_valid = 1;
  if (@$calls > 1 && _ordinary_array_pipeline_result_call($calls->[0], 1)
      && ($receiver->{kind} // '') eq 'call') {
   my $definition = _user_function_definition_for_name($deps, $receiver->{name});
   if (ref($definition) eq 'HASH') {
    my $signature = _user_function_call_signature($definition);
    my $args = $receiver->{args} || [];
    $array_pipeline_receiver_signature_valid = ref($signature) eq 'HASH' && ref($args) eq 'ARRAY'
     && @$args >= $signature->{min_arity}
     && (!defined($signature->{max_arity}) || @$args <= $signature->{max_arity});
   }
  }
  my $ordinary_array_pipeline_result_chain = (_ordinary_array_pipeline_result_call($receiver, 0)
    || (@$calls > 1 && ($receiver->{kind} // '') ne 'raw_perl'
     && $array_pipeline_receiver_signature_valid
     && _ordinary_array_pipeline_result_call($calls->[0], 1)))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Copy and collection results stay together; other source roles retain copy
  # links here so folding cannot turn an earlier rejection into ordinary null.
  my $guarded_copy_chain = $ordinary_copy_result_chain || $ordinary_hash_view_result_chain || $ordinary_hash_value_result_chain || $ordinary_array_transform_result_chain || $ordinary_array_pipeline_result_chain
   || (($ordinary_has_key_result_chain || $ordinary_contains_result_chain
    || $ordinary_index_result_chain || $ordinary_count_result_chain || $ordinary_length_result_chain || $ordinary_key_count_result_chain)
   && (grep { ($_->{method} // '') eq 'copy' } @$calls)
   && !(grep { ($_->{method} // '') =~ /\A(?:and|or|not)\z/o } @$calls));
  # A logical producer must not turn a rejected size/copy/view prefix into valid null.
  # Keep these canonical chains together, including any ordinary copy links.
  my $guarded_result_logical_chain = ($ordinary_count_result_chain || $ordinary_length_result_chain || $ordinary_key_count_result_chain
    || $ordinary_copy_result_chain || $ordinary_hash_view_result_chain || $ordinary_hash_value_result_chain || $ordinary_array_transform_result_chain || $ordinary_array_pipeline_result_chain)
   && (grep { ($_->{method} // '') =~ /\A(?:and|or|not)\z/o } @$calls);

  # Logical and copy receivers consume generic typed values. Fold prefixes
  # into the same typed function producers so primitive kinds, source snapshots
  # and actual-result continuations do not depend on a guessed receiver family.
  if (!$guarded_copy_chain && !$guarded_result_logical_chain
      && (grep { ($_->{method} // '') =~ /\A(?:and|or|not|copy)\z/ } @$calls)) {
   my $value_node = $receiver;
   my @prefix_calls;
   foreach my $call (@$calls) {
    my $method = $call->{method} // '';
    unless ($method =~ /\A(?:and|or|not|copy)\z/) {
     push @prefix_calls, $call;
     next;
    }
    if (@prefix_calls) {
     $value_node = {
      kind => 'fluent_chain', receiver => $value_node,
      calls => [@prefix_calls], source_span => $node->{source_span},
     };
     @prefix_calls = ();
    }
    $value_node = {
     kind => 'call', name => $method,
     args => [$value_node, @{$call->{args} || []}],
     source_span => $call->{source_span},
    };
   }
   if (@prefix_calls) {
    $value_node = {
     kind => 'fluent_chain', receiver => $value_node,
     calls => [@prefix_calls], source_span => $node->{source_span},
    };
   }
   return $lower_ast_value_node->($value_node, { bare_scalar_read => 1 });
  }

  my $logical_receiver = ($receiver->{kind} // '') eq 'call'
   && ($receiver->{name} // '') =~ /\A(?:and|or|not)\z/;
  if ($logical_receiver) {
   my $args = $receiver->{args} || [];
   my $valid = $receiver->{name} eq 'not' ? (@$args == 1) : (@$args >= 1);
   # Source arity owns the error before an unknown invalid operand is scanned.
   return $lower_ast_logical_call_node->($receiver) unless $valid;
  }

  my $receiver_expr;
  my $prepared_callable_index_receiver = 0;
  $receiver_expr = $lower_ast_value_node->($receiver, { bare_scalar_read => 1 })
   if ($receiver->{kind} // '') eq 'call' && $receiver->{trailing_block_arg};
  $receiver_expr = $lower_ast_scalar_assignment_value_node->($receiver)
   if ($receiver->{kind} // '') eq 'call'
   && (($receiver->{name} // '') eq 'set' || ($receiver->{name} // '') eq '=');
  if (($receiver->{kind} // '') eq 'raw_perl') {
   my $leading = _split_leading_call_suffix($receiver->{source});
   if (ref($leading) eq 'HASH') {
    my $call_node = _parse_method_value_ast_expr($leading->{call_source}, $deps);
    my $call_expr = $lower_ast_codeblock_variable_call_node->($call_node)
     if ref($call_node) eq 'HASH';
    if (defined($call_expr) && length($call_expr)) {
     my $suffix = $leading->{suffix};
     if (defined($suffix) && $suffix =~ /\A\s*\[/s) {
      my @segments;
      pos($suffix) = 0;
      while ($suffix =~ /\G\s*\[\s*([^\[\]]+?)\s*\]/gc) {
       my $segment_node = _parse_method_value_ast_expr($1, $deps);
       my $segment_expr = $lower_ast_value_node->($segment_node, { bare_scalar_read => 1 })
        if ref($segment_node) eq 'HASH';
       $segment_expr = $ast_expr_source_node->($segment_node)
        if ref($segment_node) eq 'HASH' && !(defined($segment_expr) && length($segment_expr));
       @segments = () unless defined($segment_expr) && length($segment_expr);
       last unless defined($segment_expr) && length($segment_expr);
       push @segments, $segment_expr;
      }
      if (@segments && defined(pos($suffix)) && pos($suffix) == length($suffix)) {
       $receiver_expr = 'do { require LinkedSpec::CodeblockRuntime; '
        .'LinkedSpec::CodeblockRuntime::read_path('.$call_expr.', ['.join(', ', @segments).']) }';
       $prepared_callable_index_receiver = 1;
      }
     } else {
      $receiver_expr = '('.$call_expr.')'.($suffix // '');
     }
    }
   }
  }
  # Preserve authored calls until typed value producers lower their operands together.
  $receiver_expr = $receiver->{source}
   if !(defined($receiver_expr) && length($receiver_expr))
   && ($receiver->{kind} // '') eq 'call'
   && ($calls->[0]{method} // '') =~ /^(?:has_key|is_empty|is_nonempty|is_defined|is_undefined)$/o;
  $receiver_expr = $ast_expr_source_node->($receiver)
   unless defined($receiver_expr) && length($receiver_expr);
  $receiver_expr = $receiver->{source} unless defined($receiver_expr) && length($receiver_expr);
  return undef unless defined($receiver_expr) && length($receiver_expr);
  if (($receiver->{kind} // '') eq 'raw_perl' && $receiver_expr =~ /^\((.*)\)$/s) {
   my $inner = $1;
   my $inner_node = _parse_method_value_ast_expr($inner, $deps);
   my $inner_expr = $lower_ast_value_node->($inner_node, { bare_scalar_read => 1 })
    if ref($inner_node) eq 'HASH';
   $receiver_expr = $inner_expr if defined($inner_expr) && length($inner_expr);
  }

  # Keep guarded source prefixes together with their immediate with bodies
  # so a rejected consumer cannot be normalized into an ordinary null.
  my $constructor_result_source = _ordinary_constructor_result_source($receiver);
  my $free_string_result_source = _ordinary_free_string_result_source($receiver);
  my $free_numeric_result_source = _ordinary_free_numeric_result_source($receiver)
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Existing canonical String receiver prefixes retain their result guards
  # after explicit Array bridges. Dedicated traversal/overload routes stay separate.
  my $ordinary_string_receiver_prefix = _is_scalar_string_receiver_value_chain_method($calls->[0]{method})
   && ($calls->[0]{source_method} // $calls->[0]{method}) eq $calls->[0]{method}
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || ($_->{receiver_trailing_block_arg} && ($_->{method} // '') ne 'with') } @$calls);
  # Numeric prefixes retain rejection state through later immediate with.
  # Zero-extra min/max remains the Array reducer's existing route.
  my $ordinary_number_receiver_prefix = ($calls->[0]{method} // '') =~ /\A(?:abs|floor|ceil|round|add|sub|mul|div|mod|clamp|min|max|eq|ne|gt|ge|lt|le)\z/o
   && ($calls->[0]{source_method} // $calls->[0]{method}) eq $calls->[0]{method}
   && ref($calls->[0]{args}) eq 'ARRAY'
   && (($calls->[0]{method} // '') !~ /\A(?:min|max)\z/o || @{$calls->[0]{args}})
   && !(grep { ref($_) ne 'HASH'
     || ($_->{kind} // '') !~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o } @{$calls->[0]{args}})
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Ordinary logical methods already fold into typed eager call producers.
  # Their Boolean results need the same persistent guard as other scalar sources.
  my $ordinary_logical_result_source = $logical_receiver
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && ($receiver->{source_method} // $receiver->{name}) eq $receiver->{name}
   && !$receiver->{trailing_block_arg}
   && !(grep { ref($_) ne 'HASH'
     || ($_->{kind} // '') !~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o } @{$receiver->{args} || []})
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Lexical source roles retain numeric flags and operand snapshots. Keep
  # unknown, traversal and trailing-overload chains on their existing routes.
  my $ordinary_lexical_result_chain = (_ordinary_free_lexical_result_source($receiver)
    || (($calls->[0]{method} // '') =~ /\Astr_(?:eq|ne|gt|ge|lt|le)\z/o
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq $calls->[0]{method}
     && ref($calls->[0]{args}) eq 'ARRAY' && @{$calls->[0]{args}} == 1
     && !(grep { ref($_) ne 'HASH'
       || ($_->{kind} // '') !~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o } @{$calls->[0]{args}})))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Definedness sources and zero-operand prefixes retain rejection across
  # kind transitions without changing their predicate or numeric scalar slots.
  my $ordinary_definedness_result_chain = (_ordinary_free_definedness_result_source($receiver)
    || (($calls->[0]{method} // '') =~ /\Ais_(?:defined|undefined)\z/o
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq $calls->[0]{method}
     && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}}))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Emptiness sources and zero-operand prefixes retain rejection across
  # kind transitions without changing their producer or empty-value domains.
  my $ordinary_emptiness_result_chain = (_ordinary_free_emptiness_result_source($receiver)
    || (($calls->[0]{method} // '') =~ /\Ais_(?:empty|nonempty)\z/o
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq $calls->[0]{method}
     && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}}))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  # Ordinary String-predicate prefixes preserve their flag kinds and
  # source/operand snapshots while retaining rejection across kind transitions.
  my $ordinary_string_predicate_result_chain = (_ordinary_free_string_predicate_result_source($receiver)
    || (($calls->[0]{method} // '') =~ /\A(?:starts_with|ends_with|contains_substr|matches)\z/o
     && ($calls->[0]{source_method} // $calls->[0]{method}) eq $calls->[0]{method}
     && ref($calls->[0]{args}) eq 'ARRAY' && @{$calls->[0]{args}} == 1
     && !(grep { ref($_) ne 'HASH'
       || (!(($calls->[0]{method} // '') eq 'matches' && ($_->{kind} // '') eq 'regex')
        && ($_->{kind} // '') !~ /\A(?:variable|string|number|boolean|undef|array_literal|hash_literal|block_value|call|fluent_chain|receiver_mutation_chain|indexed_var|nested_access|value_access|assign_scalar|assign_array_append|assign_hash_index|assign_nested_access|codeblock_literal)\z/o) } @{$calls->[0]{args}})))
   && !defined(_actionir_ast_first_unknown_value_call_name($node, $deps))
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || (($_->{trailing_block_arg} || $_->{receiver_trailing_block_arg}) && ($_->{method} // '') ne 'with') } @$calls);
  my $guarded_result_with_chain = (_ordinary_free_default_result_source($receiver)
    || $constructor_result_source || $ordinary_copy_result_chain || $ordinary_hash_view_result_chain || $ordinary_hash_value_result_chain || $ordinary_array_transform_result_chain || $ordinary_array_pipeline_result_chain
    || $free_string_result_source || $ordinary_string_receiver_prefix
    || $free_numeric_result_source || $ordinary_number_receiver_prefix
    || $ordinary_logical_result_source || $ordinary_lexical_result_chain
    || $ordinary_definedness_result_chain || $ordinary_emptiness_result_chain
    || $ordinary_has_key_result_chain || $ordinary_string_predicate_result_chain
    || $ordinary_contains_result_chain || $ordinary_index_result_chain || $ordinary_count_result_chain || $ordinary_length_result_chain || $ordinary_key_count_result_chain)
   && (grep { ($_->{method} // '') eq 'with' && $_->{receiver_trailing_block_arg} } @$calls)
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '')
     || ($_->{receiver_trailing_block_arg} && ($_->{method} // '') ne 'with') } @$calls);
  if (!$guarded_result_with_chain
      && (grep { ref($_) eq 'HASH' && $_->{receiver_trailing_block_arg} && !_is_tree_traversal_receiver_method($_->{method} // '') } @$calls)) {
   # Keep normalized with bodies and their returned values in the typed path.
   # Rebuilding source loses result ownership before Hash continuations lower.
   if (!(grep { $_->{receiver_trailing_block_arg} && ($_->{method} // '') ne 'with' } @$calls)) {
    my $value_node = $receiver;
    my @prefix;
    foreach my $call (@$calls) {
     if ($call->{receiver_trailing_block_arg}) {
      return _actionir_ast_unsupported_helper_expr('with')
       unless ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
      $value_node = {kind => 'fluent_chain', receiver => $value_node, calls => [@prefix]}
       if @prefix;
      @prefix = ();
      $value_node = {
       kind => 'call', name => 'with', source_method => 'with',
       args => [$value_node, @{$call->{args}}], trailing_block_arg => 1,
       source_span => $call->{source_span},
      };
     } else {
      push @prefix, $call;
     }
    }
    $value_node = {kind => 'fluent_chain', receiver => $value_node, calls => [@prefix]}
     if @prefix;
    return $lower_ast_value_node->($value_node, {bare_scalar_read => 1});
   }
   _trace_method_decision(
    phase => 'lower_ast_fluent_chain_node',
    label => 'fluent_chain',
    decision => 'ast_receiver_with_trailing_block_chain',
    taken => 1,
    context => { steps => scalar(@$calls) },
   );

   my $synthetic_expr = $receiver_expr;
   foreach my $call (@$calls) {
    return undef unless ref($call) eq 'HASH';
    my $method = $call->{method} // '';
    if ($call->{receiver_trailing_block_arg}) {
     my $args = $call->{args} || [];
     return _actionir_ast_unsupported_helper_expr('with')
      unless ref($args) eq 'ARRAY' && @$args == 1;
     my $block_node = $args->[0];
     return _actionir_ast_unsupported_helper_expr('with') unless ref($block_node) eq 'HASH';
     my $block_kind = $block_node->{kind} // '';
     my $block_source = $block_node->{source_text};
     $block_source = $block_node->{source}
      unless defined($block_source) && length($block_source);
     return _actionir_ast_unsupported_helper_expr('with')
      unless defined($block_source) && length($block_source);
     $synthetic_expr = $block_kind eq 'codeblock_argument'
      ? 'with('.$synthetic_expr.') '.$block_source
      : 'with('.$synthetic_expr.', '.$block_source.')';
     next;
    }
    my $source = $call->{source};
    return undef unless defined($source) && length($source);
    $synthetic_expr .= '.'.$source;
   }

   my $lowered = _lower_method_value_expr($synthetic_expr, $deps);
   return $lowered if defined($lowered) && length($lowered);
   return $legacy_method_value_expr->($synthetic_expr)
  }

  my $receiver_is_with_trailing_block = (($receiver->{kind} // '') eq 'call'
   && ($receiver->{name} // '') eq 'with'
   && $receiver->{trailing_block_arg}) ? 1 : 0;
  unless ($receiver_is_with_trailing_block) {
   my $unknown = _actionir_ast_first_unknown_value_call_name($node, $deps);
   my $unknown_expr = _actionir_ast_unsupported_helper_expr($unknown);
   return $unknown_expr if defined($unknown_expr) && length($unknown_expr);
  }

  my $chain_arg_exprs = sub {
   my ($args) = @_;
   return undef unless ref($args) eq 'ARRAY';
   my @arg_exprs;
   foreach my $arg (@$args) {
    my $arg_expr = $lower_ast_scalar_assignment_value_node->($arg);
    $arg_expr = $ast_expr_source_node->($arg)
     unless defined($arg_expr) && length($arg_expr);
    $arg_expr = $arg->{source}
     if ref($arg) eq 'HASH' && !(defined($arg_expr) && length($arg_expr));
    return undef unless defined($arg_expr) && length($arg_expr);
    push @arg_exprs, $arg_expr;
   }
   return \@arg_exprs
  };

	  my $array_chain_return_family = sub {
	   my ($method) = @_;
	   return 'scalar_result' if defined($method) && $method =~ /^(?:contains|index_of|is_empty|is_nonempty|is_defined|is_undefined)$/o;
	   return 'selected' if defined($method) && $method =~ /^(?:first|last|count|length)$/o;
	   return 'array' if defined($method)
	    && $method =~ /^(?:copy|sorted|reversed|take|take_last|drop_front|drop_back|slice|concat_arrays|split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)$/o;
   return 'terminal'
  };

  my $append_array_chain_call = sub {
   my ($current_expr, $call) = @_;
   my $method = $call->{method} // '';
   return undef if $method =~ /^(?:push_front|push_back|pop_front|pop_back)$/o;
   return undef unless $method eq 'length' || _is_array_receiver_value_chain_method($method);
   my $arg_exprs = $chain_arg_exprs->($call->{args} || []);
   return undef unless ref($arg_exprs) eq 'ARRAY';

   my $finish_array_call = sub {
    my ($expression, $family) = @_;
    # Default guards already contain emitted host expressions.
    if ($current_expr =~ /^do\s*\{/s) {
     $expression = $legacy_method_value_expr->($expression);
     return undef unless defined($expression) && length($expression);
    }
    return [$expression, $family];
   };
   if ($method eq 'join_values') {
    return undef unless @$arg_exprs == 1;
    return $finish_array_call->('join_values('.$arg_exprs->[0].', '.$current_expr.')', 'scalar_result');
   }
   if ($method =~ /^(?:sum|avg|median|range|min|max)$/o) {
    return ['undef', 'terminal'] unless @$arg_exprs == 0;
    return $finish_array_call->($method.'('.$current_expr.')', 'scalar_result');
   }
   if (($method eq 'sorted' || $method eq 'reversed') && $current_expr =~ /^do\s*\{/s) {
    return undef unless @$arg_exprs == 0;
    return [
     'do { require LinkedSpec::BindingRuntime; LinkedSpec::BindingRuntime::array_transform('
      .$current_expr.', "<receiver>", "'.$method.'") }',
     'array',
    ];
   }
   if ($method =~ /^(?:split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)$/o) {
    return $finish_array_call->('__array_value_'.$method.'('.join(', ', ($current_expr, @$arg_exprs)).')', 'array');
   }
   return $finish_array_call->(
    $method.'('.join(', ', ($current_expr, @$arg_exprs)).')',
    $array_chain_return_family->($method),
   )
  };
  # Extraction and numeric producer links yield values for compatible helpers.
  # Preserve each helper's runtime domain and null behavior instead of
  # retaining the original receiver family.
  my $lower_synthetic_chain_expr;
  my $lower_tree_receiver_block_call;
  my $append_selected_value_chain_call;
  my $count_source_zero_fallback;
  my $key_count_source_zero_fallback;
  $append_selected_value_chain_call = sub {
   my ($current_expr, $call, $receiver_family, $rejection_flag) = @_;
   my $method = $call->{method} // '';
   my $source_args = $call->{args} || [];
   return undef unless ref($source_args) eq 'ARRAY';
   if ($guarded_result_logical_chain && $method =~ /\A(?:and|or|not)\z/o) {
    # Receiver shapes were checked before source effects. Reuse typed eager
    # evaluation here; the surrounding chain alone owns rejection state.
    my $expression = $lower_ast_logical_call_node->({
     kind => 'call', name => $method, source_method => $method,
     args => [{kind => 'raw_perl', source => $current_expr}, @$source_args],
     source_span => $call->{source_span},
    });
    return undef unless defined($expression) && length($expression);
    return [$expression, 'default_result'];
   }
   if (defined($rejection_flag) && $method eq 'with') {
    return undef unless $call->{receiver_trailing_block_arg} && @$source_args == 1;
    my $expression = $lower_ast_with_trailing_block_call_node->({
     kind => 'call', name => 'with', source_method => 'with',
     args => [{kind => 'raw_perl', source => $current_expr}, @$source_args],
     trailing_block_arg => 1, source_span => $call->{source_span},
    });
    return undef unless defined($expression) && length($expression);
    return [$expression, 'default_result'];
   }
   # Defaults and reductions may return either a scalar or a container.
   # Bind the result once, then guard consumers by its actual kind.
   if (($receiver_family // '') eq 'default_result') {
    if (_is_tree_traversal_receiver_method($method)) {
     return $lower_tree_receiver_block_call->($method, $current_expr, $call, 'default_result');
    }
    my $value_expr = '$__ls_selected_default';
    my $applied = $append_selected_value_chain_call->($value_expr, $call, 'selected', $rejection_flag);
    return undef unless ref($applied) eq 'ARRAY';
    my ($expression, $family) = @$applied;
    # Finish DSL lowering before enclosing helpers in host guards/do blocks.
    my $source_expr = $lower_synthetic_chain_expr->($current_expr);
    $expression = $lower_synthetic_chain_expr->($expression);
    return undef unless defined($source_expr) && defined($expression);
    my $array_method = _is_array_receiver_value_chain_method($method)
     && $method !~ /^(?:is_empty|is_nonempty|is_defined|is_undefined)$/o
     && !($method =~ /^(?:min|max)$/o && @$source_args);
    my $hash_method = defined(_hash_receiver_value_chain_return_family($method))
     && $method !~ /^(?:is_empty|is_nonempty|is_defined|is_undefined)$/o
     && !_is_tree_traversal_receiver_method($method);
    if ($method ne 'copy' && ($array_method || $hash_method)) {
     my $kind = $array_method ? 'ARRAY' : 'HASH';
     my $rejected = defined($rejection_flag)
      ? 'do { '.$rejection_flag.' = 1; undef }' : 'undef';
     my $kind_matches = "ref($value_expr) eq '$kind'";
     # A legitimate null presence source still evaluates its key. A retained
     # presence/copy chain carries a separate flag for earlier rejection.
     if ($ordinary_has_key_result_chain && $method eq 'has_key'
         && ($guarded_copy_chain
             || ($call == $calls->[0] && !_ordinary_free_has_key_result_source($receiver)))) {
      $kind_matches = "(!defined($value_expr) || $kind_matches)";
     }
     # A legitimate null membership source still evaluates its needle. A
     # retained copy chain carries separate state for an earlier rejection.
     if ($ordinary_contains_result_chain && $method eq 'contains'
         && ($guarded_copy_chain
             || ($call == $calls->[0] && !_ordinary_free_contains_result_source($receiver)))) {
      $kind_matches = "(!defined($value_expr) || $kind_matches)";
     }
     # A legitimate null index source still evaluates its needle. A retained
     # copy chain carries separate state for an earlier rejection.
     if ($ordinary_index_result_chain && $method eq 'index_of'
         && ($guarded_copy_chain
             || ($call == $calls->[0] && !_ordinary_free_index_result_source($receiver)))) {
      $kind_matches = "(!defined($value_expr) || $kind_matches)";
     }
     # Initial size sources keep their zero fallback. Later incompatible
     # consumers still set the rejection flag.
     if ((($count_source_zero_fallback && $method eq 'count')
          || ($key_count_source_zero_fallback && $method eq 'count_keys'))
         && $call == $calls->[0]) {
      $kind_matches = '1';
     }
     $expression = "$kind_matches ? ($expression) : $rejected";
    } elsif ($method ne 'copy' && $method ne 'coalesce_nonempty') {
     $family = 'scalar_result' if $family eq 'selected';
    }
    return ['do { my '.$value_expr.' = '.$source_expr.'; '.$expression.' }', $family];
   }
   # Reducers yield scalars. Keep array-only consumers invalid until an
   # explicit scalar-to-array bridge changes the result family.
   if (($receiver_family // '') eq 'scalar_result') {
    return ['undef', 'terminal']
     unless $method =~ /^(?:is_empty|is_nonempty|is_defined|is_undefined)$/o
      || _is_string_receiver_value_chain_method($method)
      || _is_number_receiver_value_chain_method($method);
    return ['undef', 'terminal'] if $method =~ /^(?:min|max)$/o && !@$source_args;
   }
   if ($method eq 'copy') {
    return undef if @$source_args;
    return ['copy('.$current_expr.')', 'default_result'];
   }
   # min/max without extra operands are array reducers; scalar forms take
   # another operand. Other array methods have an unambiguous helper shape.
   if (_is_array_receiver_value_chain_method($method)
     && !($method =~ /^(?:min|max)$/o && @$source_args)) {
    return $append_array_chain_call->($current_expr, $call);
   }
   my $args = $chain_arg_exprs->($source_args);
   return undef unless ref($args) eq 'ARRAY';
   my $hash_family = _hash_receiver_value_chain_return_family($method);
   if (defined($hash_family) && !_is_tree_traversal_receiver_method($method)) {
    # The compatibility key lowerer cannot interpret authored block values.
    # Finish this typed key before embedding it, even when an outer kind guard
    # will skip it at runtime; unreachable invalid host syntax still cannot compile.
    if ($method eq 'set_key' && @$source_args == 2
        && ($source_args->[0]{kind} // '') eq 'block_value') {
     my $key = $lower_ast_value_node->($source_args->[0], { bare_scalar_read => 1 });
     return undef unless defined($key) && length($key);
     $args->[0] = $key;
    }
    my $helper = $method eq 'flat_hash' ? 'copy' : $method;
    my $expression = $helper.'('.join(', ', ($current_expr, @$args)).')';
    return [$expression, $hash_family eq 'hash' ? 'selected' : $hash_family];
   }
   my $return_family = _string_receiver_value_chain_return_family($method);
   my $helper = $method;
   if (defined($return_family)) {
    return undef if $method =~ /^(?:trim|lowercase|uppercase|length)$/o && @$args;
    return undef if $method eq 'cat' && !@$args;
   } else {
    $return_family = _number_receiver_value_chain_return_family($method);
    return undef unless defined($return_family);
    $helper = _number_receiver_method_helper_name($method);
    return undef unless defined($helper) && length($helper);
    return undef unless defined($ast_value_only_call_method->($helper, 1 + @$args));
   }
   my $expression = $helper.'('.join(', ', ($current_expr, @$args)).')';
   if (($receiver_family // '') eq 'scalar_result') {
    $return_family = 'scalar_result'
     if $return_family eq 'string' || $return_family eq 'number' || $return_family eq 'selected';
   } else {
    $return_family = 'selected' if $return_family eq 'string' || $return_family eq 'number';
   }
   return [$expression, $return_family];
  };
  $lower_synthetic_chain_expr = sub {
   my ($current_expr) = @_;
   my $lowered = _lower_method_value_expr($current_expr, $deps);
   return $lowered if defined($lowered) && length($lowered);
   return $legacy_method_value_expr->($current_expr)
  };
  my $copy_starts_hash_receiver_chain = sub {
   my ($candidate_receiver, $candidate_calls) = @_;
   my $receiver_trimmed = $trim_action_ir_value->($candidate_receiver);
   return 0 unless defined($receiver_trimmed) && length($receiver_trimmed);
   return 1 if $receiver_trimmed =~ /^hash\s*\(/o;
   return 0 if $receiver_trimmed =~ /^array\s*\(/o;
   my $remembered_kind = $remembered_bare_symbol_kind->($receiver_trimmed);
   return 1 if defined($remembered_kind) && $remembered_kind eq 'hash';
   return 0 if defined($remembered_kind) && $remembered_kind eq 'array';
   if (ref($candidate_calls) eq 'ARRAY' && @$candidate_calls > 1) {
    my $next_method = $candidate_calls->[1]{method} // '';
    return 0 if $next_method =~ /^(?:is_empty|is_nonempty|is_defined|is_undefined)$/o;
    return 1 if defined(_hash_receiver_value_chain_return_family($next_method));
    return 0 if _is_array_receiver_value_chain_method($next_method);
   }
   return 0
  };
  my $tree_receiver_target_expr = sub {
   my ($candidate_expr, $candidate_calls, $call_idx) = @_;
   my $candidate_trimmed = $trim_action_ir_value->($candidate_expr);
   return $candidate_expr unless defined($candidate_trimmed) && length($candidate_trimmed);
   return $candidate_expr unless $candidate_trimmed =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o;
   my $name = $1;
   my $remembered_kind = $remembered_bare_symbol_kind->($candidate_trimmed);
   return 'array('.$name.')' if defined($remembered_kind) && $remembered_kind eq 'array';
   return 'hash('.$name.')' if defined($remembered_kind) && $remembered_kind eq 'hash';
   return $candidate_expr if defined($remembered_kind) && $remembered_kind eq 'scalar';
   my $next_method = (ref($candidate_calls) eq 'ARRAY' && defined($call_idx) && $call_idx + 1 < @$candidate_calls)
    ? ($candidate_calls->[$call_idx + 1]{method} // '')
    : '';
   return 'array('.$name.')' if _is_array_receiver_value_chain_method($next_method);
   return 'hash('.$name.')' if defined(_hash_receiver_value_chain_return_family($next_method));
   return 'hash('.$name.')'
  };

  my $tree_receiver_return_family = sub {
   my ($method, $target_expr, $candidate_calls, $call_idx) = @_;
   return 'default_result' if ($method // '') eq 'reduce_leaves';
   my $next_method = (ref($candidate_calls) eq 'ARRAY' && defined($call_idx) && $call_idx + 1 < @$candidate_calls)
    ? ($candidate_calls->[$call_idx + 1]{method} // '')
    : '';
   if (_is_tree_traversal_receiver_method($next_method)) {
    my $after_next_method = ($call_idx + 2 < @$candidate_calls) ? ($candidate_calls->[$call_idx + 2]{method} // '') : '';
    return 'array' if _is_array_receiver_value_chain_method($after_next_method);
    return 'hash' if defined(_hash_receiver_value_chain_return_family($after_next_method));
   }
   return 'array' if _is_array_receiver_value_chain_method($next_method);
   return 'hash' if defined(_hash_receiver_value_chain_return_family($next_method));
   return 'array' if $looks_like_array_value_expr->($target_expr);
   return 'hash' if $looks_like_hash_value_expr->($target_expr);
   return 'hash'
  };

  $lower_tree_receiver_block_call = sub {
   my ($method, $target_expr, $call, $return_family) = @_;
   return undef unless _is_tree_traversal_receiver_method($method);
   my $unsupported = sub {
    return [_actionir_ast_unsupported_helper_expr($method), 'terminal']
   };
   return $unsupported->() unless ref($call) eq 'HASH' && $call->{receiver_trailing_block_arg};
   my $args = $call->{args} || [];
   return $unsupported->() unless ref($args) eq 'ARRAY';
   my $expected_argc = $method eq 'reduce_leaves' ? 2 : 1;
   return $unsupported->() unless @$args == $expected_argc;
   my $block_node = $args->[-1];
   if (ref($block_node) eq 'HASH' && ($block_node->{kind} // '') eq 'codeblock_argument') {
    $block_node = {
     kind => 'block_value',
     block => $block_node->{body_ast},
     source => $block_node->{source_text},
     source_span => $block_node->{source_span},
    };
   }
   return $unsupported->()
    unless ref($block_node) eq 'HASH' && ($block_node->{kind} // '') eq 'block_value';
   my $block_expr = $lower_ast_block_value_node->($block_node);
   return $unsupported->() unless defined($block_expr) && length($block_expr);

   my $lowered_target = _lower_method_value_expr($target_expr, $deps);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
   return undef unless defined($lowered_target) && length($lowered_target);

   $return_family = 'default_result' if $method eq 'reduce_leaves';
   $return_family = 'hash' unless defined($return_family) && length($return_family);

   my $hash_leaf_bindings = 'my $value = $__ls_hash_tree_leaf_value; my @value = (defined($value) && ref($value) eq \'ARRAY\') ? @{$value} : (); my %value = (defined($value) && ref($value) eq \'HASH\') ? %{$value} : (); my $key = $__ls_hash_tree_leaf_key; my $path = [@{$__ls_hash_tree_leaf_path}]; my @path = @{$path}; my $depth = scalar(@{$__ls_hash_tree_leaf_path}); ';
   my $hash_leaf_block = 'do { '.$hash_leaf_bindings.$block_expr.' }';
   my $array_leaf_bindings = 'my $value = $__ls_array_tree_leaf_value; my @value = (defined($value) && ref($value) eq \'ARRAY\') ? @{$value} : (); my %value = (defined($value) && ref($value) eq \'HASH\') ? %{$value} : (); my $index = $__ls_array_tree_leaf_index; my $path = [@{$__ls_array_tree_leaf_path}]; my @path = @{$path}; my $depth = scalar(@{$__ls_array_tree_leaf_path}); ';
   my $array_leaf_block = 'do { '.$array_leaf_bindings.$block_expr.' }';
   if ($method eq 'walk_leaves') {
    my $hash_expr = 'do { my $__ls_hash_tree_source = $__ls_tree_source; my $__ls_hash_tree_walk; $__ls_hash_tree_walk = sub { my ($__ls_hash_tree_node, $__ls_hash_tree_path) = @_; foreach my $__ls_hash_tree_leaf_key (sort keys %{$__ls_hash_tree_node}) { my $__ls_hash_tree_leaf_value = $__ls_hash_tree_node->{$__ls_hash_tree_leaf_key}; my @__ls_hash_tree_next_path = (@{$__ls_hash_tree_path}, $__ls_hash_tree_leaf_key); if (defined($__ls_hash_tree_leaf_value) && ref($__ls_hash_tree_leaf_value) eq \'HASH\') { $__ls_hash_tree_walk->($__ls_hash_tree_leaf_value, \@__ls_hash_tree_next_path); } else { my $__ls_hash_tree_leaf_path = \@__ls_hash_tree_next_path; my $__ls_hash_tree_ignored = '.$hash_leaf_block.'; } } return undef }; $__ls_hash_tree_walk->($__ls_hash_tree_source, []); $__ls_hash_tree_source }';
    my $array_expr = 'do { my $__ls_array_tree_source = $__ls_tree_source; my $__ls_array_tree_walk; $__ls_array_tree_walk = sub { my ($__ls_array_tree_node, $__ls_array_tree_path) = @_; for (my $__ls_array_tree_leaf_index = 0; $__ls_array_tree_leaf_index < @{$__ls_array_tree_node}; ++$__ls_array_tree_leaf_index) { my $__ls_array_tree_leaf_value = $__ls_array_tree_node->[$__ls_array_tree_leaf_index]; my @__ls_array_tree_next_path = (@{$__ls_array_tree_path}, $__ls_array_tree_leaf_index); if (defined($__ls_array_tree_leaf_value) && ref($__ls_array_tree_leaf_value) eq \'ARRAY\') { $__ls_array_tree_walk->($__ls_array_tree_leaf_value, \@__ls_array_tree_next_path); } else { my $__ls_array_tree_leaf_path = \@__ls_array_tree_next_path; my $__ls_array_tree_ignored = '.$array_leaf_block.'; } } return undef }; $__ls_array_tree_walk->($__ls_array_tree_source, []); $__ls_array_tree_source }';
    my $expr = 'do { my $__ls_tree_source = '.$lowered_target.'; if (defined($__ls_tree_source) && ref($__ls_tree_source) eq \'HASH\') { '.$hash_expr.' } elsif (defined($__ls_tree_source) && ref($__ls_tree_source) eq \'ARRAY\') { '.$array_expr.' } else { undef } }';
    return [$expr, $return_family];
   }
   if ($method eq 'map_leaves') {
    my $hash_expr = 'do { my $__ls_hash_tree_source = $__ls_tree_source; my $__ls_hash_tree_map; $__ls_hash_tree_map = sub { my ($__ls_hash_tree_node, $__ls_hash_tree_path) = @_; my %__ls_hash_tree_out; foreach my $__ls_hash_tree_leaf_key (sort keys %{$__ls_hash_tree_node}) { my $__ls_hash_tree_leaf_value = $__ls_hash_tree_node->{$__ls_hash_tree_leaf_key}; my @__ls_hash_tree_next_path = (@{$__ls_hash_tree_path}, $__ls_hash_tree_leaf_key); if (defined($__ls_hash_tree_leaf_value) && ref($__ls_hash_tree_leaf_value) eq \'HASH\') { $__ls_hash_tree_out{$__ls_hash_tree_leaf_key} = $__ls_hash_tree_map->($__ls_hash_tree_leaf_value, \@__ls_hash_tree_next_path); } else { my $__ls_hash_tree_leaf_path = \@__ls_hash_tree_next_path; $__ls_hash_tree_out{$__ls_hash_tree_leaf_key} = '.$hash_leaf_block.'; } } return \%__ls_hash_tree_out }; $__ls_hash_tree_map->($__ls_hash_tree_source, []) }';
    my $array_expr = 'do { my $__ls_array_tree_source = $__ls_tree_source; my $__ls_array_tree_map; $__ls_array_tree_map = sub { my ($__ls_array_tree_node, $__ls_array_tree_path) = @_; my @__ls_array_tree_out; for (my $__ls_array_tree_leaf_index = 0; $__ls_array_tree_leaf_index < @{$__ls_array_tree_node}; ++$__ls_array_tree_leaf_index) { my $__ls_array_tree_leaf_value = $__ls_array_tree_node->[$__ls_array_tree_leaf_index]; my @__ls_array_tree_next_path = (@{$__ls_array_tree_path}, $__ls_array_tree_leaf_index); if (defined($__ls_array_tree_leaf_value) && ref($__ls_array_tree_leaf_value) eq \'ARRAY\') { push @__ls_array_tree_out, $__ls_array_tree_map->($__ls_array_tree_leaf_value, \@__ls_array_tree_next_path); } else { my $__ls_array_tree_leaf_path = \@__ls_array_tree_next_path; push @__ls_array_tree_out, '.$array_leaf_block.'; } } return \@__ls_array_tree_out }; $__ls_array_tree_map->($__ls_array_tree_source, []) }';
    my $expr = 'do { my $__ls_tree_source = '.$lowered_target.'; if (defined($__ls_tree_source) && ref($__ls_tree_source) eq \'HASH\') { '.$hash_expr.' } elsif (defined($__ls_tree_source) && ref($__ls_tree_source) eq \'ARRAY\') { '.$array_expr.' } else { undef } }';
    return [$expr, $return_family];
   }
   if ($method eq 'reduce_leaves') {
    my $initial_expr = $lower_ast_value_node->($args->[0], { bare_scalar_read => 1 });
    $initial_expr = $legacy_method_value_expr->($args->[0]{source})
     unless defined($initial_expr) && length($initial_expr);
    $initial_expr = $args->[0]{source}
     if !(defined($initial_expr) && length($initial_expr)) && defined($args->[0]{source});
    return $unsupported->() unless defined($initial_expr) && length($initial_expr);
    $initial_expr = '+'.$initial_expr if $initial_expr =~ /^\s*\{/s;
    my $hash_reduce_block = 'do { my $acc = $__ls_hash_tree_acc; my @acc = (defined($acc) && ref($acc) eq \'ARRAY\') ? @{$acc} : (); my %acc = (defined($acc) && ref($acc) eq \'HASH\') ? %{$acc} : (); '.$hash_leaf_bindings.$block_expr.' }';
    my $array_reduce_block = 'do { my $acc = $__ls_array_tree_acc; my @acc = (defined($acc) && ref($acc) eq \'ARRAY\') ? @{$acc} : (); my %acc = (defined($acc) && ref($acc) eq \'HASH\') ? %{$acc} : (); '.$array_leaf_bindings.$block_expr.' }';
    my $hash_expr = 'do { my $__ls_hash_tree_source = $__ls_tree_source; my $__ls_hash_tree_acc = '.$initial_expr.'; my $__ls_hash_tree_reduce; $__ls_hash_tree_reduce = sub { my ($__ls_hash_tree_node, $__ls_hash_tree_path) = @_; foreach my $__ls_hash_tree_leaf_key (sort keys %{$__ls_hash_tree_node}) { my $__ls_hash_tree_leaf_value = $__ls_hash_tree_node->{$__ls_hash_tree_leaf_key}; my @__ls_hash_tree_next_path = (@{$__ls_hash_tree_path}, $__ls_hash_tree_leaf_key); if (defined($__ls_hash_tree_leaf_value) && ref($__ls_hash_tree_leaf_value) eq \'HASH\') { $__ls_hash_tree_reduce->($__ls_hash_tree_leaf_value, \@__ls_hash_tree_next_path); } else { my $__ls_hash_tree_leaf_path = \@__ls_hash_tree_next_path; $__ls_hash_tree_acc = '.$hash_reduce_block.'; } } return undef }; $__ls_hash_tree_reduce->($__ls_hash_tree_source, []); $__ls_hash_tree_acc }';
    my $array_expr = 'do { my $__ls_array_tree_source = $__ls_tree_source; my $__ls_array_tree_acc = '.$initial_expr.'; my $__ls_array_tree_reduce; $__ls_array_tree_reduce = sub { my ($__ls_array_tree_node, $__ls_array_tree_path) = @_; for (my $__ls_array_tree_leaf_index = 0; $__ls_array_tree_leaf_index < @{$__ls_array_tree_node}; ++$__ls_array_tree_leaf_index) { my $__ls_array_tree_leaf_value = $__ls_array_tree_node->[$__ls_array_tree_leaf_index]; my @__ls_array_tree_next_path = (@{$__ls_array_tree_path}, $__ls_array_tree_leaf_index); if (defined($__ls_array_tree_leaf_value) && ref($__ls_array_tree_leaf_value) eq \'ARRAY\') { $__ls_array_tree_reduce->($__ls_array_tree_leaf_value, \@__ls_array_tree_next_path); } else { my $__ls_array_tree_leaf_path = \@__ls_array_tree_next_path; $__ls_array_tree_acc = '.$array_reduce_block.'; } } return undef }; $__ls_array_tree_reduce->($__ls_array_tree_source, []); $__ls_array_tree_acc }';
    my $expr = 'do { my $__ls_tree_source = '.$lowered_target.'; if (defined($__ls_tree_source) && ref($__ls_tree_source) eq \'HASH\') { '.$hash_expr.' } elsif (defined($__ls_tree_source) && ref($__ls_tree_source) eq \'ARRAY\') { '.$array_expr.' } else { undef } }';
    return [$expr, $return_family];
   }
   return undef
  };

  my $first_method = $calls->[0]{method} // '';
  my $first_args = $calls->[0]{args} || [];
  my $reduction_chain = grep { ($_->{method} // '') eq 'reduce_leaves' } @$calls;
  my $defined_default_chain = !$reduction_chain
   && (grep { ($_->{method} // '') eq 'coalesce' } @$calls);
  # Keep dedicated mutation/traversal routes on their existing dispatchers.
  my $scalar_string_chain = $first_method !~ /^(?:push_front|push_back|pop_front|pop_back)$/o
   && !(grep { _is_tree_traversal_receiver_method($_->{method} // '') } @$calls)
   && (grep { _is_scalar_string_receiver_value_chain_method($_->{method} // '') } @$calls);
  # Existing source ownership is distinct from later default/text routing.
  my $retained_result_source = $receiver_is_with_trailing_block
   || ($receiver->{kind} // '') eq 'value_access'
   || _ordinary_input_cursor_result_source($receiver)
   || _ordinary_explicit_push_result_source($receiver)
   || _ordinary_set_result_source($receiver)
   || _ordinary_free_default_result_source($receiver)
   || $constructor_result_source || $ordinary_copy_result_chain
   || $free_string_result_source
   || $free_numeric_result_source || $ordinary_number_receiver_prefix
   || $ordinary_lexical_result_chain || $ordinary_definedness_result_chain || $ordinary_emptiness_result_chain
   || $ordinary_has_key_result_chain || $ordinary_string_predicate_result_chain
   || $ordinary_contains_result_chain || $ordinary_index_result_chain
   || $ordinary_length_result_chain
   || (($receiver->{kind} // '') eq 'call' && ($receiver->{name} // '') eq 'copy');
  # An initial collection helper owns its source fallback/errors before its result
  # is guarded. Existing produced/selected/copy/size owners retain their kind guard.
  my $initial_hash_value_prefix = $ordinary_hash_value_result_chain
   && !_ordinary_hash_value_result_call($receiver, 0)
   && !$retained_result_source && !$logical_receiver && !$ordinary_hash_view_result_chain && !$ordinary_array_transform_result_chain && !$ordinary_array_pipeline_result_chain
   && !$ordinary_count_result_chain && !$ordinary_key_count_result_chain
   && _ordinary_hash_value_result_call($calls->[0], 1);
  my $initial_hash_view_prefix = $ordinary_hash_view_result_chain
   && !_ordinary_free_hash_view_result_source($receiver)
   && !$retained_result_source && !$logical_receiver && !$ordinary_hash_value_result_chain && !$ordinary_array_transform_result_chain && !$ordinary_array_pipeline_result_chain
   && !$ordinary_count_result_chain && !$ordinary_key_count_result_chain
   && ($calls->[0]{method} // '') =~ /\A(?:sorted_keys|sorted_values)\z/o
   && ref($calls->[0]{args}) eq 'ARRAY' && !@{$calls->[0]{args}};
  my $initial_array_transform_prefix = $ordinary_array_transform_result_chain
   && !_ordinary_array_transform_result_call($receiver, 0)
   && !$retained_result_source && !$logical_receiver
   && !$ordinary_hash_view_result_chain && !$ordinary_hash_value_result_chain
   && !$ordinary_count_result_chain && !$ordinary_key_count_result_chain
   && !$ordinary_array_pipeline_result_chain
   && _ordinary_array_transform_result_call($calls->[0], 1);
  my $initial_array_pipeline_prefix = $ordinary_array_pipeline_result_chain
   && !_ordinary_array_pipeline_result_call($receiver, 0)
   && !$retained_result_source && !$logical_receiver
   && !$ordinary_hash_view_result_chain && !$ordinary_hash_value_result_chain && !$ordinary_array_transform_result_chain
   && !$ordinary_count_result_chain && !$ordinary_key_count_result_chain
   && _ordinary_array_pipeline_result_call($calls->[0], 1);
  my $initial_collection_prefix = $initial_hash_view_prefix || $initial_hash_value_prefix
   || $initial_array_transform_prefix || $initial_array_pipeline_prefix;
  $retained_result_source ||= $ordinary_hash_view_result_chain || $ordinary_hash_value_result_chain || $ordinary_array_transform_result_chain || $ordinary_array_pipeline_result_chain;
  my $emitted_result_chain = $defined_default_chain || $scalar_string_chain || $retained_result_source;
  $key_count_source_zero_fallback = $ordinary_key_count_result_chain && !$retained_result_source
   && !_ordinary_free_count_result_source($receiver)
   && !_ordinary_free_key_count_result_source($receiver);
  # CountKeys results own their Number before Count's initial-source permission.
  $emitted_result_chain ||= $ordinary_key_count_result_chain;
  # New Count receiver sources keep the legacy non-array zero fallback.
  # Existing emitted-result owners, including Length, retain their own kind guards.
  $count_source_zero_fallback = $ordinary_count_result_chain && !$emitted_result_chain
   && !_ordinary_free_count_result_source($receiver);
  $emitted_result_chain ||= $ordinary_count_result_chain;
  if ($logical_receiver || $emitted_result_chain) {
   # Keep prepared callable-index receivers through guarded value methods.
   # Count also retains its existing raw receiver compatibility path.
   my $current_expr;
   if ($initial_collection_prefix) {
    # Lower exactly the first receiver step through its original producer.
    # Its terminal fragment cannot readmit this result-guard prefix recursively.
    $current_expr = $lower_ast_fluent_chain_node->({
     kind => 'fluent_chain', receiver => $receiver, calls => [$calls->[0]],
     source_span => $node->{source_span},
    });
   } else {
    $current_expr = $logical_receiver
     ? $lower_ast_logical_call_node->($receiver)
     : (($receiver->{kind} // '') eq 'raw_perl' && ($ordinary_count_result_chain || $prepared_callable_index_receiver)
       ? $receiver_expr
       : $lower_ast_value_node->($receiver, { bare_scalar_read => 1 }));
   }
   return undef unless defined($current_expr) && length($current_expr);
   # Keep an already lowered Hash literal inside the emitted-host bridge.
   # Its fat arrows are host syntax, not retired authored Hash syntax.
   $current_expr = 'do { my $__ls_scalar_source = '.$current_expr.'; $__ls_scalar_source }'
    if $emitted_result_chain && !$logical_receiver;
   my $current_family = $logical_receiver ? 'scalar_result' : 'default_result';
   # A rejected consumer must not become an ordinary null input to a later
   # immediate with. Keep valid null selections and empty containers distinct.
   my $rejection_flag = ($guarded_result_with_chain || $guarded_copy_chain || $guarded_result_logical_chain)
    ? '$__ls_free_default_rejected' : undef;
   my @guarded_steps;
   if (defined($rejection_flag)) {
    push @guarded_steps, 'my '.$rejection_flag.' = 0',
     'my $__ls_free_default_value = '.$current_expr;
    $current_expr = '$__ls_free_default_value';
   }
   foreach my $call (@$calls) {
    next if $initial_collection_prefix && $call == $calls->[0];
    # Retained result sources and scalar prefixes may cross kinds at any link.
    # Reuse actual-kind dispatch after intermediate results as well as at the source.
    $current_family = 'default_result'
     if $constructor_result_source || $ordinary_copy_result_chain || $ordinary_hash_view_result_chain || $ordinary_hash_value_result_chain || $ordinary_array_transform_result_chain || $ordinary_array_pipeline_result_chain
      || $free_string_result_source || $ordinary_string_receiver_prefix
      || $free_numeric_result_source || $ordinary_number_receiver_prefix
      || $ordinary_logical_result_source || $ordinary_lexical_result_chain
      || $ordinary_definedness_result_chain || $ordinary_emptiness_result_chain
      || $ordinary_has_key_result_chain || $ordinary_string_predicate_result_chain
      || $ordinary_contains_result_chain || $ordinary_index_result_chain || $ordinary_count_result_chain || $ordinary_length_result_chain || $ordinary_key_count_result_chain;
    my $source_expr = $current_expr;
    my $applied = $current_family eq 'array'
      && !(defined($rejection_flag) && ($call->{method} // '') eq 'with')
     ? $append_array_chain_call->($current_expr, $call)
     : $append_selected_value_chain_call->($current_expr, $call, $current_family, $rejection_flag);
    return undef unless ref($applied) eq 'ARRAY';
    ($current_expr, $current_family) = @$applied;
    if ($current_family eq 'terminal') {
     return 'do { '.join('; ', @guarded_steps).'; undef }' if defined($rejection_flag);
     return 'do { my $__ls_rejected_result = '.$source_expr.'; undef }';
    }
    # These sources are emitted host values. Finish each composed helper
    # through its existing bridge before another link consumes that result.
    $current_expr = $legacy_method_value_expr->($current_expr);
    return undef unless defined($current_expr) && length($current_expr);
    if (defined($rejection_flag)) {
     push @guarded_steps, '$__ls_free_default_value = '.$rejection_flag.' ? undef : ('.$current_expr.')';
     $current_expr = '$__ls_free_default_value';
    }
   }
   return 'do { '.join('; ', @guarded_steps).'; '.$current_expr.' }' if defined($rejection_flag);
   return $current_expr;
  }

  if ($first_method eq 'copy' && @$calls == 1
   && ref($first_args) eq 'ARRAY' && @$first_args == 0
   && ($receiver->{kind} // '') eq 'variable'
   && (($bare_symbol_kind->($receiver->{name}) // '') eq 'scalar')) {
   # Scalar bindings can hold either container family. Reuse function-form
   # copy's runtime dispatch before selecting an array or hash receiver chain.
   return $lower_ast_aggregate_call_node->({
    kind => 'call', name => 'copy', args => [$receiver],
    source_span => $node->{source_span},
   });
  }
  if (_is_tree_traversal_receiver_method($first_method)) {
   _trace_method_decision(
    phase => 'lower_ast_fluent_chain_node',
    label => 'fluent_chain',
    decision => 'ast_tree_receiver_block_chain',
    taken => 1,
    context => { first_method => $first_method, steps => scalar(@$calls) },
   );
   my $current_expr = $tree_receiver_target_expr->($receiver_expr, $calls, 0);
   # The first step consumes the tree; its result family applies afterward.
   my $current_family = 'tree_source';
   for (my $idx = 0; $idx < @$calls; ++$idx) {
    my $call = $calls->[$idx];
    my $method = $call->{method} // '';
    if ($current_family eq 'selected' || $current_family eq 'scalar_result' || $current_family eq 'default_result') {
     my $source_expr = $current_expr;
     my $applied = $append_selected_value_chain_call->($current_expr, $call, $current_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     if ($current_family eq 'terminal') {
      $source_expr = $lower_synthetic_chain_expr->($source_expr);
      return undef unless defined($source_expr) && length($source_expr);
      return 'do { my $__ls_rejected_result = '.$source_expr.'; undef }';
     }
     next;
    }
    my $is_last = ($idx == $#$calls) ? 1 : 0;
    return 'undef' if $current_family eq 'terminal' && !$is_last;

    if (_is_tree_traversal_receiver_method($method)) {
     my $return_family = $tree_receiver_return_family->($method, $current_expr, $calls, $idx);
     my $applied = $lower_tree_receiver_block_call->($method, $current_expr, $call, $return_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     next;
    }

    my $arg_exprs = $chain_arg_exprs->($call->{args} || []);
    return undef unless ref($arg_exprs) eq 'ARRAY';
    if ($current_family eq 'hash') {
     my $return_family = _hash_receiver_value_chain_return_family($method);
     return undef unless defined($return_family);
	     if ($method eq 'copy') {
      return undef unless @$arg_exprs == 0;
      $current_expr = 'copy('.$current_expr.')';
     } elsif ($method eq 'flat_hash') {
      return undef unless @$arg_exprs == 0;
      $current_expr = 'copy('.$current_expr.')';
     } else {
      $current_expr = $method.'('.join(', ', ($current_expr, @$arg_exprs)).')';
     }
     return undef if $return_family eq 'terminal' && !$is_last;
     $current_family = $return_family;
     next;
    }
    if ($current_family eq 'array') {
     my $applied = $append_array_chain_call->($current_expr, $call);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     return 'undef' if $current_family eq 'terminal' && !$is_last;
     next;
    }
    return undef;
   }
   return $lower_synthetic_chain_expr->($current_expr)
  }

  if ($first_method =~ /^(?:push_front|push_back|pop_front|pop_back)$/o) {
   _trace_method_decision(
    phase => 'lower_ast_fluent_chain_node',
    label => 'fluent_chain',
    decision => 'ast_array_end_mutation_value_chain',
    taken => 1,
    context => { first_method => $first_method, steps => scalar(@$calls) },
   );

   # Array-end mutation is meaningful only for a named typed binding: the
   # result is both assigned back to that binding and returned as the value of
   # the expression. Do not silently invent mutation semantics for a literal,
   # helper result, or other temporary receiver.
   return _actionir_ast_unsupported_helper_expr($first_method)
    unless ($receiver->{kind} // '') eq 'variable';
   my $target = $receiver->{name};
   return _actionir_ast_unsupported_helper_expr($first_method)
    unless defined($target) && $target =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;

   my $first_args = $calls->[0]{args} || [];
   return _actionir_ast_unsupported_helper_expr($first_method)
    unless ref($first_args) eq 'ARRAY';
   my $mutation_expr;
   if ($first_method =~ /^push_/o) {
    return _actionir_ast_unsupported_helper_expr($first_method) unless @$first_args == 1;
    my $value_source = _actionir_ast_value_source_expr($first_args->[0]);
    return _actionir_ast_unsupported_helper_expr($first_method)
     unless defined($value_source) && length($value_source);
    my $value_expr = _lower_mutation_slot_value_expr($value_source, $deps);
    return _actionir_ast_unsupported_helper_expr($first_method)
     unless defined($value_expr) && length($value_expr);
    $mutation_expr = _uniform_binding_array_end_expr($target, $first_method, $value_expr);
   } else {
    return _actionir_ast_unsupported_helper_expr($first_method) unless @$first_args == 0;
    $mutation_expr = _uniform_binding_array_end_expr($target, $first_method, undef);
   }
   return undef unless defined($mutation_expr) && length($mutation_expr);
   $mutation_expr = _receiver_write_guarded_expr(
    $target,
    $first_method,
    $receiver->{source_span},
    $deps,
    $mutation_expr,
   );
   return undef unless defined($mutation_expr) && length($mutation_expr);

   my $current_expr = $mutation_expr;
   my $current_family = 'array';
   for (my $idx = 1; $idx < @$calls; ++$idx) {
    my $call = $calls->[$idx];
    my $method = $call->{method} // '';
    if ($current_family eq 'selected' || $current_family eq 'scalar_result' || $current_family eq 'default_result') {
     my $applied = $append_selected_value_chain_call->($current_expr, $call, $current_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
     next;
    }
    if (_is_tree_traversal_receiver_method($method)) {
     my $return_family = $tree_receiver_return_family->($method, $current_expr, $calls, $idx);
     my $applied = $lower_tree_receiver_block_call->($method, $current_expr, $call, $return_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
    } else {
     my $applied = $append_array_chain_call->($current_expr, $call);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
    }
    return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
   }
   return $lower_synthetic_chain_expr->($current_expr)
  }

  if (_is_hash_receiver_value_chain_method($first_method)
   && $first_method !~ /^(?:is_empty|is_nonempty|is_defined|is_undefined)$/o
   && ($first_method ne 'copy' || $copy_starts_hash_receiver_chain->($receiver_expr, $calls))) {
   _trace_method_decision(
    phase => 'lower_ast_fluent_chain_node',
    label => 'fluent_chain',
    decision => 'ast_hash_receiver_chain',
    taken => 1,
    context => { first_method => $first_method, steps => scalar(@$calls) },
   );
   my $current_expr = $receiver_expr;
   if (($receiver->{kind} // '') eq 'variable'
    && $current_expr =~ /^[A-Za-z_][A-Za-z0-9_]*$/o) {
    my $receiver_kind = $remembered_bare_symbol_kind->($current_expr);
    $current_expr = 'hash('.$current_expr.')'
     unless _is_tree_traversal_receiver_method($first_method) && (($receiver_kind // '') eq 'scalar');
   }
   my $current_family = 'hash';
   for (my $idx = 0; $idx < @$calls; ++$idx) {
    my $call = $calls->[$idx];
    my $method = $call->{method} // '';
    if ($current_family eq 'selected' || $current_family eq 'scalar_result' || $current_family eq 'default_result') {
     my $applied = $append_selected_value_chain_call->($current_expr, $call, $current_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
     next;
    }
    my $arg_exprs = $chain_arg_exprs->($call->{args} || []);
    return undef unless ref($arg_exprs) eq 'ARRAY';
    my $is_last = ($idx == $#$calls) ? 1 : 0;

    if ($current_family eq 'hash') {
     my $return_family = _hash_receiver_value_chain_return_family($method);
     return undef unless defined($return_family);

     if (_is_tree_traversal_receiver_method($method)) {
      my $tree_return_family = $tree_receiver_return_family->($method, $current_expr, $calls, $idx);
      my $applied = $lower_tree_receiver_block_call->($method, $current_expr, $call, $tree_return_family);
      return undef unless ref($applied) eq 'ARRAY';
      ($current_expr, $current_family) = @$applied;
	     } elsif ($method eq 'copy') {
      return undef unless @$arg_exprs == 0;
      $current_expr = 'copy('.$current_expr.')';
     } elsif ($method eq 'flat_hash') {
      return undef unless @$arg_exprs == 0;
      $current_expr = 'copy('.$current_expr.')';
     } else {
      $current_expr = $method.'('.join(', ', ($current_expr, @$arg_exprs)).')';
     }

     return undef if $current_family eq 'terminal' && !$is_last;
     $current_family = $return_family unless _is_tree_traversal_receiver_method($method);
     next;
    }

    if ($current_family eq 'array') {
     my $applied = $append_array_chain_call->($current_expr, $call);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     next;
    }

    return undef;
   }
   return $lower_synthetic_chain_expr->($current_expr)
  }

  if (_is_string_receiver_value_chain_method($first_method)
   && $first_method !~ /^(?:is_defined|is_undefined)$/o) {
   _trace_method_decision(
    phase => 'lower_ast_fluent_chain_node',
    label => 'fluent_chain',
    decision => 'ast_string_receiver_chain',
    taken => 1,
    context => { first_method => $first_method, steps => scalar(@$calls) },
   );
   my $current_expr = $receiver_expr;
   my $current_family = 'string';
   for (my $idx = 0; $idx < @$calls; ++$idx) {
    my $call = $calls->[$idx];
    my $method = $call->{method} // '';
    if ($current_family eq 'selected' || $current_family eq 'scalar_result' || $current_family eq 'default_result') {
     my $applied = $append_selected_value_chain_call->($current_expr, $call, $current_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
     next;
    }
    my $arg_exprs = $chain_arg_exprs->($call->{args} || []);
    return undef unless ref($arg_exprs) eq 'ARRAY';
    my $is_last = ($idx == $#$calls) ? 1 : 0;

    if ($current_family eq 'string') {
     if (_is_number_receiver_value_chain_method($method)) {
      my $applied = $append_selected_value_chain_call->($current_expr, $call, 'scalar_result');
      return undef unless ref($applied) eq 'ARRAY';
      ($current_expr, $current_family) = @$applied;
      next;
     }
     my $return_family = _string_receiver_value_chain_return_family($method);
     return undef unless defined($return_family);

     if ($method =~ /^(?:trim|lowercase|uppercase|length)$/o) {
      return undef unless @$arg_exprs == 0;
      $current_expr = $method.'('.$current_expr.')';
     } elsif ($method eq 'cat') {
      return undef unless @$arg_exprs >= 1;
      $current_expr = 'cat('.join(', ', ($current_expr, @$arg_exprs)).')';
     } else {
      $current_expr = $method.'('.join(', ', ($current_expr, @$arg_exprs)).')';
     }

     return 'undef' if $return_family eq 'terminal' && !$is_last;
     $current_family = $return_family;
     next;
    }

    if ($current_family eq 'array') {
     my $applied = $append_array_chain_call->($current_expr, $call);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     next;
    }

    return 'undef' if $current_family eq 'terminal';
    return undef;
   }
   return $lower_synthetic_chain_expr->($current_expr)
  }

  # Zero-extra min/max are array reducers; scalar overloads need an operand.
  if (_is_number_receiver_value_chain_method($first_method)
   && !(($first_method eq 'min' || $first_method eq 'max') && !@$first_args)) {
   _trace_method_decision(
    phase => 'lower_ast_fluent_chain_node',
    label => 'fluent_chain',
    decision => 'ast_number_receiver_chain',
    taken => 1,
    context => { first_method => $first_method, steps => scalar(@$calls) },
   );
	  my $current_expr = $receiver_expr;
   my $current_family = 'number';
   for (my $idx = 0; $idx < @$calls; ++$idx) {
    my $call = $calls->[$idx];
    my $method = $call->{method} // '';
    if ($current_family eq 'selected' || $current_family eq 'scalar_result' || $current_family eq 'default_result') {
     my $applied = $append_selected_value_chain_call->($current_expr, $call, $current_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
     next;
    }
    if ($current_family eq 'array') {
     my $applied = $append_array_chain_call->($current_expr, $call);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     next;
    }
    my $arg_exprs = $chain_arg_exprs->($call->{args} || []);
    return undef unless ref($arg_exprs) eq 'ARRAY';
    my $is_last = ($idx == $#$calls) ? 1 : 0;

    return 'undef' if $current_family eq 'terminal';
    return undef unless $current_family eq 'number';

    if ($method =~ /^(?:is_defined|is_undefined)$/o) {
     my $applied = $append_selected_value_chain_call->($current_expr, $call, 'scalar_result');
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     next;
    }

    my $return_family = _number_receiver_value_chain_return_family($method);
    return undef unless defined($return_family);
    my $helper = _number_receiver_method_helper_name($method);
    return undef unless defined($helper) && length($helper);

    if ($method =~ /^(?:abs|floor|ceil|round)$/o) {
     return undef unless @$arg_exprs == 0;
    } elsif ($method =~ /^(?:sub|div|mod|eq|ne|gt|ge|lt|le)$/o) {
     return undef unless @$arg_exprs == 1;
    } elsif ($method eq 'clamp') {
     return undef unless @$arg_exprs == 2;
    } elsif ($method =~ /^(?:add|mul|min|max)$/o) {
     return undef unless @$arg_exprs >= 1;
    } else {
     return undef;
    }

    $current_expr = $helper.'('.join(', ', ($current_expr, @$arg_exprs)).')';
    return 'undef' if $return_family eq 'terminal' && !$is_last;
    $current_family = $return_family;
   }
   return $lower_synthetic_chain_expr->($current_expr)
  }

  if (_is_array_receiver_value_chain_method($first_method)) {
   _trace_method_decision(
    phase => 'lower_ast_fluent_chain_node',
    label => 'fluent_chain',
    decision => 'ast_array_receiver_chain',
    taken => 1,
   context => { first_method => $first_method, steps => scalar(@$calls) },
  );
  my $generic_predicate = $first_method =~ /^(?:is_empty|is_nonempty|is_defined|is_undefined)$/o
   || ($first_method eq 'copy' && @$calls > 1
       && ($calls->[1]{method} // '') =~ /^(?:is_empty|is_nonempty|is_defined|is_undefined)$/o);
  return undef if !$generic_predicate && defined($receiver_expr) && $receiver_expr =~ /^hash\s*\(/o;
  my $current_expr = $receiver_expr;
  $current_expr = 'array('.$current_expr.')'
   if !$generic_predicate && ($receiver->{kind} // '') eq 'variable'
   && $current_expr =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
  my $current_family = 'array';
   for (my $idx = 0; $idx < @$calls; ++$idx) {
    return 'undef' if $current_family eq 'terminal';
    my $call = $calls->[$idx];
    my $method = $call->{method} // '';
    if ($current_family eq 'selected' || $current_family eq 'scalar_result' || $current_family eq 'default_result') {
     my $applied = $append_selected_value_chain_call->($current_expr, $call, $current_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
     next;
    }
    if (_is_tree_traversal_receiver_method($method)) {
     my $return_family = $tree_receiver_return_family->($method, $current_expr, $calls, $idx);
     my $applied = $lower_tree_receiver_block_call->($method, $current_expr, $call, $return_family);
     return undef unless ref($applied) eq 'ARRAY';
     ($current_expr, $current_family) = @$applied;
     return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
     next;
    }
    my $applied = $append_array_chain_call->($current_expr, $call);
    return undef unless ref($applied) eq 'ARRAY';
    ($current_expr, $current_family) = @$applied;
    return 'undef' if $current_family eq 'terminal' && $idx != $#$calls;
   }
   return $lower_synthetic_chain_expr->($current_expr) if $generic_predicate;
   # This composition can already contain emitted callback expressions.
   # Consume it through the existing compatibility bridge without parsing
   # host temporaries as new DSL expressions.
   return $legacy_method_value_expr->($current_expr)
  }

  return undef
 };

 $lower_ast_receiver_mutation_chain_node = sub {
  my ($node) = @_;
  return undef unless ref($node) eq 'HASH'
   && ($node->{kind} // '') eq 'receiver_mutation_chain';
  my $receiver = $node->{receiver};
  my $mutation = $node->{mutation};
  return undef unless ref($receiver) eq 'HASH'
   && ($receiver->{kind} // '') eq 'binding_reference'
   && ref($mutation) eq 'HASH'
   && ($mutation->{kind} // '') eq 'receiver_mutation_call'
   && ($mutation->{method} // '') eq 'map_leaves'
   && ($mutation->{source_method} // '') eq 'map_leaves!';
  my $target = $receiver->{name};
  return undef unless defined($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
  my $callback = $mutation->{callback};
  return undef unless ref($callback) eq 'HASH'
   && ($callback->{kind} // '') eq 'block_value'
   && ref($callback->{body}) eq 'HASH'
   && ($callback->{body}{kind} // '') eq 'action_block';
  my $callback_node = {
   kind => 'block_value',
   block => $callback->{body},
   source => $callback->{source},
   source_span => $callback->{source_span},
   map_leaves_callback => 1,
  };
  my $callback_expr = $lower_ast_block_value_node->($callback_node);
  return undef unless defined($callback_expr) && length($callback_expr);

  my $receiver_span_expr = _actionir_ast_typed_span_expr($receiver->{source_span}, $deps);
  return undef unless defined($receiver_span_expr) && length($receiver_span_expr);
  my $identifier = _actionir_ast_quote_string_source($target, '"');
  my $callback_sub = 'sub { '
   .'my ($__ls_map_value, $__ls_map_selector, $__ls_map_path, $__ls_map_depth, $__ls_map_root_kind) = @_; '
   .'my $value = $__ls_map_value; '
   .'my @value = (defined($value) && ref($value) eq \'ARRAY\') ? @{$value} : (); '
   .'my %value = (defined($value) && ref($value) eq \'HASH\') ? %{$value} : (); '
   .'my $path = [@{$__ls_map_path}]; my @path = @{$path}; '
   .'my $depth = $__ls_map_depth; '
   .'my $key = $__ls_map_root_kind eq \'harray\' ? $__ls_map_selector : undef; '
   .'my $index = $__ls_map_root_kind eq \'array\' ? $__ls_map_selector : undef; '
   .$callback_expr.' }';
  my $current_expr = 'do { require LinkedSpec::BindingRuntime; '
   .'my $__ls_map_result = LinkedSpec::BindingRuntime::map_leaves_mutation('
   .'\$'.$target.', (defined($'.$target.') || $__ls_binding_presence{'.$identifier.'}) ? 1 : 0, '
   .$identifier.', '.$receiver_span_expr.', '.$callback_sub.'); '
   .'$__ls_binding_presence{'.$identifier.'} = 1; $__ls_map_result }';

  foreach my $continuation (@{$node->{continuation} || []}) {
   return undef unless ref($continuation) eq 'HASH'
    && ($continuation->{kind} // '') eq 'fluent_call'
    && defined($continuation->{source})
    && length($continuation->{source});
   my $base_start = ref($continuation->{source_span}) eq 'HASH'
    ? $continuation->{source_span}{start} - 2
    : 0;
   LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST');
   my $parsed = LinkedSpec::ActionIR::AST::parse_action_expr(
    'x.'.$continuation->{source},
    { base_start => $base_start, deps => $deps || {} },
   );
   return undef unless ref($parsed) eq 'HASH'
    && ($parsed->{kind} // '') eq 'fluent_chain'
    && ref($parsed->{calls}) eq 'ARRAY'
    && @{$parsed->{calls}} == 1;
   my $call = $parsed->{calls}[0];
   if (($call->{method} // '') eq 'with' && $call->{receiver_trailing_block_arg}) {
    my $args = $call->{args} || [];
    return undef unless ref($args) eq 'ARRAY' && @$args == 1;
    my $with_node = {
     kind => 'call',
     name => 'with',
     source_method => 'with',
     source => $continuation->{source},
     source_span => $continuation->{source_span},
     args => [
      { kind => 'raw_perl', source => '('.$current_expr.')' },
      $args->[0],
     ],
     trailing_block_arg => 1,
    };
    my $with_expr = $lower_ast_with_trailing_block_call_node->($with_node);
    return undef unless defined($with_expr) && length($with_expr);
    $current_expr = $with_expr;
    next;
   }
   my $chain = {
    kind => 'fluent_chain',
    receiver => { kind => 'raw_perl', source => '('.$current_expr.')' },
    calls => [$call],
   };
   my $continued = $lower_ast_fluent_chain_node->($chain);
   return undef unless defined($continued) && length($continued);
   $current_expr = $continued;
  }
  return $current_expr
 };

 # Keep recursive lowering callbacks alive for this invocation. Weak links
 # break their cycles so returns and exceptions release the captured state.
 my @recursive_slots = (
  \$ast_expr_source_node, \$lower_ast_value_node,
  \$lower_ast_fluent_chain_node, \$lower_ast_value_only_call_node,
  \$looks_like_array_value_expr, \$looks_like_hash_value_expr,
  \$block_exit_looks_array_like, \$lower_shape_member_expr,
 );
 my @recursive_callbacks = map { $$_ } @recursive_slots;
 require Scalar::Util;
 Scalar::Util::weaken($$_) for @recursive_slots;

 return undef unless defined $expr;
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 my $compat_bridge = ref($deps) eq 'HASH' && $deps->{__actionir_ast_value_lowering_compat_bridge};
 # New name representations belong to statement writers only. Preserve the
 # original bare-word route, but do not retain raw new-form calls as data.
 my $writer_method = _named_mark_write_statement_method($trimmed);
 if (defined($writer_method)) {
  return _actionir_ast_unsupported_helper_expr($writer_method)
   if _parser_state_helper_is_forbidden_in_function($writer_method, $deps);
  my $writer_call = $parse_method_function_expr->($trimmed);
  my $arity = LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_named_mark_write_statement_arity', $writer_method);
  return _actionir_ast_unsupported_helper_expr($writer_method)
   unless $writer_call && @{$writer_call->{args} || []} == $arity
    && !grep { !/\A\s*\w+\s*\z/o } @{$writer_call->{args}};
 }
 # Resolve this governed argument role before generic AST fallback can retain a
 # raw call or reinterpret a nested control expression as a host return.
 state $named_mark_value_methods = LinkedSpec::OwnerDispatch::dispatch_owner_call(
  __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_named_mark_value_method_re');
 if ($trimmed =~ /\A(?:$named_mark_value_methods)\s*\(/o) {
  my $named_mark_call = $parse_method_function_expr->($trimmed);
  # The zero-argument anonymous overload keeps its existing owner and effects.
  return _lower_named_mark_value_call($named_mark_call, $deps)
   if $named_mark_call && !($named_mark_call->{method} eq 'capture_take'
    && !@{$named_mark_call->{args} || []});
 }
 # Preserve typed grouped assignments and numeric calls in the compatibility
 # path. Parenthesizing a binding before its selector is outside reader syntax.
 my $ast_node = ref($provided_ast) eq 'HASH' ? $provided_ast
  : (!$compat_bridge || $trimmed =~ /\A\(/) ? _parse_method_value_ast_expr($trimmed, $deps) : undef;
 my $grouped_value = _ordinary_grouped_value_node($ast_node, $deps);
 my $grouped_access_error = _ordinary_grouped_binding_access_error_expr($ast_node);
 return $grouped_access_error if defined $grouped_access_error;
 unless ($compat_bridge && !$grouped_value) {
  if (ref($ast_node) eq 'HASH') {
   $ast_node = $grouped_value || $ast_node;
   my $ast_kind = $ast_node->{kind} // '';
   if ($ast_kind ne 'raw_perl') {
    my $ast_lowered = $lower_ast_value_node->($ast_node);
    if (defined($ast_lowered) && length($ast_lowered)) {
     _trace_method_decision(
      phase => 'lower_method_value_expr',
      label => 'expr',
      decision => 'ast_value_lowered',
      taken => 1,
      context => { ast_kind => $ast_kind },
     );
     return $ast_lowered;
    }
    my $unknown = _actionir_ast_first_unknown_value_call_name($ast_node, $deps);
    my $unknown_expr = _actionir_ast_unsupported_helper_expr($unknown);
    if (defined($unknown_expr) && length($unknown_expr)) {
     _trace_method_decision(
      phase => 'lower_method_value_expr',
      label => 'expr',
      decision => 'ast_unknown_helper',
      taken => 1,
      context => { ast_kind => $ast_kind, method => $unknown },
     );
     return $unknown_expr;
    }
   } else {
    _trace_method_decision(
     phase => 'lower_method_value_expr',
     label => 'expr',
     decision => 'ast_raw_perl_fallback',
     taken => 1,
     context => { ast_kind => $ast_kind },
    );
   }
  }
 } else {
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'ast_compat_bridge_bypass',
   taken => 1,
   context => {},
  );
 }
 my $literal = $lower_primitive_literal_expr->($trimmed);
 if (defined($literal)) {
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'primitive_literal',
   taken => 1,
   context => {},
  );
  return $literal;
 }
 my $hash_receiver_chain = _normalize_hash_receiver_value_chain_expr($trimmed, $deps);
 if (defined($hash_receiver_chain) && length($hash_receiver_chain) && $hash_receiver_chain ne $trimmed) {
  my $lowered_chain = _lower_method_value_expr($hash_receiver_chain, $deps);
  if (defined($lowered_chain) && length($lowered_chain)) {
   _trace_method_decision(
    phase => 'lower_method_value_expr',
    label => 'expr',
    decision => 'hash_receiver_chain_lowered',
    taken => 1,
    context => {},
   );
   return $lowered_chain;
  }
 }
 my $string_receiver_chain = _normalize_string_receiver_value_chain_expr($trimmed, $deps);
 if (defined($string_receiver_chain) && length($string_receiver_chain) && $string_receiver_chain ne $trimmed) {
  my $lowered_chain = _lower_method_value_expr($string_receiver_chain, $deps);
  if (defined($lowered_chain) && length($lowered_chain)) {
   _trace_method_decision(
    phase => 'lower_method_value_expr',
    label => 'expr',
    decision => 'string_receiver_chain_lowered',
    taken => 1,
    context => {},
   );
   return $lowered_chain;
  }
 }
 my $number_receiver_chain = _normalize_number_receiver_value_chain_expr($trimmed, $deps);
 if (defined($number_receiver_chain) && length($number_receiver_chain) && $number_receiver_chain ne $trimmed) {
  my $lowered_chain = _lower_method_value_expr($number_receiver_chain, $deps);
  if (defined($lowered_chain) && length($lowered_chain)) {
   _trace_method_decision(
    phase => 'lower_method_value_expr',
    label => 'expr',
    decision => 'number_receiver_chain_lowered',
    taken => 1,
    context => {},
   );
   return $lowered_chain;
  }
 }
 my $bare_scalar_read = _lower_source_slot_bare_scalar_read_expr($trimmed, $deps);
 if (defined($bare_scalar_read) && length($bare_scalar_read)) {
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'bare_scalar_read',
   taken => 1,
   context => {},
  );
  return $bare_scalar_read;
 }
 my $direct_access = $lower_direct_nested_access_value_expr->($trimmed);
 if (defined($direct_access) && length($direct_access)) {
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'direct_access_lowered',
   taken => 1,
   context => {},
  );
  return $direct_access;
 }
 my $shape_literal = $lower_shape_literal_value_expr->($trimmed);
 if (defined($shape_literal) && length($shape_literal)) {
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'shape_literal_lowered',
   taken => 1,
   context => {},
  );
  return $shape_literal;
 }
 my $block_value = _lower_block_value_expr($trimmed, $deps);
 if (defined($block_value) && length($block_value)) {
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'block_value_lowered',
   taken => 1,
   context => {},
  );
  return $block_value;
 }
 my $array_receiver_chain = _normalize_array_receiver_value_chain_expr($trimmed, $deps);
 if (defined($array_receiver_chain) && length($array_receiver_chain) && $array_receiver_chain ne $trimmed) {
  my $lowered_chain = _lower_method_value_expr($array_receiver_chain, $deps);
  if (defined($lowered_chain) && length($lowered_chain)) {
   _trace_method_decision(
    phase => 'lower_method_value_expr',
    label => 'expr',
    decision => 'array_receiver_chain_lowered',
    taken => 1,
    context => {},
   );
   return $lowered_chain;
  }
 }
 my $method_call = $parse_method_function_expr->($trimmed);
 return _actionir_ast_unsupported_helper_expr($method_call->{method})
  if $method_call && _parser_state_helper_is_forbidden_in_function($method_call->{method}, $deps);
 if ($method_call && $method_call->{method} eq 'push') {
  my $push_value = _lower_aggregate_push_value_call(
   _parse_method_value_ast_expr($trimmed, $deps), $deps,
  );
  return $push_value if defined($push_value) && length($push_value);
 }
 # Reuse boundary-label source agreement and the native cursor engine before
 # outer consumers. The existing nonempty label grammar excludes zero arguments.
 if ($method_call && $method_call->{method} eq 'capture_until_boundary'
   && @{$method_call->{args} || []}
   && !(ref($deps) eq 'HASH' && $deps->{__actionir_boundary_source_fallback})) {
  my $boundary_call = _parse_method_value_ast_expr($trimmed, $deps);
  my $boundary_source = ref($boundary_call) eq 'HASH'
   && ($boundary_call->{kind} // '') eq 'call'
   ? _actionir_ast_boundary_call_source($boundary_call) : undef;
  if (defined($boundary_source)) {
   my $labels = LinkedSpec::ActionIR::BoundaryLabels::_recognized_call_label_atoms($boundary_source);
   return LinkedSpec::OwnerDispatch::dispatch_owner_call(
    __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_capture_until_boundary_labels_value_expr', $labels,
   ) if defined($labels);
  }
 }
 # Snapshot the existing physical rewind Number before consumer evaluation.
 if ($method_call && $trimmed =~ /\Arewind_(?:entry|match)_start\s*\(\s*\)\z/o) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_cursor_compatibility_value_expr',
   $method_call->{method},
  );
 }
 # Read the existing capture String before compatible outer links, rather
 # than inserting its native do-block after fluent lowering has finished.
 if ($method_call && $trimmed =~ /\A(?:capture_slice(?:_until_cursor)?|capture_rest|capture_from_rule_start)\s*\(\s*\)\z/o) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_readonly_capture_boundary_text_value_expr',
   $method_call->{method},
  );
 }
 if ($method_call && $trimmed =~ /\A(?:entry|match)_(?:len|line|col|start_(?:pos|line|col)|end_(?:pos|line|col))\s*\(\s*\)\z/o) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_readonly_entry_match_number_value_expr',
   $method_call->{method},
  );
 }
 # Materialize an advancing String once before compatible outer links.
 # Named mark overloads retain their separate argument/effect owner.
 if ($method_call && $trimmed =~ /\A(?:capture_take(?:_until_cursor|_rest)?)\s*\(\s*\)\z/o) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_advancing_capture_boundary_text_value_expr',
   $method_call->{method},
  );
 }
 # Materialize an advancing Number once before compatible outer links.
 # Preserve the original span guards and anonymous-origin update.
 if ($method_call && $trimmed =~ /\A(?:capture_take(?:_until_cursor|_rest)?_len)\s*\(\s*\)\z/o) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_advancing_capture_boundary_number_value_expr',
   $method_call->{method},
  );
 }
 # Preserve current capture coordinates, absence rules and operation tags;
 # expose the existing readonly Number before outer fluent operands are lowered.
 if ($method_call && $trimmed =~ /\A(?:capture_slice_(?:len|pos|line|col|until_cursor_len|length)|capture_len_from_rule_start|capture_rest_(?:len|length))\s*\(\s*\)\z/o) {
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_readonly_capture_boundary_number_value_expr',
   $method_call->{method},
  );
 }
 if ($method_call && ($method_call->{method} eq 'and' || $method_call->{method} eq 'or' || $method_call->{method} eq 'not')) {
  my $logical_node = _parse_method_value_ast_expr($trimmed, $deps);
  my $logical_expr = $lower_ast_logical_call_node->($logical_node);
  return $logical_expr if defined($logical_expr) && length($logical_expr);
 }
 if ($method_call) {
  my $method_for_family = $method_call->{method};
  my $numeric_alias_for_family = _numeric_word_alias_helper_name($method_for_family);
  $method_for_family = $numeric_alias_for_family if defined($numeric_alias_for_family) && length($numeric_alias_for_family);
  my $family = _method_value_helper_family($method_for_family);
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'helper_family_'.$family,
   taken => 1,
   context => { method => $method_for_family },
  );
 }
 if ($method_call && $method_call->{method} eq 'if') {
  my $if_value = _lower_inline_if_value_expr($method_call, $deps);
  if (defined($if_value) && length($if_value)) {
   _trace_method_decision(
    phase => 'lower_method_value_expr',
    label => 'expr',
    decision => 'inline_if_value',
    taken => 1,
    context => {},
   );
   return $if_value;
  }
 }
 if ($method_call && $method_call->{method} eq 'switch') {
  my $switch_value = _lower_inline_switch_value_expr($method_call, $deps);
  if (defined($switch_value) && length($switch_value)) {
   _trace_method_decision(
    phase => 'lower_method_value_expr',
    label => 'expr',
    decision => 'inline_switch_value',
    taken => 1,
    context => {},
   );
   return $switch_value;
  }
 }
 if ($method_call) {
  my $numeric_alias = _numeric_word_alias_helper_name($method_call->{method});
  $method_call = { %{$method_call}, method => $numeric_alias }
   if defined($numeric_alias) && length($numeric_alias);
 }
 if ($method_call) {
  my $array_pipeline_value = $lower_array_pipeline_value_expr->($method_call);
  if (defined($array_pipeline_value) && length($array_pipeline_value)) {
   _trace_method_decision(
    phase => 'lower_method_value_expr',
    label => 'expr',
    decision => 'array_pipeline_value',
    taken => 1,
    context => { method => $method_call->{method} },
   );
   return $array_pipeline_value;
  }
 }
 if ($method_call && $method_call->{method} eq 'call') {
  my $effective_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $effective_args;
  my $callee = $trim_action_ir_value->($effective_args->[0]);
  return undef unless defined($callee) && $callee =~ /^\w+$/o;
  _trace_method_decision(
   phase => 'lower_method_value_expr',
   label => 'expr',
   decision => 'rule_call_helper',
   taken => 1,
   context => { callee => $callee },
  );
  return '&{$$descr{spec}{'.$callee.'}{handler}}($descr, $STRING, $minfo)';
 }
 if ($method_call && $method_call->{method} =~ /^(?:entry_slot|gap_span|gap_text|gap_kind)$/o) {
  my $helper = $method_call->{method};
  my $effective_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $effective_args;
  my $rule_label = ref($deps) eq 'HASH' ? ($deps->{rule_label} // '') : '';
  return 'LinkedSpec::InterMatchGapRuntime::'.$helper
   .'($descr, $STRING, '._runtime_logical_string_literal($rule_label).')';
 }
 if ($method_call && $method_call->{method} =~ /\A(?:entry|match)_(?:named|has)\z/o) {
  return _lower_static_named_capture_call_expr(_parse_method_value_ast_expr($trimmed, $deps), $deps);
 }
 if ($method_call && $method_call->{method} eq 'input_slice') {
  my $input_slice_args = $method_call->{args} || [];
  my $arity_error = _input_slice_arity_error_expr($input_slice_args, $deps);
  return $arity_error if defined $arity_error;

  my $start_expr = _lower_method_value_expr($input_slice_args->[0], $deps);
  $start_expr = $trim_action_ir_value->($input_slice_args->[0]) unless defined($start_expr) && length($start_expr);
  return undef unless defined($start_expr) && length($start_expr);

  my $width_expr = _lower_method_value_expr($input_slice_args->[1], $deps);
  $width_expr = $trim_action_ir_value->($input_slice_args->[1]) unless defined($width_expr) && length($width_expr);
  return undef unless defined($width_expr) && length($width_expr);

  return 'do { my $__ls_input_slice_start = '.$start_expr.'; my $__ls_input_slice_width = '.$width_expr.'; LinkedSpec::SourceLocation::Runtime::source_slice_text($info, $STRING, $__ls_input_slice_start, $__ls_input_slice_width, "input_slice") }';
 }
 if ($method_call && $method_call->{method} =~ /\A(?:input_(?:text|len|end_pos|end_line|end_col)|cursor_(?:pos|line|col|rest|rest_len))\z/o) {
  my $reader_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $reader_args;
  return LinkedSpec::OwnerDispatch::dispatch_owner_call(
   __PACKAGE__, 'LinkedSpec::ActionIR::Contracts', '_readonly_input_cursor_value_expr',
   $method_call->{method},
  );
 }
 if ($method_call && $method_call->{method} eq 'entry_text') {
  my $entry_text_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $entry_text_args;
  return $trimmed
   if ref($deps->{__user_function_call_stack}) eq 'ARRAY'
   && @{$deps->{__user_function_call_stack}};
  return 'do { defined($IMATCH) ? LinkedSpec::SourceLocation::Runtime::span_text($info, $STRING, $IPOS - length($IMATCH), $IPOS, "entry_text") : undef }';
 }
 if ($method_call && $method_call->{method} eq 'entry_group') {
  my $entry_group_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $entry_group_args;
  my $index = $trim_action_ir_value->($entry_group_args->[0]);
  return undef unless defined($index) && $index =~ /^\d+$/o;
  return 'do { LinkedSpec::SourceLocation::Runtime::capture_group_text(scalar(@IMATCH_LIST) > '.$index.' ? $IMATCH_LIST['.$index.'] : undef) }';
 }
 if ($method_call && $method_call->{method} eq 'entry_groups') {
  my $entry_groups_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $entry_groups_args;
  return 'do { LinkedSpec::SourceLocation::Runtime::capture_group_list([@IMATCH_LIST]) }';
 }
 if ($method_call && ($method_call->{method} eq 'entry_map' || $method_call->{method} eq 'entry_named_map')) {
  my $entry_map_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $entry_map_args;
  return 'do { LinkedSpec::SourceLocation::Runtime::capture_group_map(+{%IMATCH_HASH}) }';
 }
 if ($method_call && $method_call->{method} eq 'match_text') {
  my $match_text_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $match_text_args;
  return $trimmed
   if ref($deps->{__user_function_call_stack}) eq 'ARRAY'
   && @{$deps->{__user_function_call_stack}};
  return 'do { defined($LMATCH) ? LinkedSpec::SourceLocation::Runtime::span_text($info, $STRING, $LSPOS - length($LMATCH), $LSPOS, "match_text") : undef }';
 }
 if ($method_call && $method_call->{method} eq 'match_group') {
  my $match_group_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $match_group_args;
  my $index = $trim_action_ir_value->($match_group_args->[0]);
  return undef unless defined($index) && $index =~ /^\d+$/o;
  return 'do { LinkedSpec::SourceLocation::Runtime::capture_group_text(scalar(@LMATCH_LIST) > '.$index.' ? $LMATCH_LIST['.$index.'] : undef) }';
 }
 if ($method_call && $method_call->{method} eq 'match_groups') {
  my $match_groups_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $match_groups_args;
  return 'do { LinkedSpec::SourceLocation::Runtime::capture_group_list([@LMATCH_LIST]) }';
 }
 if ($method_call && ($method_call->{method} eq 'match_map' || $method_call->{method} eq 'match_named_map')) {
  my $match_map_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 0, 0);
  return undef unless $match_map_args;
  return 'do { LinkedSpec::SourceLocation::Runtime::capture_group_map(+{%LMATCH_HASH}) }';
 }
 if ($method_call && $method_call->{method} eq 'trim') {
  my $trim_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $trim_args;

  my $value_expr = _lower_method_value_expr($trim_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($trim_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  return 'do { my $__ls_trim = '.$value_expr.'; if (defined($__ls_trim)) { $__ls_trim =~ s/^\s+|\s+$//g; } $__ls_trim }';
 }
 if ($method_call && $method_call->{method} eq 'lowercase') {
  my $lower_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $lower_args;

  my $value_expr = _lower_method_value_expr($lower_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($lower_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  return 'do { my $__ls_lower = '.$value_expr.'; defined($__ls_lower) ? LinkedSpec::UnicodeCaseMapping::lowercase($__ls_lower) : $__ls_lower }';
 }
 if ($method_call && $method_call->{method} eq 'uppercase') {
  my $upper_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $upper_args;

  my $value_expr = _lower_method_value_expr($upper_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($upper_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  return 'do { my $__ls_upper = '.$value_expr.'; defined($__ls_upper) ? LinkedSpec::UnicodeCaseMapping::uppercase($__ls_upper) : $__ls_upper }';
 }
 if ($method_call && $method_call->{method} eq 'length') {
  my $length_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $length_args;

 my $value_expr = _lower_method_value_expr($length_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($length_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 return 'do { my $__ls_length = '.$value_expr.'; defined($__ls_length) ? (ref($__ls_length) eq \'ARRAY\' ? scalar(@{$__ls_length}) : length($__ls_length)) : undef }';
}
if ($method_call && $method_call->{method} eq 'substr') {
 my $substr_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 3, 1);
 return undef unless $substr_args;

 my $value_expr = _lower_method_value_expr($substr_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($substr_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 my $start_expr = _lower_method_value_expr($substr_args->[1], $deps);
 $start_expr = $trim_action_ir_value->($substr_args->[1]) unless defined($start_expr) && length($start_expr);
 return undef unless defined($start_expr) && length($start_expr);

 if (@$substr_args == 2) {
  return 'do { my $__ls_substr_value = '.$value_expr.'; my $__ls_substr_start = '.$start_expr.'; if (defined($__ls_substr_value) && defined($__ls_substr_start)) { $__ls_substr_start = 0 unless $__ls_substr_start =~ /\A-?\d+\z/; $__ls_substr_start = 0 if $__ls_substr_start < 0; substr($__ls_substr_value, $__ls_substr_start) } else { undef } }';
 }

 my $len_expr = _lower_method_value_expr($substr_args->[2], $deps);
 $len_expr = $trim_action_ir_value->($substr_args->[2]) unless defined($len_expr) && length($len_expr);
 return undef unless defined($len_expr) && length($len_expr);

 return 'do { my $__ls_substr_value = '.$value_expr.'; my $__ls_substr_start = '.$start_expr.'; my $__ls_substr_len = '.$len_expr.'; if (defined($__ls_substr_value) && defined($__ls_substr_start) && defined($__ls_substr_len)) { $__ls_substr_start = 0 unless $__ls_substr_start =~ /\A-?\d+\z/; $__ls_substr_start = 0 if $__ls_substr_start < 0; $__ls_substr_len = 0 unless $__ls_substr_len =~ /\A-?\d+\z/; $__ls_substr_len = 0 if $__ls_substr_len < 0; substr($__ls_substr_value, $__ls_substr_start, $__ls_substr_len) } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'replace_substr') {
 my $replace_substr_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 3, 3);
 return undef unless $replace_substr_args;

 my $value_expr = _lower_method_value_expr($replace_substr_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($replace_substr_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 my $needle_expr = _lower_method_value_expr($replace_substr_args->[1], $deps);
 $needle_expr = $trim_action_ir_value->($replace_substr_args->[1]) unless defined($needle_expr) && length($needle_expr);
 return undef unless defined($needle_expr) && length($needle_expr);

 my $replacement_expr = _lower_method_value_expr($replace_substr_args->[2], $deps);
 $replacement_expr = $trim_action_ir_value->($replace_substr_args->[2]) unless defined($replacement_expr) && length($replacement_expr);
 return undef unless defined($replacement_expr) && length($replacement_expr);

 return 'do { my $__ls_replace_substr_value = '.$value_expr.'; my $__ls_replace_substr_needle = '.$needle_expr.'; my $__ls_replace_substr_replacement = '.$replacement_expr.'; if (defined($__ls_replace_substr_value) && defined($__ls_replace_substr_needle) && defined($__ls_replace_substr_replacement)) { length($__ls_replace_substr_needle) ? join($__ls_replace_substr_replacement, split(/\Q$__ls_replace_substr_needle\E/, $__ls_replace_substr_value, -1)) : $__ls_replace_substr_value } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'rm_prefix') {
 my $rm_prefix_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
 return undef unless $rm_prefix_args;

 my $value_expr = _lower_method_value_expr($rm_prefix_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($rm_prefix_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 my $prefix_expr = _lower_method_value_expr($rm_prefix_args->[1], $deps);
 $prefix_expr = $trim_action_ir_value->($rm_prefix_args->[1]) unless defined($prefix_expr) && length($prefix_expr);
 return undef unless defined($prefix_expr) && length($prefix_expr);

 return 'do { my $__ls_rm_prefix_value = '.$value_expr.'; my $__ls_rm_prefix_prefix = '.$prefix_expr.'; if (defined($__ls_rm_prefix_value) && defined($__ls_rm_prefix_prefix)) { my $__ls_rm_prefix_text = $__ls_rm_prefix_value; length($__ls_rm_prefix_prefix) ? ((index($__ls_rm_prefix_text, $__ls_rm_prefix_prefix) == 0) ? substr($__ls_rm_prefix_text, length($__ls_rm_prefix_prefix)) : $__ls_rm_prefix_value) : $__ls_rm_prefix_value } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'rm_suffix') {
 my $rm_suffix_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
 return undef unless $rm_suffix_args;

 my $value_expr = _lower_method_value_expr($rm_suffix_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($rm_suffix_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 my $suffix_expr = _lower_method_value_expr($rm_suffix_args->[1], $deps);
 $suffix_expr = $trim_action_ir_value->($rm_suffix_args->[1]) unless defined($suffix_expr) && length($suffix_expr);
 return undef unless defined($suffix_expr) && length($suffix_expr);

 return 'do { my $__ls_rm_suffix_value = '.$value_expr.'; my $__ls_rm_suffix_suffix = '.$suffix_expr.'; if (defined($__ls_rm_suffix_value) && defined($__ls_rm_suffix_suffix)) { my $__ls_rm_suffix_text = $__ls_rm_suffix_value; if (length($__ls_rm_suffix_suffix) == 0) { $__ls_rm_suffix_value } elsif (length($__ls_rm_suffix_text) >= length($__ls_rm_suffix_suffix) && substr($__ls_rm_suffix_text, -length($__ls_rm_suffix_suffix)) eq $__ls_rm_suffix_suffix) { substr($__ls_rm_suffix_text, 0, length($__ls_rm_suffix_text) - length($__ls_rm_suffix_suffix)) } else { $__ls_rm_suffix_value } } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'cat') {
 my $cat_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, undef, 1);
 return undef unless $cat_args && @$cat_args >= 2;

 my @lowered_parts = ();
 foreach my $arg (@$cat_args) {
  my $part_expr = _lower_method_value_expr($arg, $deps);
  $part_expr = $trim_action_ir_value->($arg) unless defined($part_expr) && length($part_expr);
  return undef unless defined($part_expr) && length($part_expr);
  push @lowered_parts, $part_expr;
 }

 return 'do { my @__ls_cat_parts = ('.join(', ', @lowered_parts)
  .'); LinkedSpec::ScalarText::concatenate(@__ls_cat_parts) }';
}
if ($method_call && $method_call->{method} eq 'num_abs') {
 my $num_abs_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_abs_args;

 my $value_expr = _lower_method_value_expr($num_abs_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($num_abs_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 return 'do { my $__ls_num_abs_value = '.$value_expr.'; LinkedSpec::Numeric::evaluate(\'num_abs\', $__ls_num_abs_value) }';
}
if ($method_call && $method_call->{method} eq 'num_floor') {
 my $num_floor_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_floor_args;

 my $value_expr = _lower_method_value_expr($num_floor_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($num_floor_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 return 'do { my $__ls_num_floor_value = '.$value_expr.'; LinkedSpec::Numeric::evaluate(\'num_floor\', $__ls_num_floor_value) }';
}
if ($method_call && $method_call->{method} eq 'num_ceil') {
 my $num_ceil_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_ceil_args;

 my $value_expr = _lower_method_value_expr($num_ceil_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($num_ceil_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 return 'do { my $__ls_num_ceil_value = '.$value_expr.'; LinkedSpec::Numeric::evaluate(\'num_ceil\', $__ls_num_ceil_value) }';
}
if ($method_call && $method_call->{method} eq 'num_round') {
 my $num_round_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_round_args;

 my $value_expr = _lower_method_value_expr($num_round_args->[0], $deps);
 $value_expr = $trim_action_ir_value->($num_round_args->[0]) unless defined($value_expr) && length($value_expr);
 return undef unless defined($value_expr) && length($value_expr);

 return 'do { my $__ls_num_round_value = '.$value_expr.'; LinkedSpec::Numeric::evaluate(\'num_round\', $__ls_num_round_value) }';
}
if ($method_call && $method_call->{method} eq 'num_sum') {
 my $num_sum_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_sum_args;

 my $target_expr = $trim_action_ir_value->($num_sum_args->[0]);
 return undef unless defined($target_expr) && length($target_expr);
 my $target_call = $parse_method_function_expr->($target_expr);
 my $pipeline_target = $lower_array_pipeline_value_expr->($target_call);
 $pipeline_target = $lower_internal_array_pipeline_target_expr->($target_expr)
  unless defined($pipeline_target) && length($pipeline_target);
 # Accept the lowered value; the reducer below checks its runtime array kind.
 # Source spelling cannot determine direct reads or function parameter values.

 my $array_symbol = $extract_array_symbol_name->($target_expr);
 if (defined($array_symbol)
  && $array_symbol =~ /^[A-Za-z_][A-Za-z0-9_]*$/o
  && $target_expr =~ $array_symbol_expr_re) {
  return 'do { my $__ls_num_sum_total = 0; my $__ls_num_sum_ok = 1; for my $__ls_num_sum_operand (@'.$array_symbol.') { my $__ls_num_sum_term = $__ls_num_sum_operand; if (!(defined($__ls_num_sum_term) && $__ls_num_sum_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_sum_ok = 0; last; } $__ls_num_sum_total += $__ls_num_sum_term; } $__ls_num_sum_ok ? $__ls_num_sum_total : undef }';
 }

 my $lowered_target = $pipeline_target;
 $lowered_target = _lower_method_value_expr($target_expr, $deps) unless defined($lowered_target) && length($lowered_target);
 $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
 return undef unless defined($lowered_target) && length($lowered_target);

 return 'do { my $__ls_num_sum_source = '.$lowered_target.'; if (defined($__ls_num_sum_source) && ref($__ls_num_sum_source) eq \'ARRAY\') { my $__ls_num_sum_total = 0; my $__ls_num_sum_ok = 1; for my $__ls_num_sum_operand (@{$__ls_num_sum_source}) { my $__ls_num_sum_term = $__ls_num_sum_operand; if (!(defined($__ls_num_sum_term) && $__ls_num_sum_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_sum_ok = 0; last; } $__ls_num_sum_total += $__ls_num_sum_term; } $__ls_num_sum_ok ? $__ls_num_sum_total : undef } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'num_avg') {
 my $num_avg_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_avg_args;

 my $target_expr = $trim_action_ir_value->($num_avg_args->[0]);
 return undef unless defined($target_expr) && length($target_expr);
 my $target_call = $parse_method_function_expr->($target_expr);
 my $pipeline_target = $lower_array_pipeline_value_expr->($target_call);
 $pipeline_target = $lower_internal_array_pipeline_target_expr->($target_expr)
  unless defined($pipeline_target) && length($pipeline_target);
 # Accept the lowered value; the reducer below checks its runtime array kind.
 # Source spelling cannot determine direct reads or function parameter values.

 my $array_symbol = $extract_array_symbol_name->($target_expr);
 if (defined($array_symbol)
  && $array_symbol =~ /^[A-Za-z_][A-Za-z0-9_]*$/o
  && $target_expr =~ $array_symbol_expr_re) {
  return 'do { my $__ls_num_avg_total = 0; my $__ls_num_avg_count = 0; my $__ls_num_avg_ok = 1; for my $__ls_num_avg_operand (@'.$array_symbol.') { my $__ls_num_avg_term = $__ls_num_avg_operand; if (!(defined($__ls_num_avg_term) && $__ls_num_avg_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_avg_ok = 0; last; } $__ls_num_avg_total += $__ls_num_avg_term; $__ls_num_avg_count++; } $__ls_num_avg_ok ? ($__ls_num_avg_count ? ($__ls_num_avg_total / $__ls_num_avg_count) : undef) : undef }';
 }

 my $lowered_target = $pipeline_target;
 $lowered_target = _lower_method_value_expr($target_expr, $deps) unless defined($lowered_target) && length($lowered_target);
 $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
 return undef unless defined($lowered_target) && length($lowered_target);

 return 'do { my $__ls_num_avg_source = '.$lowered_target.'; if (defined($__ls_num_avg_source) && ref($__ls_num_avg_source) eq \'ARRAY\') { my $__ls_num_avg_total = 0; my $__ls_num_avg_count = 0; my $__ls_num_avg_ok = 1; for my $__ls_num_avg_operand (@{$__ls_num_avg_source}) { my $__ls_num_avg_term = $__ls_num_avg_operand; if (!(defined($__ls_num_avg_term) && $__ls_num_avg_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_avg_ok = 0; last; } $__ls_num_avg_total += $__ls_num_avg_term; $__ls_num_avg_count++; } $__ls_num_avg_ok ? ($__ls_num_avg_count ? ($__ls_num_avg_total / $__ls_num_avg_count) : undef) : undef } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'num_median') {
 my $num_median_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_median_args;

 my $target_expr = $trim_action_ir_value->($num_median_args->[0]);
 return undef unless defined($target_expr) && length($target_expr);

 my $array_symbol = $extract_array_symbol_name->($target_expr);
 if (defined($array_symbol)
  && $array_symbol =~ /^[A-Za-z_][A-Za-z0-9_]*$/o
  && $target_expr =~ $array_symbol_expr_re) {
  return 'do { my @__ls_num_median_terms = @'.$array_symbol.'; my $__ls_num_median_ok = 1; for my $__ls_num_median_term (@__ls_num_median_terms) { if (!(defined($__ls_num_median_term) && $__ls_num_median_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_median_ok = 0; last; } } if ($__ls_num_median_ok && @__ls_num_median_terms) { @__ls_num_median_terms = sort { $a <=> $b } @__ls_num_median_terms; my $__ls_num_median_count = scalar(@__ls_num_median_terms); my $__ls_num_median_mid = int($__ls_num_median_count / 2); ($__ls_num_median_count % 2) ? LinkedSpec::Numeric::array_selected_value($__ls_num_median_terms[$__ls_num_median_mid]) : (($__ls_num_median_terms[$__ls_num_median_mid - 1] + $__ls_num_median_terms[$__ls_num_median_mid]) / 2) } else { undef } }';
 }

 my $target_call = $parse_method_function_expr->($target_expr);
 my $lowered_target = $lower_array_pipeline_value_expr->($target_call);
 $lowered_target = $lower_internal_array_pipeline_target_expr->($target_expr)
  unless defined($lowered_target) && length($lowered_target);
 $lowered_target = _lower_method_value_expr($target_expr, $deps) unless defined($lowered_target) && length($lowered_target);
 $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
 return undef unless defined($lowered_target) && length($lowered_target);

 return 'do { my $__ls_num_median_source = '.$lowered_target.'; if (defined($__ls_num_median_source) && ref($__ls_num_median_source) eq \'ARRAY\') { my @__ls_num_median_terms = @{$__ls_num_median_source}; my $__ls_num_median_ok = 1; for my $__ls_num_median_term (@__ls_num_median_terms) { if (!(defined($__ls_num_median_term) && $__ls_num_median_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_median_ok = 0; last; } } if ($__ls_num_median_ok && @__ls_num_median_terms) { @__ls_num_median_terms = sort { $a <=> $b } @__ls_num_median_terms; my $__ls_num_median_count = scalar(@__ls_num_median_terms); my $__ls_num_median_mid = int($__ls_num_median_count / 2); ($__ls_num_median_count % 2) ? LinkedSpec::Numeric::array_selected_value($__ls_num_median_terms[$__ls_num_median_mid]) : (($__ls_num_median_terms[$__ls_num_median_mid - 1] + $__ls_num_median_terms[$__ls_num_median_mid]) / 2) } else { undef } } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'num_range') {
 my $num_range_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
 return undef unless $num_range_args;

 my $target_expr = $trim_action_ir_value->($num_range_args->[0]);
 return undef unless defined($target_expr) && length($target_expr);

 my $array_symbol = $extract_array_symbol_name->($target_expr);
 if (defined($array_symbol)
  && $array_symbol =~ /^[A-Za-z_][A-Za-z0-9_]*$/o
  && $target_expr =~ $array_symbol_expr_re) {
  return 'do { my $__ls_num_range_min; my $__ls_num_range_max; my $__ls_num_range_seen = 0; my $__ls_num_range_ok = 1; for my $__ls_num_range_operand (@'.$array_symbol.') { my $__ls_num_range_term = $__ls_num_range_operand; if (!(defined($__ls_num_range_term) && $__ls_num_range_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_range_ok = 0; last; } if ($__ls_num_range_seen) { $__ls_num_range_min = $__ls_num_range_term if $__ls_num_range_term < $__ls_num_range_min; $__ls_num_range_max = $__ls_num_range_term if $__ls_num_range_term > $__ls_num_range_max; } else { $__ls_num_range_min = $__ls_num_range_term; $__ls_num_range_max = $__ls_num_range_term; $__ls_num_range_seen = 1; } } $__ls_num_range_ok ? ($__ls_num_range_seen ? ($__ls_num_range_max - $__ls_num_range_min) : undef) : undef }';
 }

 my $target_call = $parse_method_function_expr->($target_expr);
 my $lowered_target = $lower_array_pipeline_value_expr->($target_call);
 $lowered_target = $lower_internal_array_pipeline_target_expr->($target_expr)
  unless defined($lowered_target) && length($lowered_target);
 $lowered_target = _lower_method_value_expr($target_expr, $deps) unless defined($lowered_target) && length($lowered_target);
 $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
 return undef unless defined($lowered_target) && length($lowered_target);

 return 'do { my $__ls_num_range_source = '.$lowered_target.'; if (defined($__ls_num_range_source) && ref($__ls_num_range_source) eq \'ARRAY\') { my $__ls_num_range_min; my $__ls_num_range_max; my $__ls_num_range_seen = 0; my $__ls_num_range_ok = 1; for my $__ls_num_range_operand (@{$__ls_num_range_source}) { my $__ls_num_range_term = $__ls_num_range_operand; if (!(defined($__ls_num_range_term) && $__ls_num_range_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_range_ok = 0; last; } if ($__ls_num_range_seen) { $__ls_num_range_min = $__ls_num_range_term if $__ls_num_range_term < $__ls_num_range_min; $__ls_num_range_max = $__ls_num_range_term if $__ls_num_range_term > $__ls_num_range_max; } else { $__ls_num_range_min = $__ls_num_range_term; $__ls_num_range_max = $__ls_num_range_term; $__ls_num_range_seen = 1; } } $__ls_num_range_ok ? ($__ls_num_range_seen ? ($__ls_num_range_max - $__ls_num_range_min) : undef) : undef } else { undef } }';
}
if ($method_call && $method_call->{method} eq 'num_add') {
  my $num_add_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, undef, 1);
  return undef unless $num_add_args && @$num_add_args;

  my @lowered_terms;
  foreach my $arg (@$num_add_args) {
   my $term_expr = _lower_method_value_expr($arg, $deps);
   $term_expr = $trim_action_ir_value->($arg) unless defined($term_expr) && length($term_expr);
   return undef unless defined($term_expr) && length($term_expr);
   push @lowered_terms, _materialize_list_operand_expr($term_expr);
  }

  return 'do { my @__ls_num_add_terms = ('.join(', ', @lowered_terms).'); LinkedSpec::Numeric::evaluate(\'num_add\', @__ls_num_add_terms) }';
 }
 if ($method_call && $method_call->{method} eq 'num_sub') {
  my $num_sub_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $num_sub_args;

  my $lhs_expr = _lower_method_value_expr($num_sub_args->[0], $deps);
  $lhs_expr = $trim_action_ir_value->($num_sub_args->[0]) unless defined($lhs_expr) && length($lhs_expr);
  return undef unless defined($lhs_expr) && length($lhs_expr);

  my $rhs_expr = _lower_method_value_expr($num_sub_args->[1], $deps);
  $rhs_expr = $trim_action_ir_value->($num_sub_args->[1]) unless defined($rhs_expr) && length($rhs_expr);
  return undef unless defined($rhs_expr) && length($rhs_expr);

  return 'do { my $__ls_num_sub_lhs = '.$lhs_expr.'; my $__ls_num_sub_rhs = '.$rhs_expr.'; LinkedSpec::Numeric::evaluate(\'num_sub\', $__ls_num_sub_lhs, $__ls_num_sub_rhs) }';
 }
 if ($method_call && $method_call->{method} eq 'num_mul') {
  my $num_mul_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, undef, 1);
  return undef unless $num_mul_args && @$num_mul_args;

  my @lowered_terms;
  foreach my $arg (@$num_mul_args) {
   my $term_expr = _lower_method_value_expr($arg, $deps);
   $term_expr = $trim_action_ir_value->($arg) unless defined($term_expr) && length($term_expr);
   return undef unless defined($term_expr) && length($term_expr);
   push @lowered_terms, _materialize_list_operand_expr($term_expr);
  }

  return 'do { my @__ls_num_mul_terms = ('.join(', ', @lowered_terms).'); LinkedSpec::Numeric::evaluate(\'num_mul\', @__ls_num_mul_terms) }';
 }
 if ($method_call && $method_call->{method} eq 'num_div') {
  my $num_div_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $num_div_args;

  my $lhs_expr = _lower_method_value_expr($num_div_args->[0], $deps);
  $lhs_expr = $trim_action_ir_value->($num_div_args->[0]) unless defined($lhs_expr) && length($lhs_expr);
  return undef unless defined($lhs_expr) && length($lhs_expr);

  my $rhs_expr = _lower_method_value_expr($num_div_args->[1], $deps);
  $rhs_expr = $trim_action_ir_value->($num_div_args->[1]) unless defined($rhs_expr) && length($rhs_expr);
  return undef unless defined($rhs_expr) && length($rhs_expr);

 return 'do { my $__ls_num_div_lhs = '.$lhs_expr.'; my $__ls_num_div_rhs = '.$rhs_expr.'; LinkedSpec::Numeric::evaluate(\'num_div\', $__ls_num_div_lhs, $__ls_num_div_rhs) }';
 }
 if ($method_call && $method_call->{method} eq 'num_mod') {
  my $num_mod_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $num_mod_args;

  my $lhs_expr = _lower_method_value_expr($num_mod_args->[0], $deps);
  $lhs_expr = $trim_action_ir_value->($num_mod_args->[0]) unless defined($lhs_expr) && length($lhs_expr);
  return undef unless defined($lhs_expr) && length($lhs_expr);

  my $rhs_expr = _lower_method_value_expr($num_mod_args->[1], $deps);
  $rhs_expr = $trim_action_ir_value->($num_mod_args->[1]) unless defined($rhs_expr) && length($rhs_expr);
  return undef unless defined($rhs_expr) && length($rhs_expr);

 return 'do { my $__ls_num_mod_lhs = '.$lhs_expr.'; my $__ls_num_mod_rhs = '.$rhs_expr.'; LinkedSpec::Numeric::evaluate(\'num_mod\', $__ls_num_mod_lhs, $__ls_num_mod_rhs) }';
 }
 if ($method_call && $method_call->{method} =~ /^num_(eq|ne|gt|ge|lt|le)$/o) {
  my $op_name = $1;
  my $num_cmp_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $num_cmp_args;

  my $lhs_expr = _lower_method_value_expr($num_cmp_args->[0], $deps);
  $lhs_expr = $trim_action_ir_value->($num_cmp_args->[0]) unless defined($lhs_expr) && length($lhs_expr);
  return undef unless defined($lhs_expr) && length($lhs_expr);

  my $rhs_expr = _lower_method_value_expr($num_cmp_args->[1], $deps);
  $rhs_expr = $trim_action_ir_value->($num_cmp_args->[1]) unless defined($rhs_expr) && length($rhs_expr);
  return undef unless defined($rhs_expr) && length($rhs_expr);

  my %ops = (
   eq => '==',
   ne => '!=',
   gt => '>',
   ge => '>=',
   lt => '<',
   le => '<=',
  );
  my $op = $ops{$op_name};
  return undef unless defined($op);

  return 'do { my $__ls_num_cmp_lhs = '.$lhs_expr.'; my $__ls_num_cmp_rhs = '.$rhs_expr.'; LinkedSpec::Numeric::evaluate(\'num_'.$op_name.'\', $__ls_num_cmp_lhs, $__ls_num_cmp_rhs) }';
 }
 if ($method_call && $method_call->{method} eq 'num_clamp') {
  my $num_clamp_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 3, 3);
  return undef unless $num_clamp_args;

  my $value_expr = _lower_method_value_expr($num_clamp_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($num_clamp_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  my $lower_expr = _lower_method_value_expr($num_clamp_args->[1], $deps);
  $lower_expr = $trim_action_ir_value->($num_clamp_args->[1]) unless defined($lower_expr) && length($lower_expr);
  return undef unless defined($lower_expr) && length($lower_expr);

  my $upper_expr = _lower_method_value_expr($num_clamp_args->[2], $deps);
  $upper_expr = $trim_action_ir_value->($num_clamp_args->[2]) unless defined($upper_expr) && length($upper_expr);
  return undef unless defined($upper_expr) && length($upper_expr);

 return 'do { my $__ls_num_clamp_value = '.$value_expr.'; my $__ls_num_clamp_lower = '.$lower_expr.'; my $__ls_num_clamp_upper = '.$upper_expr.'; LinkedSpec::Numeric::evaluate(\'num_clamp\', $__ls_num_clamp_value, $__ls_num_clamp_lower, $__ls_num_clamp_upper) }';
 }
 if ($method_call && $method_call->{method} eq 'num_min') {
  my $num_min_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, undef, 1);
  return undef unless $num_min_args && @$num_min_args;

  if (@$num_min_args == 1) {
   my $target_expr = $trim_action_ir_value->($num_min_args->[0]);
   return undef unless defined($target_expr) && length($target_expr);

   my $array_symbol = $extract_array_symbol_name->($target_expr);
   if (defined($array_symbol)
    && $array_symbol =~ /^[A-Za-z_][A-Za-z0-9_]*$/o
    && length($array_symbol)
    && $target_expr =~ $array_symbol_expr_re
    && (($bare_symbol_kind->($array_symbol) // '') ne 'scalar')) {
    return 'do { my $__ls_num_min_value; my $__ls_num_min_ok = 1; for my $__ls_num_min_operand (@'.$array_symbol.') { my $__ls_num_min_term = $__ls_num_min_operand; if (!(defined($__ls_num_min_term) && $__ls_num_min_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_min_ok = 0; last; } $__ls_num_min_value = defined($__ls_num_min_value) ? ($__ls_num_min_term < $__ls_num_min_value ? $__ls_num_min_term : $__ls_num_min_value) : $__ls_num_min_term; } $__ls_num_min_ok ? LinkedSpec::Numeric::array_selected_value($__ls_num_min_value) : undef }';
   }

   my $target_call = $parse_method_function_expr->($target_expr);
   my $lowered_target = $lower_array_pipeline_value_expr->($target_call);
   $lowered_target = $lower_internal_array_pipeline_target_expr->($target_expr)
    unless defined($lowered_target) && length($lowered_target);
   $lowered_target = _lower_method_value_expr($target_expr, $deps) unless defined($lowered_target) && length($lowered_target);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
   return undef unless defined($lowered_target) && length($lowered_target);

   return 'do { my $__ls_num_min_source = '.$lowered_target.'; if (defined($__ls_num_min_source) && ref($__ls_num_min_source) eq \'ARRAY\') { my $__ls_num_min_value; my $__ls_num_min_ok = 1; for my $__ls_num_min_operand (@{$__ls_num_min_source}) { my $__ls_num_min_term = $__ls_num_min_operand; if (!(defined($__ls_num_min_term) && $__ls_num_min_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_min_ok = 0; last; } $__ls_num_min_value = defined($__ls_num_min_value) ? ($__ls_num_min_term < $__ls_num_min_value ? $__ls_num_min_term : $__ls_num_min_value) : $__ls_num_min_term; } $__ls_num_min_ok ? LinkedSpec::Numeric::array_selected_value($__ls_num_min_value) : undef } else { undef } }';
  }

  my @lowered_terms;
  foreach my $arg (@$num_min_args) {
   my $term_expr = _lower_method_value_expr($arg, $deps);
   $term_expr = $trim_action_ir_value->($arg) unless defined($term_expr) && length($term_expr);
   return undef unless defined($term_expr) && length($term_expr);
   push @lowered_terms, _materialize_list_operand_expr($term_expr);
  }

  return 'do { my @__ls_num_min_terms = ('.join(', ', @lowered_terms).'); LinkedSpec::Numeric::evaluate(\'num_min\', @__ls_num_min_terms) }';
 }
 if ($method_call && $method_call->{method} eq 'num_max') {
  my $num_max_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, undef, 1);
  return undef unless $num_max_args && @$num_max_args;

  if (@$num_max_args == 1) {
   my $target_expr = $trim_action_ir_value->($num_max_args->[0]);
   return undef unless defined($target_expr) && length($target_expr);

   my $array_symbol = $extract_array_symbol_name->($target_expr);
   if (defined($array_symbol)
    && $array_symbol =~ /^[A-Za-z_][A-Za-z0-9_]*$/o
    && length($array_symbol)
    && $target_expr =~ $array_symbol_expr_re
    && (($bare_symbol_kind->($array_symbol) // '') ne 'scalar')) {
    return 'do { my $__ls_num_max_value; my $__ls_num_max_ok = 1; for my $__ls_num_max_operand (@'.$array_symbol.') { my $__ls_num_max_term = $__ls_num_max_operand; if (!(defined($__ls_num_max_term) && $__ls_num_max_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_max_ok = 0; last; } $__ls_num_max_value = defined($__ls_num_max_value) ? ($__ls_num_max_term > $__ls_num_max_value ? $__ls_num_max_term : $__ls_num_max_value) : $__ls_num_max_term; } $__ls_num_max_ok ? LinkedSpec::Numeric::array_selected_value($__ls_num_max_value) : undef }';
   }

   my $target_call = $parse_method_function_expr->($target_expr);
   my $lowered_target = $lower_array_pipeline_value_expr->($target_call);
   $lowered_target = $lower_internal_array_pipeline_target_expr->($target_expr)
    unless defined($lowered_target) && length($lowered_target);
   $lowered_target = _lower_method_value_expr($target_expr, $deps) unless defined($lowered_target) && length($lowered_target);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
   return undef unless defined($lowered_target) && length($lowered_target);

   return 'do { my $__ls_num_max_source = '.$lowered_target.'; if (defined($__ls_num_max_source) && ref($__ls_num_max_source) eq \'ARRAY\') { my $__ls_num_max_value; my $__ls_num_max_ok = 1; for my $__ls_num_max_operand (@{$__ls_num_max_source}) { my $__ls_num_max_term = $__ls_num_max_operand; if (!(defined($__ls_num_max_term) && $__ls_num_max_term =~ /\A-?(?:\d+(?:\.\d+)?|\.\d+)\z/)) { $__ls_num_max_ok = 0; last; } $__ls_num_max_value = defined($__ls_num_max_value) ? ($__ls_num_max_term > $__ls_num_max_value ? $__ls_num_max_term : $__ls_num_max_value) : $__ls_num_max_term; } $__ls_num_max_ok ? LinkedSpec::Numeric::array_selected_value($__ls_num_max_value) : undef } else { undef } }';
  }

  my @lowered_terms;
  foreach my $arg (@$num_max_args) {
   my $term_expr = _lower_method_value_expr($arg, $deps);
   $term_expr = $trim_action_ir_value->($arg) unless defined($term_expr) && length($term_expr);
   return undef unless defined($term_expr) && length($term_expr);
   push @lowered_terms, _materialize_list_operand_expr($term_expr);
  }

  return 'do { my @__ls_num_max_terms = ('.join(', ', @lowered_terms).'); LinkedSpec::Numeric::evaluate(\'num_max\', @__ls_num_max_terms) }';
 }
 if ($method_call && $method_call->{method} =~ /^(?:str_eq|str_ne|str_gt|str_ge|str_lt|str_le)$/o) {
  my %string_compare_ops = (
   str_eq => 'eq',
   str_ne => 'ne',
   str_gt => 'gt',
   str_ge => 'ge',
   str_lt => 'lt',
   str_le => 'le',
  );
  my $string_compare_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $string_compare_args;

  my $lhs_expr = _lower_method_value_expr($string_compare_args->[0], $deps);
  $lhs_expr = $trim_action_ir_value->($string_compare_args->[0]) unless defined($lhs_expr) && length($lhs_expr);
  return undef unless defined($lhs_expr) && length($lhs_expr);

  my $rhs_expr = _lower_method_value_expr($string_compare_args->[1], $deps);
  $rhs_expr = $trim_action_ir_value->($string_compare_args->[1]) unless defined($rhs_expr) && length($rhs_expr);
  return undef unless defined($rhs_expr) && length($rhs_expr);

  my $op = $string_compare_ops{$method_call->{method}};
  return 'do { my $__ls_str_cmp_lhs = '.$lhs_expr.'; my $__ls_str_cmp_rhs = '.$rhs_expr.'; ($__ls_str_cmp_lhs '.$op.' $__ls_str_cmp_rhs) ? 1 : 0 }';
 }
 if ($method_call && $method_call->{method} eq 'starts_with') {
  my $starts_with_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $starts_with_args;

  my $value_expr = _lower_method_value_expr($starts_with_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($starts_with_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  my $prefix_expr = _lower_method_value_expr($starts_with_args->[1], $deps);
  $prefix_expr = $trim_action_ir_value->($starts_with_args->[1]) unless defined($prefix_expr) && length($prefix_expr);
  return undef unless defined($prefix_expr) && length($prefix_expr);

 return 'do { my $__ls_starts_with_value = '.$value_expr.'; my $__ls_starts_with_prefix = '.$prefix_expr.'; (defined($__ls_starts_with_value) && defined($__ls_starts_with_prefix) && index($__ls_starts_with_value, $__ls_starts_with_prefix) == 0) ? 1 : 0 }';
}
 if ($method_call && $method_call->{method} eq 'ends_with') {
  my $ends_with_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $ends_with_args;

  my $value_expr = _lower_method_value_expr($ends_with_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($ends_with_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  my $suffix_expr = _lower_method_value_expr($ends_with_args->[1], $deps);
  $suffix_expr = $trim_action_ir_value->($ends_with_args->[1]) unless defined($suffix_expr) && length($suffix_expr);
  return undef unless defined($suffix_expr) && length($suffix_expr);

 return 'do { my $__ls_ends_with_value = '.$value_expr.'; my $__ls_ends_with_suffix = '.$suffix_expr.'; (defined($__ls_ends_with_value) && defined($__ls_ends_with_suffix) && ((length($__ls_ends_with_suffix) == 0) ? 1 : (length($__ls_ends_with_value) >= length($__ls_ends_with_suffix) && substr($__ls_ends_with_value, -length($__ls_ends_with_suffix)) eq $__ls_ends_with_suffix))) ? 1 : 0 }';
}
 if ($method_call && $method_call->{method} eq 'contains_substr') {
  my $contains_substr_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $contains_substr_args;

  my $value_expr = _lower_method_value_expr($contains_substr_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($contains_substr_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  my $needle_expr = _lower_method_value_expr($contains_substr_args->[1], $deps);
  $needle_expr = $trim_action_ir_value->($contains_substr_args->[1]) unless defined($needle_expr) && length($needle_expr);
  return undef unless defined($needle_expr) && length($needle_expr);

  return 'do { my $__ls_contains_substr_value = '.$value_expr.'; my $__ls_contains_substr_needle = '.$needle_expr.'; (defined($__ls_contains_substr_value) && defined($__ls_contains_substr_needle) && index($__ls_contains_substr_value, $__ls_contains_substr_needle) >= 0) ? 1 : 0 }';
 }
 if ($method_call && $method_call->{method} eq 'matches') {
  my $matches_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $matches_args;

  my $value_expr = _lower_method_value_expr($matches_args->[0], $deps);
  $value_expr = $trim_action_ir_value->($matches_args->[0]) unless defined($value_expr) && length($value_expr);
  return undef unless defined($value_expr) && length($value_expr);

  my $pattern_expr = _lower_method_value_expr($matches_args->[1], $deps);
  $pattern_expr = $trim_action_ir_value->($matches_args->[1]) unless defined($pattern_expr) && length($pattern_expr);
  return undef unless defined($pattern_expr) && length($pattern_expr);

  return 'do { my $__ls_matches_value = '.$value_expr.'; defined($__ls_matches_value) ? (($__ls_matches_value =~ '.$pattern_expr.') ? 1 : 0) : 0 }';
 }
 if ($method_call && ($method_call->{method} eq 'is_defined' || $method_call->{method} eq 'is_undefined')) {
  my $args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $args;
  my $value = _lower_method_value_expr($args->[0], $deps);
  $value = $trim_action_ir_value->($args->[0]) unless defined($value) && length($value);
  return undef unless defined($value) && length($value);
  return $method_call->{method} eq 'is_defined' ? 'defined('.$value.')' : '(!defined('.$value.'))';
 }
 if ($method_call && ($method_call->{method} eq 'is_empty' || $method_call->{method} eq 'is_nonempty')) {
  my $args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $args;
  my $value = _lower_method_value_expr($args->[0], $deps);
  $value = $trim_action_ir_value->($args->[0]) unless defined($value) && length($value);
  return _lower_emptiness_value_test($method_call->{method}, $value);
 }
 if ($method_call && $method_call->{method} eq 'count') {
  my $count_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $count_args;

  my $target_expr = $trim_action_ir_value->($count_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re) {
   return 'scalar(@'.$array_symbol.')';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_count = '.$lowered_target.'; ref($__ls_count) eq \'ARRAY\' ? scalar(@{$__ls_count}) : 0 }';
 }
 if ($method_call && $method_call->{method} eq 'first') {
  my $first_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $first_args;

  my $target_expr = $trim_action_ir_value->($first_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re) {
   return '$'.$array_symbol.'[0]';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_first = '.$lowered_target.'; ref($__ls_first) eq \'ARRAY\' && @{$__ls_first} ? $__ls_first->[0] : undef }';
 }
 if ($method_call && $method_call->{method} eq 'last') {
  my $last_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $last_args;

  my $target_expr = $trim_action_ir_value->($last_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re) {
   return '$'.$array_symbol.'[$#'.$array_symbol.']';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_last = '.$lowered_target.'; ref($__ls_last) && @{$__ls_last} ? $__ls_last->[-1] : undef }';
 }
 if ($method_call && $method_call->{method} eq 'drop_front') {
  my $tail_args = $normalize_collection_args->($method_call->{args} || [], 1, 2);
  return undef unless $tail_args;

  my $target_expr = $trim_action_ir_value->($tail_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $tail_has_explicit_count = (@{$tail_args} > 1 && defined($tail_args->[1])) ? 1 : 0;
  my $tail_skip_expr = '1';
  if ($tail_has_explicit_count) {
   $tail_skip_expr = _lower_method_value_expr($tail_args->[1], $deps);
   $tail_skip_expr = $trim_action_ir_value->($tail_args->[1]) unless defined($tail_skip_expr) && length($tail_skip_expr);
   return undef unless defined($tail_skip_expr) && length($tail_skip_expr);
  }

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return 'do { my $__ls_tail_len = scalar(@'.$array_symbol.'); $__ls_tail_len > 1 ? [@'.$array_symbol.'[1 .. $__ls_tail_len - 1]] : [] }'
    unless $tail_has_explicit_count;
   return 'do { my $__ls_tail_skip = '.$tail_skip_expr.'; $__ls_tail_skip = 0 unless defined($__ls_tail_skip) && $__ls_tail_skip =~ /\A-?\d+\z/; $__ls_tail_skip = 0 if $__ls_tail_skip < 0; my $__ls_tail_len = scalar(@'.$array_symbol.'); $__ls_tail_len > $__ls_tail_skip ? [@'.$array_symbol.'[$__ls_tail_skip .. $__ls_tail_len - 1]] : [] }';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_tail = '.$lowered_target.'; if (defined($__ls_tail) && ref($__ls_tail) eq \'ARRAY\') { my $__ls_tail_len = scalar(@{$__ls_tail}); $__ls_tail_len > 1 ? [@{$__ls_tail}[1 .. $__ls_tail_len - 1]] : [] } else { [] } }'
   unless $tail_has_explicit_count;
  return 'do { my $__ls_tail = '.$lowered_target.'; if (defined($__ls_tail) && ref($__ls_tail) eq \'ARRAY\') { my $__ls_tail_skip = '.$tail_skip_expr.'; $__ls_tail_skip = 0 unless defined($__ls_tail_skip) && $__ls_tail_skip =~ /\A-?\d+\z/; $__ls_tail_skip = 0 if $__ls_tail_skip < 0; my $__ls_tail_len = scalar(@{$__ls_tail}); $__ls_tail_len > $__ls_tail_skip ? [@{$__ls_tail}[$__ls_tail_skip .. $__ls_tail_len - 1]] : [] } else { [] } }';
 }
 if ($method_call && $method_call->{method} eq 'take') {
  my $take_args = $normalize_collection_args->($method_call->{args} || [], 1, 2);
  return undef unless $take_args;

  my $target_expr = $trim_action_ir_value->($take_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $take_has_explicit_count = (@{$take_args} > 1 && defined($take_args->[1])) ? 1 : 0;
  my $take_count_expr = '1';
  if ($take_has_explicit_count) {
   $take_count_expr = _lower_method_value_expr($take_args->[1], $deps);
   $take_count_expr = $trim_action_ir_value->($take_args->[1]) unless defined($take_count_expr) && length($take_count_expr);
   return undef unless defined($take_count_expr) && length($take_count_expr);
  }

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return 'do { my $__ls_take_len = scalar(@'.$array_symbol.'); $__ls_take_len ? [@'.$array_symbol.'[0 .. 0]] : [] }'
    unless $take_has_explicit_count;
   return 'do { my $__ls_take_count = '.$take_count_expr.'; $__ls_take_count = 0 unless defined($__ls_take_count) && $__ls_take_count =~ /\A-?\d+\z/; $__ls_take_count = 0 if $__ls_take_count < 0; my $__ls_take_len = scalar(@'.$array_symbol.'); if ($__ls_take_count > 0 && $__ls_take_len) { my $__ls_take_end = $__ls_take_count < $__ls_take_len ? $__ls_take_count - 1 : $__ls_take_len - 1; [@'.$array_symbol.'[0 .. $__ls_take_end]] } else { [] } }';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_take = '.$lowered_target.'; if (defined($__ls_take) && ref($__ls_take) eq \'ARRAY\') { my $__ls_take_len = scalar(@{$__ls_take}); $__ls_take_len ? [@{$__ls_take}[0 .. 0]] : [] } else { [] } }'
   unless $take_has_explicit_count;
 return 'do { my $__ls_take = '.$lowered_target.'; if (defined($__ls_take) && ref($__ls_take) eq \'ARRAY\') { my $__ls_take_count = '.$take_count_expr.'; $__ls_take_count = 0 unless defined($__ls_take_count) && $__ls_take_count =~ /\A-?\d+\z/; $__ls_take_count = 0 if $__ls_take_count < 0; my $__ls_take_len = scalar(@{$__ls_take}); if ($__ls_take_count > 0 && $__ls_take_len) { my $__ls_take_end = $__ls_take_count < $__ls_take_len ? $__ls_take_count - 1 : $__ls_take_len - 1; [@{$__ls_take}[0 .. $__ls_take_end]] } else { [] } } else { [] } }';
 }
 if ($method_call && $method_call->{method} eq 'slice') {
  my $slice_args = $normalize_collection_args->($method_call->{args} || [], 2, 3);
  return undef unless $slice_args;

  my $target_expr = $trim_action_ir_value->($slice_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $slice_start_expr = _lower_method_value_expr($slice_args->[1], $deps);
  $slice_start_expr = $trim_action_ir_value->($slice_args->[1]) unless defined($slice_start_expr) && length($slice_start_expr);
  return undef unless defined($slice_start_expr) && length($slice_start_expr);

  my $slice_has_explicit_count = (@{$slice_args} > 2 && defined($slice_args->[2])) ? 1 : 0;
  my $slice_count_expr;
  if ($slice_has_explicit_count) {
   $slice_count_expr = _lower_method_value_expr($slice_args->[2], $deps);
   $slice_count_expr = $trim_action_ir_value->($slice_args->[2]) unless defined($slice_count_expr) && length($slice_count_expr);
   return undef unless defined($slice_count_expr) && length($slice_count_expr);
  }

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return 'do { my $__ls_slice_start = '.$slice_start_expr.'; $__ls_slice_start = 0 unless defined($__ls_slice_start) && $__ls_slice_start =~ /\A-?\d+\z/; $__ls_slice_start = 0 if $__ls_slice_start < 0; my $__ls_slice_len = scalar(@'.$array_symbol.'); $__ls_slice_len > $__ls_slice_start ? [@'.$array_symbol.'[$__ls_slice_start .. $__ls_slice_len - 1]] : [] }'
    unless $slice_has_explicit_count;
   return 'do { my $__ls_slice_start = '.$slice_start_expr.'; $__ls_slice_start = 0 unless defined($__ls_slice_start) && $__ls_slice_start =~ /\A-?\d+\z/; $__ls_slice_start = 0 if $__ls_slice_start < 0; my $__ls_slice_count = '.$slice_count_expr.'; $__ls_slice_count = 0 unless defined($__ls_slice_count) && $__ls_slice_count =~ /\A-?\d+\z/; $__ls_slice_count = 0 if $__ls_slice_count < 0; my $__ls_slice_len = scalar(@'.$array_symbol.'); if ($__ls_slice_count > 0 && $__ls_slice_len > $__ls_slice_start) { my $__ls_slice_end = $__ls_slice_start + $__ls_slice_count - 1; $__ls_slice_end = $__ls_slice_len - 1 if $__ls_slice_end >= $__ls_slice_len; [@'.$array_symbol.'[$__ls_slice_start .. $__ls_slice_end]] } else { [] } }';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_slice = '.$lowered_target.'; if (defined($__ls_slice) && ref($__ls_slice) eq \'ARRAY\') { my $__ls_slice_start = '.$slice_start_expr.'; $__ls_slice_start = 0 unless defined($__ls_slice_start) && $__ls_slice_start =~ /\A-?\d+\z/; $__ls_slice_start = 0 if $__ls_slice_start < 0; my $__ls_slice_len = scalar(@{$__ls_slice}); $__ls_slice_len > $__ls_slice_start ? [@{$__ls_slice}[$__ls_slice_start .. $__ls_slice_len - 1]] : [] } else { [] } }'
   unless $slice_has_explicit_count;
  return 'do { my $__ls_slice = '.$lowered_target.'; if (defined($__ls_slice) && ref($__ls_slice) eq \'ARRAY\') { my $__ls_slice_start = '.$slice_start_expr.'; $__ls_slice_start = 0 unless defined($__ls_slice_start) && $__ls_slice_start =~ /\A-?\d+\z/; $__ls_slice_start = 0 if $__ls_slice_start < 0; my $__ls_slice_count = '.$slice_count_expr.'; $__ls_slice_count = 0 unless defined($__ls_slice_count) && $__ls_slice_count =~ /\A-?\d+\z/; $__ls_slice_count = 0 if $__ls_slice_count < 0; my $__ls_slice_len = scalar(@{$__ls_slice}); if ($__ls_slice_count > 0 && $__ls_slice_len > $__ls_slice_start) { my $__ls_slice_end = $__ls_slice_start + $__ls_slice_count - 1; $__ls_slice_end = $__ls_slice_len - 1 if $__ls_slice_end >= $__ls_slice_len; [@{$__ls_slice}[$__ls_slice_start .. $__ls_slice_end]] } else { [] } } else { [] } }';
 }
 if ($method_call && $method_call->{method} eq 'take_last') {
  my $take_last_args = $normalize_collection_args->($method_call->{args} || [], 1, 2);
  return undef unless $take_last_args;

  my $target_expr = $trim_action_ir_value->($take_last_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $take_last_has_explicit_count = (@{$take_last_args} > 1 && defined($take_last_args->[1])) ? 1 : 0;
  my $take_last_count_expr = '1';
  if ($take_last_has_explicit_count) {
   $take_last_count_expr = _lower_method_value_expr($take_last_args->[1], $deps);
   $take_last_count_expr = $trim_action_ir_value->($take_last_args->[1]) unless defined($take_last_count_expr) && length($take_last_count_expr);
   return undef unless defined($take_last_count_expr) && length($take_last_count_expr);
  }

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return 'do { my $__ls_take_last_len = scalar(@'.$array_symbol.'); $__ls_take_last_len ? [@'.$array_symbol.'[$__ls_take_last_len - 1 .. $__ls_take_last_len - 1]] : [] }'
    unless $take_last_has_explicit_count;
   return 'do { my $__ls_take_last_count = '.$take_last_count_expr.'; $__ls_take_last_count = 0 unless defined($__ls_take_last_count) && $__ls_take_last_count =~ /\A-?\d+\z/; $__ls_take_last_count = 0 if $__ls_take_last_count < 0; my $__ls_take_last_len = scalar(@'.$array_symbol.'); if ($__ls_take_last_count > 0 && $__ls_take_last_len) { my $__ls_take_last_start = $__ls_take_last_count < $__ls_take_last_len ? $__ls_take_last_len - $__ls_take_last_count : 0; [@'.$array_symbol.'[$__ls_take_last_start .. $__ls_take_last_len - 1]] } else { [] } }';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_take_last = '.$lowered_target.'; if (defined($__ls_take_last) && ref($__ls_take_last) eq \'ARRAY\') { my $__ls_take_last_len = scalar(@{$__ls_take_last}); $__ls_take_last_len ? [@{$__ls_take_last}[$__ls_take_last_len - 1 .. $__ls_take_last_len - 1]] : [] } else { [] } }'
   unless $take_last_has_explicit_count;
  return 'do { my $__ls_take_last = '.$lowered_target.'; if (defined($__ls_take_last) && ref($__ls_take_last) eq \'ARRAY\') { my $__ls_take_last_count = '.$take_last_count_expr.'; $__ls_take_last_count = 0 unless defined($__ls_take_last_count) && $__ls_take_last_count =~ /\A-?\d+\z/; $__ls_take_last_count = 0 if $__ls_take_last_count < 0; my $__ls_take_last_len = scalar(@{$__ls_take_last}); if ($__ls_take_last_count > 0 && $__ls_take_last_len) { my $__ls_take_last_start = $__ls_take_last_count < $__ls_take_last_len ? $__ls_take_last_len - $__ls_take_last_count : 0; [@{$__ls_take_last}[$__ls_take_last_start .. $__ls_take_last_len - 1]] } else { [] } } else { [] } }';
 }
 if ($method_call && $method_call->{method} eq 'drop_back') {
  my $drop_last_args = $normalize_collection_args->($method_call->{args} || [], 1, 2);
  return undef unless $drop_last_args;

  my $target_expr = $trim_action_ir_value->($drop_last_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $drop_last_has_explicit_count = (@{$drop_last_args} > 1 && defined($drop_last_args->[1])) ? 1 : 0;
  my $drop_last_count_expr = '1';
  if ($drop_last_has_explicit_count) {
   $drop_last_count_expr = _lower_method_value_expr($drop_last_args->[1], $deps);
   $drop_last_count_expr = $trim_action_ir_value->($drop_last_args->[1]) unless defined($drop_last_count_expr) && length($drop_last_count_expr);
   return undef unless defined($drop_last_count_expr) && length($drop_last_count_expr);
  }

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return 'do { my $__ls_drop_last_len = scalar(@'.$array_symbol.'); $__ls_drop_last_len > 1 ? [@'.$array_symbol.'[0 .. $__ls_drop_last_len - 2]] : [] }'
    unless $drop_last_has_explicit_count;
   return 'do { my $__ls_drop_last_count = '.$drop_last_count_expr.'; $__ls_drop_last_count = 0 unless defined($__ls_drop_last_count) && $__ls_drop_last_count =~ /\A-?\d+\z/; $__ls_drop_last_count = 0 if $__ls_drop_last_count < 0; my $__ls_drop_last_len = scalar(@'.$array_symbol.'); if ($__ls_drop_last_len > $__ls_drop_last_count) { my $__ls_drop_last_end = $__ls_drop_last_len - $__ls_drop_last_count - 1; [@'.$array_symbol.'[0 .. $__ls_drop_last_end]] } elsif ($__ls_drop_last_count == 0 && $__ls_drop_last_len) { [@'.$array_symbol.'[0 .. $__ls_drop_last_len - 1]] } else { [] } }';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_drop_last = '.$lowered_target.'; if (defined($__ls_drop_last) && ref($__ls_drop_last) eq \'ARRAY\') { my $__ls_drop_last_len = scalar(@{$__ls_drop_last}); $__ls_drop_last_len > 1 ? [@{$__ls_drop_last}[0 .. $__ls_drop_last_len - 2]] : [] } else { [] } }'
   unless $drop_last_has_explicit_count;
 return 'do { my $__ls_drop_last = '.$lowered_target.'; if (defined($__ls_drop_last) && ref($__ls_drop_last) eq \'ARRAY\') { my $__ls_drop_last_count = '.$drop_last_count_expr.'; $__ls_drop_last_count = 0 unless defined($__ls_drop_last_count) && $__ls_drop_last_count =~ /\A-?\d+\z/; $__ls_drop_last_count = 0 if $__ls_drop_last_count < 0; my $__ls_drop_last_len = scalar(@{$__ls_drop_last}); if ($__ls_drop_last_len > $__ls_drop_last_count) { my $__ls_drop_last_end = $__ls_drop_last_len - $__ls_drop_last_count - 1; [@{$__ls_drop_last}[0 .. $__ls_drop_last_end]] } elsif ($__ls_drop_last_count == 0 && $__ls_drop_last_len) { [@{$__ls_drop_last}[0 .. $__ls_drop_last_len - 1]] } else { [] } } else { [] } }';
 }
 if ($method_call && $method_call->{method} eq 'concat_arrays') {
  my $concat_args = $normalize_collection_args->($method_call->{args} || [], 1, undef);
  return undef unless $concat_args && @$concat_args >= 1;

  my @parts;
  foreach my $arg (@$concat_args) {
   my $target_expr = $trim_action_ir_value->($arg);
   return undef unless defined($target_expr) && length($target_expr);

   my $array_symbol = $extract_array_symbol_name->($target_expr);
   if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
       && !_method_value_is_numeric_literal($target_expr, $deps)) {
    push @parts, '@'.$array_symbol;
    next;
   }

   my $lowered_target = _lower_method_value_expr($target_expr, $deps);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
   return undef unless defined($lowered_target) && length($lowered_target);

   push @parts, 'do { my $__ls_concat_arrays = '.$lowered_target.'; defined($__ls_concat_arrays) && ref($__ls_concat_arrays) eq \'ARRAY\' ? @{$__ls_concat_arrays} : () }';
  }

  return '['.join(', ', @parts).']';
 }
 if ($method_call && $method_call->{method} eq 'split') {
  my $split_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $split_args;

  my $source_expr = _lower_method_value_expr($split_args->[0], $deps);
  $source_expr = $trim_action_ir_value->($split_args->[0]) unless defined($source_expr) && length($source_expr);
  return undef unless defined($source_expr) && length($source_expr);

  my $delimiter_trimmed = $trim_action_ir_value->($split_args->[1]);
  return undef unless defined($delimiter_trimmed) && length($delimiter_trimmed);
  if ($delimiter_trimmed =~ m{^/(?:\\.|[^/])*/[a-z]*$}io) {
   return _emit_split_value_expr($source_expr, $delimiter_trimmed, 1);
  }

  my $delimiter_expr = _lower_method_value_expr($split_args->[1], $deps);
  $delimiter_expr = $delimiter_trimmed unless defined($delimiter_expr) && length($delimiter_expr);
  return _emit_split_value_expr($source_expr, $delimiter_expr, 0);
 }
 if ($method_call && $method_call->{method} eq 'split_tagged_records') {
  my $record_args = $method_call->{args} || [];
  return undef unless ref($record_args) eq 'ARRAY' && @$record_args >= 3;

  my $source_expr = _lower_method_value_expr($record_args->[0], $deps);
  return undef unless defined($source_expr) && length($source_expr);
  my @setup = ('my $__ls_records_source = '.$source_expr.';');

  my $delimiter_source = $trim_action_ir_value->($record_args->[1]);
  return undef unless defined($delimiter_source) && length($delimiter_source);
  my $is_regex_literal = $delimiter_source =~ m{^/(?:\\.|[^/])*/[a-z]*$}io;
  my $delimiter_expr = $delimiter_source;
  unless ($is_regex_literal) {
   my $lowered_delimiter = _lower_method_value_expr($delimiter_source, $deps);
   return undef unless defined($lowered_delimiter) && length($lowered_delimiter);
   push @setup, 'my $__ls_records_delimiter = '.$lowered_delimiter.';';
   $delimiter_expr = '$__ls_records_delimiter';
  }

  # Preserve legacy tag atoms (including numeric atoms) as strings. Other tag
  # expressions are ordinary eager values and must go through DSL lowering.
  my $tag_source = $trim_action_ir_value->($record_args->[2]);
  return undef unless defined($tag_source) && length($tag_source);
  my $tag_expr = $tag_source =~ /^\w+$/o
   ? _normalize_method_tag_expr($tag_source, $deps)
   : _lower_method_value_expr($tag_source, $deps);
  return undef unless defined($tag_expr) && length($tag_expr);
  push @setup, 'my $__ls_records_tag = '.$tag_expr.';';

  my @fields;
  foreach my $index (3 .. $#$record_args) {
   my $field_expr = _lower_method_value_expr($record_args->[$index], $deps);
   return undef unless defined($field_expr) && length($field_expr);
   my $field_name = '$__ls_records_field_'.$index;
   push @setup, 'my '.$field_name.' = '.$field_expr.';';
   push @fields, $field_name;
  }
  my $items_expr = _emit_split_value_expr('$__ls_records_source', $delimiter_expr, $is_regex_literal);
  my @payload = ('$__ls_records_tag', '$_', @fields);
  return 'do { '.join(' ', @setup).' my $__ls_records_items = '.$items_expr.'; '
   .'[map { ['.join(', ', @payload).'] } @{$__ls_records_items}] }';
 }
 if ($method_call && $method_call->{method} eq 'sorted') {
  my $sorted_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $sorted_args;

  # Bind this package's sort inputs, not same-named DSL lexicals.
  # Compare scalar copies: cmp must not add string flags to stored elements.
  my $sort_comparison = 'our ($a, $b); my ($__ls_sort_left, $__ls_sort_right) = ($a, $b); '
   . '(defined($__ls_sort_left) ? $__ls_sort_left : "") cmp '
   . '(defined($__ls_sort_right) ? $__ls_sort_right : "")';

  my $target_expr = $trim_action_ir_value->($sorted_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return '[sort { '.$sort_comparison.' } @'.$array_symbol.']';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_sorted = '.$lowered_target.'; defined($__ls_sorted) && ref($__ls_sorted) eq \'ARRAY\' ? [sort { '.$sort_comparison.' } @{$__ls_sorted}] : [] }';
 }
 if ($method_call && $method_call->{method} eq 'reversed') {
  my $reversed_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $reversed_args;

  my $target_expr = $trim_action_ir_value->($reversed_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   return '[reverse @'.$array_symbol.']';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_reversed = '.$lowered_target.'; defined($__ls_reversed) && ref($__ls_reversed) eq \'ARRAY\' ? [reverse @{$__ls_reversed}] : [] }';
 }
 if ($method_call && $method_call->{method} eq 'contains') {
  my $contains_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $contains_args;

  my $target_expr = $trim_action_ir_value->($contains_args->[0]);
  my $needle_expr = _lower_method_value_expr($contains_args->[1], $deps);
  $needle_expr = $trim_action_ir_value->($contains_args->[1]) unless defined($needle_expr) && length($needle_expr);
  return undef unless defined($target_expr) && length($target_expr);
  return undef unless defined($needle_expr) && length($needle_expr);

  my $array_symbol = $extract_array_symbol_name->($target_expr);
  if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re) {
   return 'do { my $__ls_contains_needle = '.$needle_expr.'; ((defined($__ls_contains_needle) ? scalar(grep { defined($_) && $_ eq $__ls_contains_needle } @'.$array_symbol.') : scalar(grep { !defined($_) } @'.$array_symbol.')) ? 1 : 0) }';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

 return 'do { my $__ls_contains_array = '.$lowered_target.'; my $__ls_contains_needle = '.$needle_expr.'; ref($__ls_contains_array) ? ((defined($__ls_contains_needle) ? scalar(grep { defined($_) && $_ eq $__ls_contains_needle } @{$__ls_contains_array}) : scalar(grep { !defined($_) } @{$__ls_contains_array})) ? 1 : 0) : 0 }';
}
if ($method_call && $method_call->{method} eq 'index_of') {
 my $index_of_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
 return undef unless $index_of_args;

 my $target_expr = $trim_action_ir_value->($index_of_args->[0]);
 my $needle_expr = _lower_method_value_expr($index_of_args->[1], $deps);
 $needle_expr = $trim_action_ir_value->($index_of_args->[1]) unless defined($needle_expr) && length($needle_expr);
 return undef unless defined($target_expr) && length($target_expr);
 return undef unless defined($needle_expr) && length($needle_expr);

 my $array_symbol = $extract_array_symbol_name->($target_expr);
 if (defined($array_symbol) && length($array_symbol) && $target_expr =~ $array_symbol_expr_re) {
  return 'do { my $__ls_index_of_needle = '.$needle_expr.'; my $__ls_index_of_found; for (my $__ls_index_of_i = 0; $__ls_index_of_i < scalar(@'.$array_symbol.'); $__ls_index_of_i++) { my $__ls_index_of_item = $'.$array_symbol.'[$__ls_index_of_i]; if (defined($__ls_index_of_needle) ? (defined($__ls_index_of_item) && $__ls_index_of_item eq $__ls_index_of_needle) : !defined($__ls_index_of_item)) { $__ls_index_of_found = $__ls_index_of_i; last; } } $__ls_index_of_found }';
 }

 my $lowered_target = _lower_method_value_expr($target_expr, $deps);
 $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
 return undef unless defined($lowered_target) && length($lowered_target);

 return 'do { my $__ls_index_of_array = '.$lowered_target.'; my $__ls_index_of_needle = '.$needle_expr.'; if (defined($__ls_index_of_array) && ref($__ls_index_of_array) eq \'ARRAY\') { my $__ls_index_of_found; for (my $__ls_index_of_i = 0; $__ls_index_of_i < scalar(@{$__ls_index_of_array}); $__ls_index_of_i++) { my $__ls_index_of_item = $__ls_index_of_array->[$__ls_index_of_i]; if (defined($__ls_index_of_needle) ? (defined($__ls_index_of_item) && $__ls_index_of_item eq $__ls_index_of_needle) : !defined($__ls_index_of_item)) { $__ls_index_of_found = $__ls_index_of_i; last; } } $__ls_index_of_found } else { undef } }';
}
 if ($method_call && $method_call->{method} eq 'count_keys') {
  my $count_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $count_args;

  my $target_expr = $trim_action_ir_value->($count_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  my $target_kind = $remembered_bare_symbol_kind->($target_expr);
  if (
   defined($hash_symbol) &&
   $hash_symbol =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o &&
   $target_expr =~ $hash_symbol_expr_re &&
   (($target_kind // '') ne 'scalar')
  ) {
   return 'scalar(keys %'.$hash_symbol.')';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_count_keys = '.$lowered_target.'; ref($__ls_count_keys) eq \'HASH\' ? scalar(keys %{$__ls_count_keys}) : 0 }';
 }
 if ($method_call && $method_call->{method} eq 'sorted_keys') {
  my $sorted_keys_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $sorted_keys_args;

  my $target_expr = $trim_action_ir_value->($sorted_keys_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re) {
   # Numeric literals are data, not names for ambient numeric Hash slots.
   my $target_node = _parse_method_value_ast_expr($target_expr, $deps);
   unless (ref($target_node) eq 'HASH' && ($target_node->{kind} // '') eq 'number') {
    return '[sort keys %'.$hash_symbol.']';
   }
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_sorted_keys = '.$lowered_target.'; defined($__ls_sorted_keys) && ref($__ls_sorted_keys) ? [sort keys %{$__ls_sorted_keys}] : [] }';
 }
 if ($method_call && $method_call->{method} eq 'sorted_values') {
  my $sorted_values_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $sorted_values_args;

  my $target_expr = $trim_action_ir_value->($sorted_values_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re) {
   # Numeric literals are values, even when the legacy symbol matcher accepts them.
   my $target_node = _parse_method_value_ast_expr($target_expr, $deps);
   unless (ref($target_node) eq 'HASH' && ($target_node->{kind} // '') eq 'number') {
    return '[map { $'.$hash_symbol.'{$_} } sort keys %'.$hash_symbol.']';
   }
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_sorted_values = '.$lowered_target.'; defined($__ls_sorted_values) && ref($__ls_sorted_values) ? [map { $__ls_sorted_values->{$_} } sort keys %{$__ls_sorted_values}] : [] }';
 }
 if ($method_call && $method_call->{method} eq 'has_key') {
  my $has_key_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $has_key_args;

  my $target_expr = $trim_action_ir_value->($has_key_args->[0]);
  my $key_expr = $trim_action_ir_value->($has_key_args->[1]);
  return undef unless defined($target_expr) && length($target_expr);
  return undef unless defined($key_expr) && length($key_expr);

  my $key_lowered = _lower_method_value_expr($key_expr, $deps);
  $key_lowered = $lower_scalar_access_key_expr->($key_expr)
   unless defined($key_lowered) && length($key_lowered);
  return undef unless defined($key_lowered) && length($key_lowered);

  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re) {
   return '((exists $'.$hash_symbol.'{'.$key_lowered.'}) ? 1 : 0)';
  }

  my $lowered_target = _lower_method_value_expr($target_expr, $deps);
  $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_has_key = '.$lowered_target.'; my $__ls_has_key_key = '.$key_lowered.'; defined($__ls_has_key) ? ((exists $__ls_has_key->{$__ls_has_key_key}) ? 1 : 0) : 0 }';
 }
 if ($method_call && $method_call->{method} eq 'merge_hash') {
  my $merge_args = $normalize_collection_args->($method_call->{args} || [], 1, undef);
  return undef unless $merge_args && @$merge_args >= 1;

  my @parts;
  foreach my $arg (@$merge_args) {
   my $target_expr = $trim_action_ir_value->($arg);
   return undef unless defined($target_expr) && length($target_expr);

   my $hash_symbol = $extract_hash_symbol_name->($target_expr);
   if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
    push @parts, '%'.$hash_symbol;
    next;
   }

   my $lowered_target = _lower_method_value_expr($target_expr, $deps);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
   return undef unless defined($lowered_target) && length($lowered_target);

   push @parts, 'do { my $__ls_merge_hash = '.$lowered_target.'; defined($__ls_merge_hash) && ref($__ls_merge_hash) ne \'\' ? %{$__ls_merge_hash} : () }';
  }

  return '{'.join(', ', @parts).'}';
 }
 if ($method_call && $method_call->{method} eq 'set_key') {
  my $set_key_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 3, 3);
  return undef unless $set_key_args;

  my $target_expr = $trim_action_ir_value->($set_key_args->[0]);
  my $key_expr = $trim_action_ir_value->($set_key_args->[1]);
  my $value_expr = $trim_action_ir_value->($set_key_args->[2]);
  return undef unless defined($target_expr) && length($target_expr);
  return undef unless defined($key_expr) && length($key_expr);
  return undef unless defined($value_expr) && length($value_expr);

  my $key_lowered = _lower_eager_block_key_expr($key_expr, $deps);
  $key_lowered = $lower_scalar_access_key_expr->($key_expr)
   unless defined($key_lowered) && length($key_lowered);
  return undef unless defined($key_lowered) && length($key_lowered);

  my $value_lowered = _lower_method_value_expr($value_expr, $deps);
  $value_lowered = $value_expr unless defined($value_lowered) && length($value_lowered);
  return undef unless defined($value_lowered) && length($value_lowered);

  my $lowered_target;
  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   $lowered_target = '\\%'.$hash_symbol;
  } else {
   $lowered_target = _lower_method_value_expr($target_expr, $deps);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  }
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_set_key_source = '.$lowered_target.'; my %__ls_set_key = defined($__ls_set_key_source) && ref($__ls_set_key_source) ne \'\' ? %{$__ls_set_key_source} : (); '
   .'my $__ls_set_key_key = '.$key_lowered.'; my $__ls_set_key_value = '.$value_lowered.'; '
   .'$__ls_set_key{$__ls_set_key_key} = $__ls_set_key_value; \%__ls_set_key }';
 }
 if ($method_call && $method_call->{method} eq 'rename_key') {
  my $rename_key_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 3, 3);
  return undef unless $rename_key_args;

  my $target_expr = $trim_action_ir_value->($rename_key_args->[0]);
  my $old_key_expr = $trim_action_ir_value->($rename_key_args->[1]);
  my $new_key_expr = $trim_action_ir_value->($rename_key_args->[2]);
  return undef unless defined($target_expr) && length($target_expr);
  return undef unless defined($old_key_expr) && length($old_key_expr);
  return undef unless defined($new_key_expr) && length($new_key_expr);

  my $old_key_lowered = $lower_scalar_access_key_expr->($old_key_expr);
  my $new_key_lowered = $lower_scalar_access_key_expr->($new_key_expr);
  return undef unless defined($old_key_lowered) && length($old_key_lowered);
  return undef unless defined($new_key_lowered) && length($new_key_lowered);

  my $lowered_target;
  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   $lowered_target = '\\%'.$hash_symbol;
  } else {
   $lowered_target = _lower_method_value_expr($target_expr, $deps);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  }
  return undef unless defined($lowered_target) && length($lowered_target);

  return 'do { my $__ls_rename_key_source = '.$lowered_target.'; if (defined($__ls_rename_key_source)) { my %__ls_rename_key = ref($__ls_rename_key_source) ne \'\' ? %{$__ls_rename_key_source} : (); if (exists $__ls_rename_key{'.$old_key_lowered.'}) { my $__ls_rename_key_value = delete $__ls_rename_key{'.$old_key_lowered.'}; $__ls_rename_key{'.$new_key_lowered.'} = $__ls_rename_key_value; } \%__ls_rename_key } else { {} } }';
 }
 if ($method_call && $method_call->{method} eq 'drop_keys') {
  my $drop_args = $normalize_collection_args->($method_call->{args} || [], 2, undef);
  return undef unless $drop_args && @$drop_args >= 2;

  my $target_expr = $trim_action_ir_value->($drop_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);

  my $lowered_target;
  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   $lowered_target = '\\%'.$hash_symbol;
  } else {
   $lowered_target = _lower_method_value_expr($target_expr, $deps);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  }
  return undef unless defined($lowered_target) && length($lowered_target);

  my @lowered_keys;
  foreach my $arg (@{$drop_args}[1 .. $#$drop_args]) {
   my $key_expr = $trim_action_ir_value->($arg);
   return undef unless defined($key_expr) && length($key_expr);
   my $key_lowered = $lower_flat_list_value_expr->($key_expr);
   $key_lowered = $lower_shape_literal_value_expr->($key_expr)
    unless defined($key_lowered) && length($key_lowered);
   $key_lowered = $lower_scalar_access_key_expr->($key_expr)
    unless defined($key_lowered) && length($key_lowered);
   return undef unless defined($key_lowered) && length($key_lowered);
   push @lowered_keys, _materialize_list_operand_expr($key_lowered);
  }

  # A named key list accepts zero/one/many explicit splice values without Perl's
  # scalar hash-slice advisory. Materialize each operand before its next sibling.
  return 'do { my $__ls_drop_source = '.$lowered_target.'; if (defined($__ls_drop_source)) { my %__ls_drop = ref($__ls_drop_source) ne \'\' ? %{$__ls_drop_source} : (); my @__ls_drop_keys = ('.join(', ', @lowered_keys).'); delete @__ls_drop{@__ls_drop_keys}; \%__ls_drop } else { {} } }';
 }
 if ($method_call && $method_call->{method} eq 'pick_keys') {
  my $pick_args = $normalize_collection_args->($method_call->{args} || [], 2, undef);
  return undef unless $pick_args && @$pick_args >= 2;

  my $target_expr = $trim_action_ir_value->($pick_args->[0]);
  return undef unless defined($target_expr) && length($target_expr);
  my $hash_symbol = $extract_hash_symbol_name->($target_expr);
  my $lowered_target;
  if (defined($hash_symbol) && length($hash_symbol) && $target_expr =~ $hash_symbol_expr_re
      && !_method_value_is_numeric_literal($target_expr, $deps)) {
   $lowered_target = '\\%'.$hash_symbol;
  } else {
   $lowered_target = _lower_method_value_expr($target_expr, $deps);
   $lowered_target = $target_expr unless defined($lowered_target) && length($lowered_target);
  }
  return undef unless defined($lowered_target) && length($lowered_target);

  my @lowered_keys;
  foreach my $arg (@{$pick_args}[1 .. $#$pick_args]) {
   my $key_expr = $trim_action_ir_value->($arg);
   return undef unless defined($key_expr) && length($key_expr);
   my $key_node = _parse_method_value_ast_expr($key_expr, $deps);
   my $key_lowered;
   $key_lowered = _lower_block_value_expr($key_expr, $deps)
    if ref($key_node) eq 'HASH' && ($key_node->{kind} // '') eq 'block_value';
   $key_lowered = $lower_scalar_access_key_expr->($key_expr)
    unless defined($key_lowered) && length($key_lowered);
   return undef unless defined($key_lowered) && length($key_lowered);
   push @lowered_keys, $key_lowered;
  }

  return 'do { my $__ls_pick_source = '.$lowered_target.'; if (defined($__ls_pick_source)) { $__ls_pick_source = {} if ref($__ls_pick_source) eq \'\'; my %__ls_pick; foreach my $__ls_pick_key ('.join(', ', @lowered_keys).') { $__ls_pick{$__ls_pick_key} = $__ls_pick_source->{$__ls_pick_key} if exists $__ls_pick_source->{$__ls_pick_key}; } \%__ls_pick } else { {} } }';
 }
 if ($method_call && $method_call->{method} eq 'join_values') {
  my $join_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, 2);
  return undef unless $join_args;

  my $delimiter_expr = _lower_method_value_expr($join_args->[0], $deps);
  $delimiter_expr = $trim_action_ir_value->($join_args->[0]) unless defined($delimiter_expr) && length($delimiter_expr);
  return undef unless defined($delimiter_expr) && length($delimiter_expr);

  my $array_expr = $trim_action_ir_value->($join_args->[1]);
  return undef unless defined($array_expr) && length($array_expr);
  my $array_symbol = $extract_array_symbol_name->($array_expr);
  if (defined($array_symbol) && length($array_symbol) && $array_expr =~ $array_symbol_expr_re) {
   return "join($delimiter_expr, \@$array_symbol)";
  }

  my $lowered_array = _lower_method_value_expr($array_expr, $deps);
  $lowered_array = $array_expr unless defined($lowered_array) && length($lowered_array);
  return undef unless defined($lowered_array) && length($lowered_array);

  return 'do { my $__ls_join_values = '.$lowered_array.'; defined($__ls_join_values) ? join('.$delimiter_expr.', ref($__ls_join_values) ? @{$__ls_join_values} : ()) : $__ls_join_values }';
 }
 if ($method_call && $method_call->{method} eq 'coalesce') {
  my $coalesce_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, undef, 1);
  return undef unless $coalesce_args && @$coalesce_args >= 2;

  my @lowered_args;
  foreach my $arg (@$coalesce_args) {
   my $lowered_arg = _lower_method_value_expr($arg, $deps);
   $lowered_arg = $trim_action_ir_value->($arg) unless defined($lowered_arg) && length($lowered_arg);
   return undef unless defined($lowered_arg) && length($lowered_arg);
   push @lowered_args, $lowered_arg;
  }

  return _lower_lazy_default_value_args('coalesce', \@lowered_args);
 }
 if ($method_call && $method_call->{method} eq 'coalesce_nonempty') {
  my $coalesce_nonempty_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 2, undef, 1);
  return undef unless $coalesce_nonempty_args && @$coalesce_nonempty_args >= 2;

  my @lowered_args;
  foreach my $arg (@$coalesce_nonempty_args) {
   my $lowered_arg = _lower_method_value_expr($arg, $deps);
   $lowered_arg = $trim_action_ir_value->($arg) unless defined($lowered_arg) && length($lowered_arg);
   return undef unless defined($lowered_arg) && length($lowered_arg);
   push @lowered_args, $lowered_arg;
  }

  return _lower_lazy_default_value_args('coalesce_nonempty', \@lowered_args);
 }
 my $flat_list_expr = $lower_flat_list_value_expr->($trimmed);
 return $flat_list_expr if defined($flat_list_expr) && length($flat_list_expr);
 # `copy(NAME)` snapshots the one runtime-typed binding.
 if ($method_call && $method_call->{method} eq 'copy') {
  my $copy_args = $normalize_method_args_with_optional_scope->($method_call->{args} || [], 1, 1);
  return undef unless $copy_args;

  my $container_expr = $trim_action_ir_value->($copy_args->[0]);
  return undef unless defined($container_expr) && length($container_expr);

  my $remembered_kind = $remembered_bare_symbol_kind->($container_expr);
  if (defined($remembered_kind) && $remembered_kind eq 'hash') {
   my $hash_symbol = $extract_hash_symbol_name->($container_expr);
   return '{%'.$hash_symbol.'}' if defined($hash_symbol) && length($hash_symbol);
  }
  if (defined($remembered_kind) && $remembered_kind eq 'array') {
   my $array_symbol = $extract_array_symbol_name->($container_expr);
   return '[@'.$array_symbol.']' if defined($array_symbol) && length($array_symbol);
  }
  if ((!defined($remembered_kind) || $remembered_kind eq 'scalar')
      && $container_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
   my $name = $1;
   return _value_copy_expr('$'.$name);
  }
  if ($container_expr =~ /^array\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/o) {
   my $name = $1;
   return $lower_scalar_bound_array_snapshot_expr->($name)
    if (($bare_symbol_kind->($name) // '') eq 'scalar');
  }
  if ($container_expr =~ /^hash\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/o) {
   my $name = $1;
   return $lower_scalar_bound_hash_snapshot_expr->($name)
    if (($bare_symbol_kind->($name) // '') eq 'scalar');
  }

  my $array_symbol = $extract_array_symbol_name->($container_expr);
  if (defined($array_symbol) && length($array_symbol) && $container_expr =~ $array_symbol_expr_re) {
   return '[@'.$array_symbol.']';
  }
  my $hash_symbol = $extract_hash_symbol_name->($container_expr);
  if (defined($hash_symbol) && length($hash_symbol) && $container_expr =~ $hash_symbol_expr_re) {
   return '{%'.$hash_symbol.'}';
  }
  my $container_kind = _infer_assignment_source_container_kind($container_expr, $deps);
  if (defined($container_kind) && $container_kind eq 'array') {
   my $lowered_container = _lower_method_value_expr($container_expr, $deps);
   return undef unless defined($lowered_container) && length($lowered_container);
   return 'do { my $__ls_array_snapshot = '.$lowered_container.'; (defined($__ls_array_snapshot) && ref($__ls_array_snapshot) eq \'ARRAY\') ? [@{$__ls_array_snapshot}] : [] }';
  }
  if (defined($container_kind) && $container_kind eq 'hash') {
   my $lowered_container = _lower_method_value_expr($container_expr, $deps);
   return undef unless defined($lowered_container) && length($lowered_container);
   return 'do { my $__ls_hash_snapshot = '.$lowered_container.'; (defined($__ls_hash_snapshot) && ref($__ls_hash_snapshot) eq \'HASH\') ? { %{$__ls_hash_snapshot} } : {} }';
  }
  my $lowered_container = _lower_method_value_expr($container_expr, $deps);
  return undef unless defined($lowered_container) && length($lowered_container);
  return _value_copy_expr($lowered_container);
 }
 my $pipeline_expr = $lower_array_pipeline_expr->(
  $trimmed,
  ref($deps) eq 'HASH' ? $deps->{actionir_source_span} : undef,
 );
 return $pipeline_expr if defined($pipeline_expr) && length($pipeline_expr);
 if ($trimmed =~ /^hash\s*(?<PAREN>\((?:[^\(\)\"\']++|\"(?:\\.|[^\"])*\"|\'(?:\\.|[^\'])*\'|(?&PAREN))*\))$/o) {
  my $payload = $+{PAREN};
  $payload =~ s/^\(|\)$//go;
  my $args = $split_top_level_csv->($payload);
  if (@$args == 1) {
   my $arg_expr = $trim_action_ir_value->($args->[0]);
   if (defined($arg_expr) && $arg_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
    my $name = $1;
    return $lower_scalar_bound_hash_snapshot_expr->($name)
     if (($bare_symbol_kind->($name) // '') eq 'scalar');
   }
   my $hash_symbol = $extract_hash_symbol_name->($trimmed);
   return '{%'.$hash_symbol.'}' if defined($hash_symbol) && length($hash_symbol) && $trimmed =~ $hash_symbol_expr_re;
  }
  my @pairs;
  for (my $i = 0; $i < @$args; ) {
   my $flat_pair_expr = $lower_flat_list_value_expr->($args->[$i]);
   if (defined($flat_pair_expr) && length($flat_pair_expr)) {
    push @pairs, _materialize_list_operand_expr($flat_pair_expr);
    ++$i;
    next;
   }

   return undef unless $i + 1 < @$args;
   my $key_expr = _normalize_method_tag_expr($args->[$i], $deps);
   return undef unless defined($key_expr) && length($key_expr);
   my $val_expr = $lower_shape_member_expr->($args->[$i + 1]);
   $val_expr = _lower_method_value_expr($args->[$i + 1], $deps)
    unless defined($val_expr) && length($val_expr);
   $val_expr = $trim_action_ir_value->($args->[$i + 1]) unless defined($val_expr) && length($val_expr);
   return undef unless defined($val_expr) && length($val_expr);
   push @pairs, _materialize_list_operand_expr($key_expr).' => '._materialize_list_operand_expr($val_expr);
   $i += 2;
  }
  return '{'.join(', ', @pairs).'}';
 }
 if ($trimmed =~ /^array\s*(?<PAREN>\((?:[^\(\)\"\']++|\"(?:\\.|[^\"])*\"|\'(?:\\.|[^\'])*\'|(?&PAREN))*\))$/o) {
  my $payload = $+{PAREN};
  $payload =~ s/^\(|\)$//go;
  my $args = $split_top_level_csv->($payload);
  if (@$args == 1) {
   my $arg_expr = $trim_action_ir_value->($args->[0]);
   if (defined($arg_expr) && $arg_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
    my $name = $1;
    return $lower_scalar_bound_array_snapshot_expr->($name)
     if (($bare_symbol_kind->($name) // '') eq 'scalar');
   }
   my $array_symbol = $extract_array_symbol_name->($trimmed);
   return '[@'.$array_symbol.']' if defined($array_symbol) && length($array_symbol) && $trimmed =~ $array_symbol_expr_re;
  }
  my @lowered = map {
   my $ast_arg = _parse_method_value_ast_expr($_, $deps);
   my $lowered_arg = ref($ast_arg) eq 'HASH'
    ? $lower_ast_value_node->($ast_arg, { bare_scalar_read => 1 })
    : undef;
   $lowered_arg = $lower_shape_member_expr->($_)
    unless defined($lowered_arg) && length($lowered_arg);
   $lowered_arg = _lower_method_value_expr($_, $deps)
    unless defined($lowered_arg) && length($lowered_arg);
   defined($lowered_arg) && length($lowered_arg) ? $lowered_arg : $_;
  } @$args;
  return '['.join(', ', map { _materialize_list_operand_expr($_) } @lowered).']';
 }

 if ($trimmed =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o
  && (($bare_symbol_kind->($1) // '') eq 'scalar')) {
  return '$'.$1;
 }

 return $trimmed
}

#------------------------------------------------------------------------------
# Function: _lower_source_slot_bare_scalar_read_expr
# Purpose : Lower one accepted source-slot identifier using initialized bare-name
#           type memory. Bare `NAME` reads the remembered array/hash/scalar kind,
#           defaulting to scalar; retired `:NAME` emits the migration diagnostic.
# Args    : ($expr, $deps)
# Returns : Perl value expression, or undef for non-source-slot bare reads
#------------------------------------------------------------------------------
sub _lower_source_slot_bare_scalar_read_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
	  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
	  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
	   unless ref($cb) eq 'CODE';
	  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $bare_symbol_kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
  ? $deps->{bare_symbol_kind}
  : sub { return undef };

 return undef unless defined $expr;
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 my $name;
 if ($trimmed =~ /^:([A-Za-z_][A-Za-z0-9_]*)$/o) {
  return _actionir_ast_retired_colon_scalar_slot_expr($1);
 } elsif ($trimmed =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
  $name = $1;
 } else {
  return undef;
 }
 return undef if $name =~ /^(?:undef|true|false|descr|STRING|info|minfo|IMATCH|IMATCH_LIST|IMATCH_HASH|IINDEX|IPOS|LMATCH|LMATCH_LIST|LMATCH_HASH|LINDEX|LSPOS|CAPTURE)$/o;
 my $kind = _bind_emission_dependency(ref($bare_symbol_kind) eq 'CODE' ? $bare_symbol_kind : sub { return $bare_symbol_kind->(@_) })->($name);
 return '[@'.$name.']' if defined($kind) && $kind eq 'array';
 return '{%'.$name.'}' if defined($kind) && $kind eq 'hash';
 return '$'.$name
}

#------------------------------------------------------------------------------
# Function: _lower_mutation_slot_value_expr
# Purpose : Lower one accepted mutation value slot. A non-reserved bare identifier
#           is a scalar working-variable read for SPEC-FORMAT-TERSE.1.2.3.3.2;
#           primitive literals and explicit helper/value expressions keep their
#           existing lowering. Reserved engine locals are not claimed here.
# Args    : ($expr, $deps)
# Returns : Perl value expression string or undef when this slot is not accepted
#------------------------------------------------------------------------------
sub _lower_mutation_slot_value_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $lower_primitive_literal_expr = $require_dep->('lower_primitive_literal_expr');

 return undef unless defined $expr;
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 if ($trimmed =~ /^:([A-Za-z_][A-Za-z0-9_]*)$/o) {
  _trace_method_decision(
   phase => 'lower_mutation_slot_value_expr',
   label => 'value',
   decision => 'retired_colon_scalar_slot',
   taken => 1,
   context => { symbol => $1 },
  );
  return _actionir_ast_retired_colon_scalar_slot_expr($1);
 }

 my $bare_scalar_read = _lower_source_slot_bare_scalar_read_expr($trimmed, $deps);
 if (defined($bare_scalar_read) && length($bare_scalar_read)) {
  _trace_method_decision(
   phase => 'lower_mutation_slot_value_expr',
   label => 'value',
   decision => 'bare_scalar_read',
   taken => 1,
   context => {},
  );
  return $bare_scalar_read;
 }

 my $literal = $lower_primitive_literal_expr->($trimmed);
 if (defined($literal)) {
  _trace_method_decision(
   phase => 'lower_mutation_slot_value_expr',
   label => 'value',
   decision => 'primitive_literal',
   taken => 1,
   context => {},
  );
  return $literal;
 }
 return undef if $trimmed =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;

 if (ref($lower_flow_composite_expr) eq 'CODE') {
  my $flow_expr = _bind_emission_dependency($lower_flow_composite_expr)->($trimmed);
  if (defined($flow_expr) && length($flow_expr) && $flow_expr ne $trimmed) {
   _trace_method_decision(
    phase => 'lower_mutation_slot_value_expr',
    label => 'value',
    decision => 'flow_value_source',
    taken => 1,
    context => {},
   );
   return $flow_expr;
  }
 }

 my $lowered = _lower_method_value_expr($trimmed, $deps);
 $lowered = $trimmed unless defined($lowered) && length($lowered);
 _trace_method_decision(
  phase => 'lower_mutation_slot_value_expr',
  label => 'value',
  decision => 'method_value_source',
  taken => 1,
  context => {},
 );
 return $lowered
}

#------------------------------------------------------------------------------
# Function: _lower_return_payload_expr
# Purpose : Lower generalized return payload expressions, preserving nested
#           `[]/{}` literals while lowering embedded scalar/array/hash/flat helpers.
# Args    : ($expr, $deps)
# Returns : Perl payload expression string or undef
#------------------------------------------------------------------------------
sub _lower_return_payload_expr {
 my ($expr, $deps, $value_ast) = @_;
 return undef unless defined $expr;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $ast_node = $value_ast // _parse_method_value_ast_expr($trimmed, $deps);
 my $ast_kind = ref($ast_node) eq 'HASH' ? ($ast_node->{kind} // '') : '';
 my $direct = _lower_method_value_expr($trimmed, $deps, $value_ast);
 if (defined($direct) && length($direct) && $ast_kind ne '' && $ast_kind ne 'raw_perl' && $ast_kind ne 'variable') {
  _trace_method_decision(
   phase => 'lower_return_payload_expr',
   label => 'payload',
   decision => 'ast_direct_payload',
   taken => 1,
   context => { ast_kind => $ast_kind },
  );
  return $direct;
 }
 if (
  defined($direct) &&
  length($direct) &&
  ($trimmed =~ /^(?:array|hash|input_slice|trim|lowercase|uppercase|length|substr|replace_substr|rm_prefix|rm_suffix|cat|split|num_abs|num_floor|num_ceil|num_round|num_sum|num_avg|num_median|num_range|num_add|num_sub|num_mul|num_div|num_mod|num_clamp|num_min|num_max|abs|floor|ceil|round|sum|avg|median|range|add|sub|mul|div|mod|clamp|min|max|eq|ne|gt|ge|lt|le|str_eq|str_ne|str_gt|str_ge|str_lt|str_le|starts_with|ends_with|contains_substr|matches|coalesce_nonempty|is_empty|is_nonempty|is_defined|is_undefined|count|first|last|drop_front|take|slice|take_last|drop_back|concat_arrays|split_tagged_records|sorted|reversed|contains|index_of|count_keys|sorted_keys|sorted_values|has_key|merge_hash|set_key|rename_key|drop_keys|pick_keys|join_values|coalesce|copy|flat_array|flat_hash|flat)\s*\(/o || $direct ne $trimmed)
 ) {
 _trace_method_decision(
  phase => 'lower_return_payload_expr',
  label => 'payload',
  decision => 'method_payload',
  taken => 1,
  context => { ast_kind => $ast_kind },
 );
 return $direct;
 }

 my $bare_scalar_read = _lower_source_slot_bare_scalar_read_expr($trimmed, $deps);
 if (defined($bare_scalar_read) && length($bare_scalar_read)) {
  _trace_method_decision(
   phase => 'lower_return_payload_expr',
   label => 'payload',
   decision => 'bare_scalar_payload',
   taken => 1,
   context => {},
  );
  return $bare_scalar_read;
 }

 # Legacy raw fallback: shipped compatibility payloads such as
 # `\(my $capt = capture_slice())` are not typed ActionIR values yet.
 my $rewritten = $trimmed;
 for (1 .. 64) {
  my $before = $rewritten;
  $rewritten =~ s/\b(?<helper>(?:and|or|not|copy|input_slice|trim|lowercase|uppercase|length|substr|replace_substr|rm_prefix|rm_suffix|cat|split|num_abs|num_floor|num_ceil|num_round|num_sum|num_avg|num_median|num_range|num_add|num_sub|num_mul|num_div|num_mod|num_clamp|num_min|num_max|abs|floor|ceil|round|sum|avg|median|range|add|sub|mul|div|mod|clamp|min|max|eq|ne|gt|ge|lt|le|str_eq|str_ne|str_gt|str_ge|str_lt|str_le|starts_with|ends_with|contains_substr|matches|coalesce_nonempty|is_empty|is_nonempty|is_defined|is_undefined|count|first|last|drop_front|take|slice|take_last|drop_back|concat_arrays|split_tagged_records|sorted|reversed|contains|index_of|count_keys|sorted_keys|sorted_values|has_key|merge_hash|set_key|rename_key|drop_keys|pick_keys|join_values|coalesce|flat_array|flat_hash|flat|array|hash)\s*(?<PAREN>\((?:[^\(\)\"']++|\"(?:\\.|[^\"])*\"|\'(?:\\.|[^\'])*\'|(?&PAREN))*\)))/do {
   my $lowered = _lower_method_value_expr($+{helper}, $deps);
   (defined($lowered) && length($lowered)) ? $lowered : $+{helper};
  }/ge;
 last if $rewritten eq $before;
 }
 _trace_method_decision(
  phase => 'lower_return_payload_expr',
  label => 'payload',
  decision => $rewritten eq $trimmed ? 'legacy_raw_payload' : 'legacy_rewritten_payload',
  taken => 1,
  context => {},
 );
 return $rewritten
}

#------------------------------------------------------------------------------
# Function: _lower_return_general_statement
# Purpose : Lower generalized `return(payload)` helper form.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_return_general_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');

 my $ast_lowered = _lower_ast_call_statement($expr, 'return', $deps);
 return $ast_lowered if defined($ast_lowered) && length($ast_lowered);

 my $call = $parse_method_function_expr->($expr);
 return undef unless $call && $call->{method} eq 'return';

 my $args = $call->{args} || [];
 return undef unless ref($args) eq 'ARRAY';

 if (@$args >= 2) {
  my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
  my $label = $trim_action_ir_value->($args->[0]);
  return undef unless defined($label) && $label =~ /^\w+$/o;
  my @payloads;
  foreach my $payload_arg (@{$args}[1 .. $#$args]) {
   my $payload = _lower_return_payload_expr($payload_arg, $deps);
   $payload = $trim_action_ir_value->($payload_arg) unless defined($payload) && length($payload);
   return undef unless defined($payload) && length($payload);
   push @payloads, $payload;
  }
  return "return ['?$label:',  ".join(', ', @payloads)."]"
 }

 return undef unless @$args == 1;
 my $payload = _lower_return_payload_expr($args->[0], $deps);
 return undef unless defined($payload) && length($payload);
 return "return $payload"
}

sub _lower_set_arguments {
 my ($lower, $args, $value_source, $value_ast) = @_;
 # Carry the parsed operand without changing the assignment callback's arguments.
 local $_set_value_input = {source => $value_source, ast => $value_ast};
 return $lower->($args->[0], $args->[1])
}

#------------------------------------------------------------------------------
# Function: _lower_assign_statement
# Purpose : Lower assignment-helper target/source pairs for `set(target, source)`.
# Args    : ($target, $source, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_assign_statement {
 my ($target, $source, $deps) = @_;
 my $set_value = $_set_value_input;
 local $_set_value_input;
 my @value_ast = $set_value && ref($set_value->{ast}) eq 'HASH'
  && defined($set_value->{source}) && defined($source) && $set_value->{source} eq $source
  ? ($set_value->{ast}) : ();
 my $scope = _trace_method_enter(
  'lower_assign_statement',
  'assignment',
  { target => defined($target) ? $target : '<undef>', source => defined($source) ? $source : '<undef>' },
 );
 my $finish = sub {
  my ($result, $decision, $context) = @_;
  return _trace_method_finish($scope, 'lower_assign_statement', 'assignment', $result, $decision, $context);
 };
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $extract_scalar_symbol_name = $require_dep->('extract_scalar_symbol_name');
 my $extract_array_symbol_name = $require_dep->('extract_array_symbol_name');
 my $extract_hash_symbol_name = $require_dep->('extract_hash_symbol_name');
 my $lower_assignment_source_expr = $require_dep->('lower_assignment_source_expr');
 my $lower_declare_initializer_expr = $require_dep->('lower_declare_initializer_expr');
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 my $target_trimmed = $trim_action_ir_value->($target);
 if (defined($target_trimmed) && $target_trimmed =~ /^:([A-Za-z_][A-Za-z0-9_]*)$/o) {
  my $diagnostic = _actionir_ast_retired_colon_scalar_slot_expr($1);
  return $finish->($diagnostic, 'retired_colon_scalar_slot_target', { target => $1 });
 }
 if (defined($target_trimmed) && $target_trimmed =~ /^[A-Za-z_][A-Za-z0-9_]*$/o) {
  my $source_expr = _lower_value_binding_source_expr($source, $deps, @value_ast);
  return $finish->(undef, 'bare_value_target_failed', { target => $target_trimmed }) unless defined($source_expr) && length($source_expr);
  return $finish->(
   _tracked_scalar_assignment_expr($target_trimmed, $source_expr, $deps, 0),
   'bare_value_target',
   { target => $target_trimmed },
  );
 }
 if (defined($target_trimmed)
  && $target_trimmed =~ /^(?:array|hash)\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)$/o) {
  my $target_name = $1;
  my $bare_symbol_kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
   ? $deps->{bare_symbol_kind}
   : sub { return undef };
  if ((_bind_emission_dependency(ref($bare_symbol_kind) eq 'CODE' ? $bare_symbol_kind : sub { return $bare_symbol_kind->(@_) })->($target_name) // '') eq 'scalar') {
   my $source_expr = _lower_value_binding_source_expr($source, $deps, @value_ast);
   return $finish->(undef, 'scalar_held_wrapper_target_failed', { target => $target_name })
    unless defined($source_expr) && length($source_expr);
   return $finish->(
    _tracked_scalar_assignment_expr($target_name, $source_expr, $deps, 0),
    'scalar_held_wrapper_target',
    { target => $target_name },
   );
  }
 }

 my $symbol = $extract_scalar_symbol_name->($target);
 if (defined $symbol) {
  my $source_expr = $lower_assignment_source_expr->($source);
  return $finish->(undef, 'scalar_target_failed', { target => $symbol }) unless defined $source_expr;
  return $finish->(
   _tracked_scalar_assignment_expr($symbol, $source_expr, $deps, 0),
   'scalar_target',
   { target => $symbol },
  );
 }

 my $array_symbol = $extract_array_symbol_name->($target);
 if (defined $array_symbol) {
  my $source_expr = $lower_declare_initializer_expr->('array', $source);
  return $finish->(undef, 'array_target_failed', { target => $array_symbol }) unless defined $source_expr;
  return $finish->("\@$array_symbol = $source_expr", 'array_target', { target => $array_symbol });
 }

 my $hash_symbol = $extract_hash_symbol_name->($target);
 if (defined $hash_symbol) {
  my $source_expr = $lower_declare_initializer_expr->('hash', $source);
  return $finish->(undef, 'hash_target_failed', { target => $hash_symbol }) unless defined $source_expr;
  return $finish->("\%$hash_symbol = $source_expr", 'hash_target', { target => $hash_symbol });
 }

 return $finish->(undef, 'unsupported_assignment_target', {})
}

#------------------------------------------------------------------------------
# Function: _lower_scalar_assignment_operator_statement
# Purpose : Lower the statement form `name = value` to the same scalar mutation
#           emitted for `set(name, value)`.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_scalar_assignment_operator_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 my $comment = '';
 if (index($trimmed, '#') >= 0) {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::StatementSplit::Core');
  ($trimmed, $comment) = LinkedSpec::ActionIR::StatementSplit::Core::_split_trailing_perl_comment($trimmed);
 }
 my $ast_lowered = _lower_ast_assignment_operator_statement(
  _parse_method_statement_ast_expr($expr, $trimmed, $deps),
  $deps,
  'assign_scalar',
 );
 if (defined($ast_lowered) && length($ast_lowered)) {
  _trace_method_decision(
   phase => 'lower_scalar_assignment_operator_statement',
   label => 'assignment',
   decision => 'ast_scalar_assignment_operator',
   taken => 1,
   context => {},
  );
  return $ast_lowered unless length($comment) && !ref($ast_lowered);
  return $ast_lowered . $comment;
 }
 return undef unless $trimmed =~ /^([A-Za-z_][A-Za-z0-9_]*)\s*=(?!=|>)\s*(.+)$/s;

 my ($target_symbol, $source) = ($1, $2);
 $source = $trim_action_ir_value->($source);
 return undef unless defined($source) && length($source);

 my $source_expr = _lower_value_binding_source_expr($source, $deps);
 return undef unless defined($source_expr) && length($source_expr);
 _trace_method_decision(
  phase => 'lower_scalar_assignment_operator_statement',
  label => 'assignment',
  decision => 'scalar_assignment_operator',
  taken => 1,
  context => { target => $target_symbol },
 );
 my $lowered = _tracked_scalar_assignment_expr($target_symbol, $source_expr, $deps, 0);
 return $lowered unless length($comment) && defined($lowered) && !ref($lowered);
 return $lowered . $comment
}

#------------------------------------------------------------------------------
# Function: _lower_array_append_operator_statement
# Purpose : Lower the statement form `items += value` to the same explicit array
#           append emitted for accepted `push(items, value)` shapes. Bare RHS
#           identifiers are scoped scalar reads in this
#           mutation value slot.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_array_append_operator_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 my $ast_lowered = _lower_ast_assignment_operator_statement(
  _parse_method_value_ast_expr($trimmed, $deps),
  $deps,
  'assign_array_append',
 );
 if (defined($ast_lowered) && length($ast_lowered)) {
  _trace_method_decision(
   phase => 'lower_array_append_operator_statement',
   label => 'assignment',
   decision => 'ast_array_append_operator',
   taken => 1,
   context => {},
  );
  return $ast_lowered;
 }
 return undef unless $trimmed =~ /^([A-Za-z_][A-Za-z0-9_]*)\s*\+=\s*(.+)$/s;

 my ($target_symbol, $value) = ($1, $2);
 $value = $trim_action_ir_value->($value);
 return undef unless defined($value) && length($value);
 my $lowered_value = _lower_mutation_slot_value_expr($value, $deps);
 return undef unless defined($lowered_value) && length($lowered_value);
 _trace_method_decision(
  phase => 'lower_array_append_operator_statement',
  label => 'assignment',
  decision => 'array_append_operator',
  taken => 1,
  context => { target => $target_symbol },
 );
 return _uniform_binding_array_push_expr($target_symbol, $lowered_value)
}

sub _split_receiver_dot_method_expr {
 my ($expr, $trim_action_ir_value) = @_;
 return undef unless defined($expr) && length($expr);
 my $trimmed = _bind_emission_dependency(ref($trim_action_ir_value) eq 'CODE' ? $trim_action_ir_value : sub { return $trim_action_ir_value->(@_) })->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my ($paren_depth, $bracket_depth, $brace_depth) = (0, 0, 0);
 my ($in_single_quote, $in_double_quote, $escape_next) = (0, 0, 0);
 my $len = length($trimmed);
 for (my $idx = 0; $idx < $len; ++$idx) {
  my $ch = substr($trimmed, $idx, 1);
  if ($in_single_quote) {
   if ($escape_next) { $escape_next = 0; }
   elsif ($ch eq '\\') { $escape_next = 1; }
   elsif ($ch eq "'") { $in_single_quote = 0; }
   next;
  }
  if ($in_double_quote) {
   if ($escape_next) { $escape_next = 0; }
   elsif ($ch eq '\\') { $escape_next = 1; }
   elsif ($ch eq '"') { $in_double_quote = 0; }
   next;
  }
  if ($ch eq "'") { $in_single_quote = 1; next; }
  if ($ch eq '"') { $in_double_quote = 1; next; }
  if ($ch eq '(') { ++$paren_depth; next; }
  if ($ch eq ')') { --$paren_depth if $paren_depth > 0; next; }
 if ($ch eq '[') { ++$bracket_depth; next; }
 if ($ch eq ']') { --$bracket_depth if $bracket_depth > 0; next; }
 if ($ch eq '{') { ++$brace_depth; next; }
 if ($ch eq '}') { --$brace_depth if $brace_depth > 0; next; }
  next unless $ch eq '.';
  if ($idx > 0 && $idx + 1 < $len) {
   my $prev_ch = substr($trimmed, $idx - 1, 1);
   my $next_ch = substr($trimmed, $idx + 1, 1);
   next if $prev_ch =~ /\d/o && $next_ch =~ /\d/o;
  }
  next unless $paren_depth == 0 && $bracket_depth == 0 && $brace_depth == 0;
  my $receiver = _bind_emission_dependency(ref($trim_action_ir_value) eq 'CODE' ? $trim_action_ir_value : sub { return $trim_action_ir_value->(@_) })->(substr($trimmed, 0, $idx));
  my $call_expr = _bind_emission_dependency(ref($trim_action_ir_value) eq 'CODE' ? $trim_action_ir_value : sub { return $trim_action_ir_value->(@_) })->(substr($trimmed, $idx + 1));
  return undef unless defined($receiver) && length($receiver);
  return undef unless defined($call_expr) && length($call_expr);
  return [$receiver, $call_expr];
 }
 return undef;
}

sub _is_array_receiver_value_chain_method {
 my ($method) = @_;
 return 0 unless defined $method;
 return $method =~ /^(?:copy|sorted|reversed|take|take_last|drop_front|drop_back|slice|concat_arrays|split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match|count|first|last|contains|index_of|is_empty|is_nonempty|is_defined|is_undefined|join_values|sum|avg|median|range|min|max)$/o ? 1 : 0
}

sub _hash_receiver_value_chain_return_family {
 my ($method) = @_;
 return undef unless defined $method;
 return 'selected' if $method eq 'count_keys';
 return 'hash' if $method =~ /^(?:copy|merge_hash|set_key|rename_key|drop_keys|pick_keys|flat_hash|walk_leaves|map_leaves)$/o;
 return 'array' if $method =~ /^(?:sorted_keys|sorted_values)$/o;
 return 'scalar_result' if $method =~ /^(?:has_key|is_empty|is_nonempty|is_defined|is_undefined)$/o;
 return 'default_result' if $method eq 'reduce_leaves';
 return undef
}

sub _is_hash_receiver_value_chain_method {
 my ($method) = @_;
 return defined(_hash_receiver_value_chain_return_family($method)) ? 1 : 0
}

sub _is_tree_traversal_receiver_method {
 my ($method) = @_;
 return 0 unless defined $method;
 return $method =~ /^(?:walk_leaves|map_leaves|reduce_leaves)$/o ? 1 : 0
}

# Identity branches may preserve Number/Boolean; all outputs remain scalar/null.
sub _is_scalar_string_receiver_value_chain_method {
 my ($method) = @_;
 return 0 unless defined $method;
 return $method =~ /^(?:trim|lowercase|uppercase|replace_substr|rm_prefix|rm_suffix|substr|cat)$/o ? 1 : 0
}

sub _string_receiver_value_chain_return_family {
 my ($method) = @_;
 return undef unless defined $method;
 return 'default_result' if $method eq 'coalesce' || $method eq 'coalesce_nonempty';
 return 'selected' if $method eq 'length';
 return 'scalar_result' if _is_scalar_string_receiver_value_chain_method($method);
 return 'array' if $method =~ /^(?:split|split_tagged_records)$/o;
 return 'scalar_result' if $method =~ /^(?:starts_with|ends_with|contains_substr|matches|str_eq|str_ne|str_gt|str_ge|str_lt|str_le|is_defined|is_undefined)$/o;
 return undef
}

sub _is_string_receiver_value_chain_method {
 my ($method) = @_;
 return defined(_string_receiver_value_chain_return_family($method)) ? 1 : 0
}

sub _number_receiver_method_helper_name {
 my ($method) = @_;
 return undef unless defined $method;
 return 'num_'.$method if $method =~ /^(?:abs|floor|ceil|round|add|sub|mul|div|mod|min|max|clamp|eq|ne|gt|ge|lt|le)$/o;
 return undef
}

sub _numeric_word_alias_helper_name {
 my ($method) = @_;
 return undef unless defined $method;
 state %symbol_alias = (
  '+' => 'num_add',
  '-' => 'num_sub',
  '*' => 'num_mul',
  '/' => 'num_div',
  '%' => 'num_mod',
  '==' => 'num_eq',
  '!=' => 'num_ne',
  '>' => 'num_gt',
  '>=' => 'num_ge',
  '<' => 'num_lt',
  '<=' => 'num_le',
 );
 return $symbol_alias{$method} if exists $symbol_alias{$method};
 return 'num_'.$method if $method =~ /^(?:abs|floor|ceil|round|sum|avg|median|range|add|sub|mul|div|mod|clamp|min|max|eq|ne|gt|ge|lt|le)$/o;
 return undef
}

sub _number_receiver_value_chain_return_family {
 my ($method) = @_;
 return undef unless defined $method;
 # Numeric helpers yield scalars that feed compatible value consumers.
 return 'scalar_result' if $method =~ /^(?:abs|floor|ceil|round|add|sub|mul|div|mod|min|max|clamp|eq|ne|gt|ge|lt|le)$/o;
 return undef
}

sub _is_number_receiver_value_chain_method {
 my ($method) = @_;
 return defined(_number_receiver_value_chain_return_family($method)) ? 1 : 0
}

sub _normalize_array_receiver_value_chain_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $bare_symbol_kind = (ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE')
  ? $deps->{bare_symbol_kind}
  : sub { return undef };

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $split = _split_receiver_dot_method_expr($trimmed, $trim_action_ir_value);
 return undef unless $split;
 my ($receiver_expr, $tail_expr) = @$split;
 return undef if defined($receiver_expr) && $receiver_expr =~ /^hash\s*\(/o;

 my @calls;
 while (defined($tail_expr) && length($tail_expr)) {
  my $tail_split = _split_receiver_dot_method_expr($tail_expr, $trim_action_ir_value);
  my $call_expr = $tail_split ? $tail_split->[0] : $tail_expr;
  my $call = $parse_method_function_expr->($call_expr);
  return undef unless $call;
  my $method = $call->{method} // '';
  return undef if $method =~ /^(?:push_front|push_back|pop_front|pop_back)$/o;
  return undef unless _is_array_receiver_value_chain_method($method);
  push @calls, $call;
  last unless $tail_split;
  $tail_expr = $tail_split->[1];
 }
 return undef unless @calls;
 _trace_method_decision(
  phase => 'normalize_array_receiver_value_chain_expr',
  label => 'receiver_chain',
  decision => 'array_receiver_chain',
  taken => 1,
  context => { first_method => $calls[0]{method}, steps => scalar(@calls) },
 );

 my $current_expr = $receiver_expr;
 my $current_family = 'array';
 for (my $idx = 0; $idx < @calls; ++$idx) {
  return 'undef' if $current_family eq 'terminal';
  my $call = $calls[$idx];
  my $method = $call->{method} // '';
  my @args = @{$call->{args} || []};
  _trace_method_decision(
   phase => 'normalize_array_receiver_value_chain_expr',
   label => 'receiver_chain',
   decision => 'array_chain_step',
   taken => 1,
   context => { method => $method, from_family => $current_family },
  );
  if ($method eq 'join_values') {
   return undef unless @args == 1;
   $current_expr = 'join_values('.$args[0].', '.$current_expr.')';
   $current_family = 'terminal';
   next;
  }
  if ($method =~ /^(?:sum|avg|median|range|min|max)$/o) {
   return undef unless @args == 0;
   $current_expr = $method.'('.$current_expr.')';
   $current_family = 'terminal';
   next;
  }
  if ($method =~ /^(?:split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)$/o) {
   $current_expr = '__array_value_'.$method.'('.join(', ', ($current_expr, @args)).')';
   $current_family = 'array';
   next;
  }
  $current_expr = $method.'('.join(', ', ($current_expr, @args)).')';
  $current_family = ($method =~ /^(?:copy|sorted|reversed|take|take_last|drop_front|drop_back|slice|concat_arrays)$/o)
   ? 'array'
   : 'terminal';
 }

 return $current_expr;
}

sub _normalize_number_receiver_value_chain_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $split = _split_receiver_dot_method_expr($trimmed, $trim_action_ir_value);
 return undef unless $split;
 my ($receiver_expr, $tail_expr) = @$split;
 return undef unless defined($receiver_expr) && length($receiver_expr);

 my @calls;
 while (defined($tail_expr) && length($tail_expr)) {
  my $tail_split = _split_receiver_dot_method_expr($tail_expr, $trim_action_ir_value);
  my $call_expr = $tail_split ? $tail_split->[0] : $tail_expr;
  my $call = $parse_method_function_expr->($call_expr);
  return undef unless $call;
  push @calls, $call;
  last unless $tail_split;
  $tail_expr = $tail_split->[1];
 }
 return undef unless @calls;
 return undef unless _is_number_receiver_value_chain_method($calls[0]->{method} // '');
 _trace_method_decision(
  phase => 'normalize_number_receiver_value_chain_expr',
  label => 'receiver_chain',
  decision => 'number_receiver_chain',
  taken => 1,
  context => { first_method => $calls[0]{method}, steps => scalar(@calls) },
 );

 my $current_expr = $receiver_expr;
 my $current_family = 'number';
 for (my $idx = 0; $idx < @calls; ++$idx) {
  my $call = $calls[$idx];
  my $method = $call->{method} // '';
  my @args = @{$call->{args} || []};
  my $is_last = ($idx == $#calls) ? 1 : 0;
  _trace_method_decision(
   phase => 'normalize_number_receiver_value_chain_expr',
   label => 'receiver_chain',
   decision => 'number_chain_step',
   taken => 1,
   context => { method => $method, from_family => $current_family },
  );

  return 'undef' if $current_family eq 'terminal';
  return undef unless $current_family eq 'number';

  my $return_family = _number_receiver_value_chain_return_family($method);
  return undef unless defined($return_family);
  my $helper = _number_receiver_method_helper_name($method);
  return undef unless defined($helper) && length($helper);

  if ($method =~ /^(?:abs|floor|ceil|round)$/o) {
   return 'undef' unless @args == 0;
  } elsif ($method =~ /^(?:sub|div|mod|eq|ne|gt|ge|lt|le)$/o) {
   return 'undef' unless @args == 1;
  } elsif ($method eq 'clamp') {
   return 'undef' unless @args == 2;
  } elsif ($method =~ /^(?:add|mul|min|max)$/o) {
   return ($method eq 'min' || $method eq 'max') ? undef : 'undef' unless @args >= 1;
  } else {
   return undef;
  }

  $current_expr = $helper.'('.join(', ', ($current_expr, @args)).')';
  return 'undef' if $return_family eq 'terminal' && !$is_last;
  $current_family = $return_family;
 }

 return $current_expr;
}

sub _normalize_string_receiver_value_chain_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $split = _split_receiver_dot_method_expr($trimmed, $trim_action_ir_value);
 return undef unless $split;
 my ($receiver_expr, $tail_expr) = @$split;
 return undef unless defined($receiver_expr) && length($receiver_expr);

 my @calls;
 while (defined($tail_expr) && length($tail_expr)) {
  my $tail_split = _split_receiver_dot_method_expr($tail_expr, $trim_action_ir_value);
  my $call_expr = $tail_split ? $tail_split->[0] : $tail_expr;
  my $call = $parse_method_function_expr->($call_expr);
  return undef unless $call;
  $call->{__source_expr} = $call_expr;
  push @calls, $call;
  last unless $tail_split;
  $tail_expr = $tail_split->[1];
 }
 return undef unless @calls;
 return undef unless _is_string_receiver_value_chain_method($calls[0]->{method} // '');
 _trace_method_decision(
  phase => 'normalize_string_receiver_value_chain_expr',
  label => 'receiver_chain',
  decision => 'string_receiver_chain',
  taken => 1,
  context => { first_method => $calls[0]{method}, steps => scalar(@calls) },
 );

 my $current_expr = $receiver_expr;
 my $current_family = 'string';
 for (my $idx = 0; $idx < @calls; ++$idx) {
  my $call = $calls[$idx];
  my $method = $call->{method} // '';
  my @args = @{$call->{args} || []};
  my $is_last = ($idx == $#calls) ? 1 : 0;
  return 'undef' if $method eq 'split_tagged_records' && @args < 2;
  _trace_method_decision(
   phase => 'normalize_string_receiver_value_chain_expr',
   label => 'receiver_chain',
   decision => 'string_chain_step',
   taken => 1,
   context => { method => $method, from_family => $current_family },
  );

  if ($current_family eq 'string') {
   my $return_family = _string_receiver_value_chain_return_family($method);
   return undef unless defined($return_family);

   if ($method =~ /^(?:trim|lowercase|uppercase|length)$/o) {
    return undef unless @args == 0;
    $current_expr = $method.'('.$current_expr.')';
   } elsif ($method eq 'cat') {
    return undef unless @args >= 1;
    $current_expr = 'cat('.join(', ', ($current_expr, @args)).')';
   } else {
    $current_expr = $method.'('.join(', ', ($current_expr, @args)).')';
   }

   return 'undef' if $return_family eq 'terminal' && !$is_last;
   $current_family = $return_family;
   next;
  }

  if ($current_family eq 'array') {
   return undef unless _is_array_receiver_value_chain_method($method);
   if ($method eq 'join_values') {
    return undef unless @args == 1;
    $current_expr = 'join_values('.$args[0].', '.$current_expr.')';
    $current_family = 'terminal';
    next;
   }
   if ($method =~ /^(?:sum|avg|median|range|min|max)$/o) {
    return undef unless @args == 0;
    $current_expr = $method.'('.$current_expr.')';
    $current_family = 'terminal';
    next;
   }
   if ($method =~ /^(?:split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)$/o) {
    $current_expr = '__array_value_'.$method.'('.join(', ', ($current_expr, @args)).')';
    $current_family = 'array';
    next;
   }
   $current_expr = $method.'('.join(', ', ($current_expr, @args)).')';
   $current_family = ($method =~ /^(?:copy|sorted|reversed|take|take_last|drop_front|drop_back|slice|concat_arrays)$/o)
    ? 'array'
    : 'terminal';
   next;
  }

  return 'undef' if $current_family eq 'terminal';
  return undef;
 }

 return $current_expr;
}

sub _normalize_hash_receiver_value_chain_expr {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');

 my $kind_callback = (ref($deps) eq 'HASH') ? $deps->{bare_symbol_kind} : undef;
 my $bare_symbol_kind = _bind_emission_dependency(
  ref($kind_callback) eq 'CODE' ? $kind_callback : sub { return undef },
 );

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $split = _split_receiver_dot_method_expr($trimmed, $trim_action_ir_value);
 return undef unless $split;
 my ($receiver_expr, $tail_expr) = @$split;
 return undef unless defined($receiver_expr) && length($receiver_expr);

 my @calls;
 while (defined($tail_expr) && length($tail_expr)) {
  my $tail_split = _split_receiver_dot_method_expr($tail_expr, $trim_action_ir_value);
  my $call_expr = $tail_split ? $tail_split->[0] : $tail_expr;
  my $call = $parse_method_function_expr->($call_expr);
  return undef unless $call;
  push @calls, $call;
  last unless $tail_split;
  $tail_expr = $tail_split->[1];
 }
 return undef unless @calls;
 return undef unless _is_hash_receiver_value_chain_method($calls[0]->{method} // '');
 if (($calls[0]->{method} // '') eq 'copy') {
  my $receiver_trimmed = $trim_action_ir_value->($receiver_expr);
  return undef unless defined($receiver_trimmed) && length($receiver_trimmed);
  my $copy_is_hash = 0;
  $copy_is_hash = 1 if $receiver_trimmed =~ /^hash\s*\(/o;
  $copy_is_hash = 0 if $receiver_trimmed =~ /^array\s*\(/o;
  if (!$copy_is_hash && $receiver_trimmed =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
   my $remembered_kind = $bare_symbol_kind->($1);
   $copy_is_hash = 1 if defined($remembered_kind) && $remembered_kind eq 'hash';
   return undef if defined($remembered_kind) && $remembered_kind eq 'array';
  }
  if (!$copy_is_hash && @calls > 1) {
   my $next_method = $calls[1]{method} // '';
   $copy_is_hash = 1 if defined(_hash_receiver_value_chain_return_family($next_method));
   return undef if !$copy_is_hash && _is_array_receiver_value_chain_method($next_method);
  }
  return undef unless $copy_is_hash;
 }
 _trace_method_decision(
  phase => 'normalize_hash_receiver_value_chain_expr',
  label => 'receiver_chain',
  decision => 'hash_receiver_chain',
  taken => 1,
  context => { first_method => $calls[0]{method}, steps => scalar(@calls) },
 );

 my $current_expr = $receiver_expr;
 my $current_family = 'hash';
 for (my $idx = 0; $idx < @calls; ++$idx) {
  my $call = $calls[$idx];
  my $method = $call->{method} // '';
  my @args = @{$call->{args} || []};
  my $is_last = ($idx == $#calls) ? 1 : 0;
  _trace_method_decision(
   phase => 'normalize_hash_receiver_value_chain_expr',
   label => 'receiver_chain',
   decision => 'hash_chain_step',
   taken => 1,
   context => { method => $method, from_family => $current_family },
  );

  if ($current_family eq 'hash') {
   my $return_family = _hash_receiver_value_chain_return_family($method);
   return undef unless defined($return_family);

	  if ($method eq 'copy') {
    return undef unless @args == 0;
    $current_expr = 'copy('.$current_expr.')';
   } elsif ($method eq 'flat_hash') {
    return undef unless @args == 0;
    $current_expr = 'copy('.$current_expr.')';
   } else {
    $current_expr = $method.'('.join(', ', ($current_expr, @args)).')';
   }

   return undef if $return_family eq 'terminal' && !$is_last;
   $current_family = $return_family;
   next;
  }

  if ($current_family eq 'array') {
   return undef unless _is_array_receiver_value_chain_method($method);
   if ($method eq 'join_values') {
    return undef unless @args == 1;
    $current_expr = 'join_values('.$args[0].', '.$current_expr.')';
    $current_family = 'terminal';
    next;
   }
   if ($method =~ /^(?:sum|avg|median|range|min|max)$/o) {
    return undef unless @args == 0;
    $current_expr = $method.'('.$current_expr.')';
    $current_family = 'terminal';
    next;
   }
   if ($method =~ /^(?:split_each|trim_each|filter_nonempty|lowercase_each|uppercase_each|uniq|filter_match)$/o) {
    $current_expr = '__array_value_'.$method.'('.join(', ', ($current_expr, @args)).')';
    $current_family = 'array';
    next;
   }
   $current_expr = $method.'('.join(', ', ($current_expr, @args)).')';
   $current_family = ($method =~ /^(?:copy|sorted|reversed|take|take_last|drop_front|drop_back|slice|concat_arrays)$/o)
    ? 'array'
    : 'terminal';
   next;
  }

  return undef;
 }

 return $current_expr;
}

sub _parse_array_end_mutation_method_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $extract_array_symbol_name = $require_dep->('extract_array_symbol_name');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);

 my $split = _split_receiver_dot_method_expr($trimmed, $trim_action_ir_value);
 return undef unless $split;
 my ($receiver_expr, $call_expr) = @$split;
 return undef unless defined($receiver_expr) && $receiver_expr =~ /^(?:[A-Za-z_][A-Za-z0-9_]*|array\s*\()/o;
 my $target_symbol = $extract_array_symbol_name->($receiver_expr);
 if (!defined($target_symbol) && defined($receiver_expr) && $receiver_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o) {
  $target_symbol = $1;
 }
 return undef unless defined($target_symbol) && length($target_symbol);

 my $call = $parse_method_function_expr->($call_expr);
 return undef unless $call && ($call->{method} // '') =~ /^(?:push_front|push_back|pop_front|pop_back)$/o;
 my $args = $call->{args} || [];
 return undef if $call->{method} =~ /^push_/o && @$args != 1;
 return undef if $call->{method} =~ /^pop_/o && @$args != 0;

 my $value_expr;
 if ($call->{method} =~ /^push_/o) {
  $value_expr = $trim_action_ir_value->($args->[0]);
  return undef unless defined($value_expr) && length($value_expr);
 }

 return {
  target   => $target_symbol,
  method   => $call->{method},
  value    => $value_expr,
  receiver => $receiver_expr,
 };
}

#------------------------------------------------------------------------------
# Function: _lower_array_end_mutation_method_statement
# Purpose : Lower statement-level receiver-dot array end mutations:
#           `items.push_back(value)`, `items.push_front(value)`,
#           `items.pop_back()`, and `items.pop_front()`.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_array_end_mutation_method_statement {
 my ($expr, $deps) = @_;
 my $ast_lowered = _lower_ast_array_end_mutation_method_statement(
  _parse_method_value_ast_expr($expr, $deps),
  $deps,
 );
 if (defined($ast_lowered) && length($ast_lowered)) {
  _trace_method_decision(
   phase => 'lower_array_end_mutation_method_statement',
   label => 'fluent_chain',
   decision => 'ast_array_end_mutation',
   taken => 1,
   context => {},
  );
  return $ast_lowered;
 }

 my $parsed = _parse_array_end_mutation_method_statement($expr, $deps);
 return undef unless $parsed;

 if ($parsed->{method} eq 'push_back') {
  my $lowered_value = _lower_mutation_slot_value_expr($parsed->{value}, $deps);
  return undef unless defined($lowered_value) && length($lowered_value);
  _trace_method_decision(
   phase => 'lower_array_end_mutation_method_statement',
   label => 'fluent_chain',
   decision => 'push_back_mutation',
   taken => 1,
   context => { target => $parsed->{target} },
  );
  my $binding_symbol = _uniform_binding_target_symbol($parsed->{receiver}, 'array', $deps);
  return _uniform_binding_array_end_expr($binding_symbol, 'push_back', $lowered_value)
   if defined($binding_symbol);
  return 'push @'.$parsed->{target}.', '.$lowered_value;
 }
 if ($parsed->{method} eq 'push_front') {
  my $lowered_value = _lower_mutation_slot_value_expr($parsed->{value}, $deps);
  return undef unless defined($lowered_value) && length($lowered_value);
  _trace_method_decision(
   phase => 'lower_array_end_mutation_method_statement',
   label => 'fluent_chain',
   decision => 'push_front_mutation',
   taken => 1,
   context => { target => $parsed->{target} },
  );
  my $binding_symbol = _uniform_binding_target_symbol($parsed->{receiver}, 'array', $deps);
  return _uniform_binding_array_end_expr($binding_symbol, 'push_front', $lowered_value)
   if defined($binding_symbol);
  return 'unshift @'.$parsed->{target}.', '.$lowered_value;
 }
 if ($parsed->{method} eq 'pop_back') {
  _trace_method_decision(
   phase => 'lower_array_end_mutation_method_statement',
   label => 'fluent_chain',
   decision => 'pop_back_mutation',
   taken => 1,
   context => { target => $parsed->{target} },
  );
  my $binding_symbol = _uniform_binding_target_symbol($parsed->{receiver}, 'array', $deps);
  return _uniform_binding_array_end_expr($binding_symbol, 'pop_back', undef)
   if defined($binding_symbol);
  return 'pop @'.$parsed->{target};
 }
 if ($parsed->{method} eq 'pop_front') {
  _trace_method_decision(
   phase => 'lower_array_end_mutation_method_statement',
   label => 'fluent_chain',
   decision => 'pop_front_mutation',
   taken => 1,
   context => { target => $parsed->{target} },
  );
  my $binding_symbol = _uniform_binding_target_symbol($parsed->{receiver}, 'array', $deps);
  return _uniform_binding_array_end_expr($binding_symbol, 'pop_front', undef)
   if defined($binding_symbol);
  return 'shift @'.$parsed->{target};
 }
 return undef
}

sub _parse_hash_index_assignment_operator_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 return undef unless $trimmed =~ /\G([A-Za-z_][A-Za-z0-9_]*)/gc;
 my $target = $1;
 $trimmed =~ /\G\s*/gc;
 return undef unless substr($trimmed, pos($trimmed) || 0, 1) eq '[';
 pos($trimmed) = (pos($trimmed) || 0) + 1;

 my $key = '';
 my @stack = (']');
 my ($in_single_quote, $in_double_quote, $escape_next) = (0, 0, 0);
 while ((pos($trimmed) || 0) < length($trimmed) && @stack) {
  my $idx = pos($trimmed) || 0;
  my $ch = substr($trimmed, $idx, 1);
  pos($trimmed) = $idx + 1;

  if ($in_single_quote) {
   $key .= $ch;
   if ($escape_next) { $escape_next = 0 }
   elsif ($ch eq '\\') { $escape_next = 1 }
   elsif ($ch eq "'") { $in_single_quote = 0 }
   next;
  }
  if ($in_double_quote) {
   $key .= $ch;
   if ($escape_next) { $escape_next = 0 }
   elsif ($ch eq '\\') { $escape_next = 1 }
   elsif ($ch eq '"') { $in_double_quote = 0 }
   next;
  }
  if ($ch eq "'") {
   $in_single_quote = 1;
   $key .= $ch;
   next;
  }
  if ($ch eq '"') {
   $in_double_quote = 1;
   $key .= $ch;
   next;
  }
  if ($ch eq '(') { push @stack, ')'; $key .= $ch; next; }
  if ($ch eq '[') { push @stack, ']'; $key .= $ch; next; }
  if ($ch eq '{') { push @stack, '}'; $key .= $ch; next; }
  if ($ch eq $stack[-1]) {
   if (@stack == 1) {
    pop @stack;
    last;
   }
   pop @stack;
   $key .= $ch;
   next;
  }
  $key .= $ch;
 }
 return undef if @stack;

 my $after_idx = pos($trimmed) || 0;
 my $after = substr($trimmed, $after_idx);
 return undef unless $after =~ /^\s*=(?!=|>)\s*(.+)$/s;
 my $value = $trim_action_ir_value->($1);
 $key = $trim_action_ir_value->($key);
 return undef unless defined($key) && length($key);
 return undef unless defined($value) && length($value);
 return {
  target => $target,
  key    => $key,
  value  => $value,
 };
}

#------------------------------------------------------------------------------
# Function: _lower_hash_index_assignment_operator_statement
# Purpose : Lower the statement form `meta["key"] = value` to the same direct
#           named-hash mutation emitted for `set_key(meta, "key", value)`.
#           Bare key/RHS identifiers are scoped scalar reads in this mutation
#           key/value slot.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_hash_index_assignment_operator_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $lower_scalar_access_key_expr = $require_dep->('lower_scalar_access_key_expr');

 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $trimmed = $trim_action_ir_value->($expr);
 return undef unless defined($trimmed) && length($trimmed);
 my $ast_lowered = _lower_ast_assignment_operator_statement(
  _parse_method_value_ast_expr($trimmed, $deps),
  $deps,
  'assign_hash_index',
 );
 $ast_lowered = _lower_ast_assignment_operator_statement(
  _parse_method_value_ast_expr($trimmed, $deps),
  $deps,
  'assign_nested_access',
 ) unless defined($ast_lowered) && length($ast_lowered);
 if (defined($ast_lowered) && length($ast_lowered)) {
  _trace_method_decision(
   phase => 'lower_hash_index_assignment_operator_statement',
   label => 'assignment',
   decision => 'ast_hash_or_nested_access_assignment',
   taken => 1,
   context => {},
  );
  return $ast_lowered;
 }

 my $parsed = _parse_hash_index_assignment_operator_statement($expr, $deps);
 return undef unless $parsed;

 my $key_lowered = $lower_scalar_access_key_expr->($parsed->{key});
 return undef unless defined($key_lowered) && length($key_lowered);

 my $value_lowered = _lower_mutation_slot_value_expr($parsed->{value}, $deps);
 return undef unless defined($value_lowered) && length($value_lowered);

 _trace_method_decision(
  phase => 'lower_hash_index_assignment_operator_statement',
  label => 'assignment',
  decision => 'hash_index_assignment_operator',
  taken => 1,
  context => { target => $parsed->{target} },
 );
 return _uniform_binding_hash_index_set_expr($parsed->{target}, $key_lowered, $value_lowered)
}

#------------------------------------------------------------------------------
# Function: _lower_set_key_statement
# Purpose : Lower the statement form `set_key(target, key, value)` to a direct
#           hash-entry mutation. The pure value helper with the same name remains
#           in _lower_method_value_expr and is used when nested in return/source
#           expressions.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_set_key_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');
 my $extract_hash_symbol_name = $require_dep->('extract_hash_symbol_name');
 my $lower_scalar_access_key_expr = $require_dep->('lower_scalar_access_key_expr');
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 my $ast_lowered = _lower_ast_call_statement($expr, 'set_key', $deps);
 if (defined($ast_lowered) && length($ast_lowered)) {
  _trace_method_decision(
   phase => 'lower_set_key_statement',
   label => 'statement',
   decision => 'ast_set_key_statement',
   taken => 1,
   context => {},
  );
  return $ast_lowered;
 }

 my $call = $parse_method_function_expr->($expr);
 return undef unless $call && $call->{method} eq 'set_key';

 my $effective_args = $normalize_method_args_with_optional_scope->($call->{args} || [], 3, 3);
 return undef unless $effective_args;

 my $target_expr = $trim_action_ir_value->($effective_args->[0]);
 my $key_expr = $trim_action_ir_value->($effective_args->[1]);
 my $value_expr = $trim_action_ir_value->($effective_args->[2]);
 return undef unless defined($target_expr) && length($target_expr);
 return undef unless defined($key_expr) && length($key_expr);
 return undef unless defined($value_expr) && length($value_expr);

 my $hash_symbol = $extract_hash_symbol_name->($target_expr);
 return undef unless defined($hash_symbol) && length($hash_symbol);

 my $key_lowered = _lower_eager_block_key_expr($key_expr, $deps);
 $key_lowered = $lower_scalar_access_key_expr->($key_expr)
  unless defined($key_lowered) && length($key_lowered);
 return undef unless defined($key_lowered) && length($key_lowered);

 my $value_lowered = _lower_mutation_slot_value_expr($value_expr, $deps);
 return undef unless defined($value_lowered) && length($value_lowered);

 _trace_method_decision(
  phase => 'lower_set_key_statement',
  label => 'statement',
  decision => 'set_key_statement',
  taken => 1,
  context => { target => $hash_symbol },
 );
 my $binding_symbol = _uniform_binding_target_symbol($target_expr, 'hash', $deps);
 return _uniform_binding_hash_index_set_expr($binding_symbol, $key_lowered, $value_lowered)
  if defined($binding_symbol);
 my $operands = 'my $__ls_set_key_key = '.$key_lowered.'; '
  .'my $__ls_set_key_value = '.$value_lowered.'; ';
 return 'do { '.$operands.'$'.$hash_symbol.'{$__ls_set_key_key} = $__ls_set_key_value }'
}

#------------------------------------------------------------------------------
# Function: _lower_push_statement
# Purpose : Lower explicit value append helper calls for current `push(target, value)`
#           spelling in non-child-call shapes.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_push_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
 return _bind_emission_dependency($cb);
 };
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $extract_array_symbol_name = $require_dep->('extract_array_symbol_name');
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');
 my $lower_primitive_literal_expr = $require_dep->('lower_primitive_literal_expr');

 my $ast_lowered = _lower_ast_call_statement($expr, 'push', $deps);
 if (defined($ast_lowered) && length($ast_lowered)) {
  _trace_method_decision(
   phase => 'lower_push_statement',
   label => 'statement',
   decision => 'ast_push_statement',
   taken => 1,
   context => {},
  );
  return $ast_lowered;
 }

 my $call = $parse_method_function_expr->($expr);
 return undef unless $call && $call->{method} eq 'push';

 my $raw_args = $call->{args} || [];
 my $effective_args;
 # SPEC-FORMAT-TERSE.1.3.2 / .8.3 — preserve child-call precedence for
 # `push(Child, target)` and `push(Child, index)`.
 if (@$raw_args == 2) {
  $effective_args = $raw_args;
 } elsif (@$raw_args == 3) {
  my $scoped_target_expr = $trim_action_ir_value->($raw_args->[1]);
  return undef unless defined($scoped_target_expr) && length($scoped_target_expr);
  return undef unless defined($extract_array_symbol_name->($scoped_target_expr))
                   || $scoped_target_expr =~ /^[A-Za-z_][A-Za-z0-9_]*$/o;
  $effective_args = [ $raw_args->[1], $raw_args->[2] ];
 } else {
  return undef;
 }

 my $first_expr = $trim_action_ir_value->($effective_args->[0]);
 my $second_expr = $trim_action_ir_value->($effective_args->[1]);
 my $second_literal = $lower_primitive_literal_expr->($second_expr);
 if (defined($first_expr) && defined($second_expr)
  && $first_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o
  && $second_expr =~ /^([A-Za-z_][A-Za-z0-9_]*)$/o
  && !defined($second_literal)) {
  return _uniform_binding_ambiguous_push_expr($first_expr, $second_expr)
 }
 return undef unless $effective_args;

 my $target_expr = $trim_action_ir_value->($effective_args->[0]);
 return undef unless defined($target_expr) && length($target_expr);
 my $target_symbol = $extract_array_symbol_name->($target_expr);
 if (!defined($target_symbol) && $target_expr =~ /^(\w+)$/o) {
  $target_symbol = $1;
 }
 return undef unless defined($target_symbol) && length($target_symbol);

 my $value_expr = $trim_action_ir_value->($effective_args->[1]);
 return undef unless defined($value_expr) && length($value_expr);
 my $lowered_value = _lower_method_value_expr($value_expr, $deps);
 $lowered_value = $value_expr unless defined($lowered_value) && length($lowered_value);
 _trace_method_decision(
  phase => 'lower_push_statement',
  label => 'statement',
  decision => 'push_statement',
  taken => 1,
  context => { target => $target_symbol, method => $call->{method} },
 );
 my $binding_symbol = _uniform_binding_target_symbol($target_expr, 'array', $deps);
 return _uniform_binding_array_push_expr($binding_symbol, $lowered_value)
  if defined($binding_symbol);
 return "push \@$target_symbol, $lowered_value"
}

#------------------------------------------------------------------------------
# Function: _lower_regex_subst_statement
# Purpose : Lower regex substitution method helper calls for scalar targets.
# Args    : ($target, $pattern, $replacement, $flags, [$authored], $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_regex_subst_statement {
 my ($target, $pattern, $replacement, $flags, @context) = @_;
 my $deps = pop @context;
 my ($authored) = @context;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $extract_scalar_symbol_name = $require_dep->('extract_scalar_symbol_name');
 my $strip_literal_delimiters = $require_dep->('strip_literal_delimiters');
 my $trim_action_ir_value = $require_dep->('trim_action_ir_value');

 my $symbol = $extract_scalar_symbol_name->($target);
 return undef unless defined $symbol;

 my $pattern_flags = '';
 if ($authored && $pattern =~ m{\A(/(?:\\.|[^/])*/)([A-Za-z]+)\z}s) {
  ($pattern, $pattern_flags) = ($1, $2);
  return undef if $pattern_flags =~ /[^imsx]/;
 }
 my $pattern_raw = $strip_literal_delimiters->($pattern);
 my $replacement_raw = $strip_literal_delimiters->($replacement);
 return undef unless defined($pattern_raw) && defined($replacement_raw);

 $flags = $trim_action_ir_value->($flags // '');
 $flags = '' unless defined $flags;
 return "\$$symbol =~ s{$pattern_raw}{$replacement_raw}$flags" unless $authored;
 $flags =~ s/\A(['"])([A-Za-z]*)\1\z/$2/;
 return undef if $flags =~ /[^gimsxo]/;
 $flags = join '', grep { index($flags.$pattern_flags, $_) >= 0 } qw(g i m s x o);
 $pattern_raw = '(?:)' if $pattern_raw eq '';
 $replacement_raw =~ s{(\\.)|\$0(?![0-9])}{defined($1) ? $1 : '$&'}ges;
 if ($pattern_raw =~ /[{}]/ || $replacement_raw =~ /[{}]/) {
  for ($pattern_raw, $replacement_raw) {
   s{(\\.)|/}{defined($1) ? $1 : '\\/'}ges;
  }
  return "\$$symbol =~ s/$pattern_raw/$replacement_raw/$flags"
 }
 return "\$$symbol =~ s{$pattern_raw}{$replacement_raw}$flags"
}

#------------------------------------------------------------------------------
# Function: _lower_return_undef_statement
# Purpose : Lower `return_undef()` fluent helper calls.
# Args    : ($expr, $deps)
# Returns : Perl statement string or undef
#------------------------------------------------------------------------------
sub _lower_return_undef_statement {
 my ($expr, $deps) = @_;
 my $require_dep = sub {
  my ($name) = @_;
  my $cb = (ref($deps) eq 'HASH') ? $deps->{$name} : undef;
  die "(LinkedSpec::ActionIR::MethodLowering::_require_dep) -E- missing dependency callback '$name'"
   unless ref($cb) eq 'CODE';
  return _bind_emission_dependency($cb);
 };
 my $parse_method_function_expr = $require_dep->('parse_method_function_expr');
 my $normalize_method_args_with_optional_scope = $require_dep->('normalize_method_args_with_optional_scope');

 my $ast_lowered = _lower_ast_call_statement($expr, 'return_undef', $deps);
 return $ast_lowered if defined($ast_lowered) && length($ast_lowered);

 my $call = $parse_method_function_expr->($expr);
 return undef unless $call && $call->{method} eq 'return_undef';

 my $effective_args = $normalize_method_args_with_optional_scope->($call->{args} || [], 0, 0);
 return undef unless $effective_args;
 return 'return undef'
}

1;
