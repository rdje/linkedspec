package LinkedSpec::BootstrapSpec::Core;

use 5.010;
BEGIN {
 require File::Basename;
 my $module_dir = (File::Basename::fileparse(__FILE__))[1];
 my $perl_root = File::Basename::dirname(File::Basename::dirname($module_dir));
 unshift @INC, $perl_root unless grep { defined($_) && $_ eq $perl_root } @INC;
}
use LinkedSpec::OwnerDispatch ();
use LinkedSpec::PerlRuleLabel ();

my $rule_label_token = LinkedSpec::PerlRuleLabel::rule_label_token_pattern();

#------------------------------------------------------------------------------
# Package : LinkedSpec::BootstrapSpec::Core
# Purpose : Hardcoded bootstrap grammar core for `.spec` parsing, including
#           bootstrap regex helper access and method-chain preprocessing.
#------------------------------------------------------------------------------

sub _linkedre_or {
 my (@args) = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedRE');
  return LinkedRE::or(@args)
 })
}

# Keep the original open/close token indices. Skip a complete pattern only
# when a slash starts a literal operand; preserve numeric division calls.
sub _rule_regex_literal_end_at {
 my ($source, $start) = @_;
 my $prefix = substr($source, 0, $start);
 return undef unless $prefix =~ /(?:\A\s*|[\(\[\{,:=~!;?]\s*|\n[ \t]*|(?<![\w\$\@%&:])(?:return|qr|m)\s*)\z/s;
 return undef if _looks_like_slash_symbol_call_at($source, $start);
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::MethodExpr');
  my $end = LinkedSpec::ActionIR::MethodExpr::_slash_literal_end($source, $start);
  return undef unless defined $end;
  my $call_end = LinkedSpec::ActionIR::MethodExpr::_slash_symbol_call_end_at($source, $start);
  # A later rule regex or quoted slash cannot terminate this operand. Keep
  # regex-first interpretation when a complete pattern really ends here.
  if (defined($call_end) && substr($source, $call_end, 1) ne '/') {
   return undef unless substr($source, $end) =~ /\A[ \t]*(?:[,;\)\]\}.#:=+*%<>!&|?\-]|\r?(?:\n|\z))/o;
  }
  return $end
 })
}

sub _next_rule_brace_token {
 my ($string, $dispatch_state) = @_;
 my $info = _linkedre_or($string, $dispatch_state->{brace_scanner_re});
 return undef unless $info;
 if ($info->{index} == 4) {
  my $end = _rule_regex_literal_end_at($$string, pos($$string) - 1);
  pos($$string) = $end if defined $end;
 }
 return $info
}

sub _read_rule_block_end {
 my ($string, $dispatch_state) = @_;
 my $depth = 1;
 while (my $info = _next_rule_brace_token($string, $dispatch_state)) {
  ++$depth if $info->{index} == 0;
  --$depth if $info->{index} == 1;
  return pos($$string) unless $depth;
 }
 return undef
}

sub _linkedre_ored_re {
 my (@args) = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedRE');
  return LinkedRE::oredRE(@args)
 })
}

sub _trim_bootstrap_value {
 my ($value) = @_;
 return undef unless defined $value;
 $value =~ s/^\s*|\s*$//go;
 return $value
}

sub _line_number_for_match {
 my ($string, $info) = @_;
 return undef unless ref($string) eq 'SCALAR' && ref($info) eq 'HASH';
 my $match = defined($info->{match}) ? $info->{match} : '';
 my $end = pos($$string);
 return undef unless defined $end;
 my $start = $end - length($match);
 $start = 0 if $start < 0;
 my $before = substr($$string, 0, $start);
 return 1 + ($before =~ tr/\n//)
}

sub _selector_fields {
 my ($authored) = @_;
 return {
  selector_kind => 'unindexed',
  authored_selector => undef,
  reidx => 0,
 } unless defined($authored) && length($authored);
 return {
  selector_kind => 'numeric',
  authored_selector => 0 + $authored,
  reidx => 0 + $authored,
 } if $authored =~ /\A\d+\z/o;
 return {
  selector_kind => 'named',
  authored_selector => $authored,
  reidx => undef,
 }
}

sub _looks_like_slash_symbol_call_at {
 my ($source, $idx) = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::MethodExpr');
  return LinkedSpec::ActionIR::MethodExpr::_looks_like_slash_symbol_call_at($source, $idx)
 })
}

#------------------------------------------------------------------------------
# Function: _parse_method_call_chain
# Purpose : Parse `.method(args).method2(args2)` chains into ordered call
#           descriptors while preserving nested-parenthesis argument payloads.
# Args    : ($chain)
# Returns : arrayref of { method => ..., args => ... } or undef on parse error
#------------------------------------------------------------------------------
my $METHOD_ARGUMENTS_RE = qr/(?<PAREN>\((?:[^\(\)\"']++|\"(?:\\.|[^\"])*\"|'(?:\\.|[^'])*'|(?&PAREN))*\))/;
my $METHOD_CALL_RE = qr/\G\s*\.\s*(?<method>\w+)(?<args>\s*$METHOD_ARGUMENTS_RE)?/;
my $METHOD_BLOCK_RE = qr/(?<BRACE>\{(?:[^{}\"']++|\"(?:\\.|[^\"])*\"|'(?:\\.|[^'])*'|(?&BRACE))*\})/;
my $BARE_MEMBER_END_RE = qr/(?=#|\r?(?:\n|\z))/;

# Mask only the regex operands already recognized by ActionIR. The view keeps
# character offsets and newlines; all retained arguments come from the source.
sub _method_chain_argument_view {
 my ($source) = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::MethodExpr');
  return LinkedSpec::ActionIR::MethodExpr::_helper_pattern_view($source)
 })
}

sub _parse_method_call_chain_prefix {
 my ($chain) = @_;
 my $view = _method_chain_argument_view($chain);
 my @calls;
 my $end = 0;
 pos($view) = 0;
 while ($view =~ /$METHOD_CALL_RE/gc) {
  my $method = $+{method};
  my $args;
  if (defined $+{args}) {
   $args = substr($chain, $-[2], $+[2] - $-[2]);
   $args =~ s/^\s*\(//o;
   $args =~ s/\)\s*$//o;
  } elsif (substr($view, pos($view)) =~ /\A\s*\(/o) {
   return; # An unfinished list must not become a parameterless method.
  }
  push @calls, {method => $method, args => $args};
  $end = pos($view);
 }
 return (\@calls, $end)
}

sub _parse_method_call_chain {
 my ($chain) = @_;
 return [] unless defined($chain) && length($chain);
 my ($calls, $end) = _parse_method_call_chain_prefix($chain);
 return undef unless defined($calls) && substr($chain, $end) =~ /\A\s*\z/o;
 return $calls
}

# The grammar identifies a fluent head. Capture its complete argument lists
# before rendering, rather than trusting a literal-blind recursive regex span.
sub _capture_method_call_chain {
 my ($info, $string, $line_only) = @_;
 return 0 unless ref($info) eq 'HASH' && ref($string) eq 'SCALAR';
 my $head = $info->{match_hash}{CHAIN};
 my $matched = $info->{match};
 return 0 unless defined($head) && defined($matched) && defined(pos($$string));
 my $offset = index($matched, $head);
 return 0 if $offset < 0;
 my $start = pos($$string) - length($matched);
 my $chain_start = $start + $offset;
 my $source = $$string;
 my ($calls, $length) = _parse_method_call_chain_prefix(substr($source, $chain_start));
 my $line = _line_number_for_match($string, $info) // 1;
 die "Unterminated compact fluent argument list at line $line\n"
  unless defined($calls) && @$calls;
 my $chain_end = $chain_start + $length;
 die "Unexpected closing parenthesis after compact fluent call at line $line\n"
  if substr($source, $chain_end) =~ /\A\s*\)/o;
 my ($block, $end) = (undef, $chain_end);
 pos($source) = $chain_end;
 if ($source =~ /\G(?<BLOCK>\s*$METHOD_BLOCK_RE)/gc) {
  $block = $+{BLOCK};
  $end = pos($source);
 }
 if ($line_only) {
  my $tail = substr($source, $end);
  die "Unsupported bare fluent edge suffix at line $line\n"
   unless $tail =~ /\A([ \t]*)$BARE_MEMBER_END_RE/o;
  $end += length($1);
 }
 $info->{match_hash}{CHAIN} = substr($source, $chain_start, $chain_end - $chain_start);
 $info->{match_hash}{BLOCK} = $block;
 $info->{match_hash}{ATTACHED_METHOD} = defined($block) ? $calls->[-1]{method} : undef;
 $info->{match} = substr($source, $start, $end - $start);
 pos($$string) = $end;
 return 1
}

#------------------------------------------------------------------------------
# Function: _method_chain_return_uses_general_payload
# Purpose : Detect method-chain `.return(...)` payloads that should be emitted
#           as `return(payload)` without implicit scope-label injection.
# Args    : ($args)
# Returns : boolean
#------------------------------------------------------------------------------
sub _method_chain_return_uses_general_payload {
 my ($args) = @_;
 return 0 unless defined $args;
 my $trimmed = _trim_bootstrap_value($args);
 return 0 unless defined($trimmed) && length($trimmed);
 return $trimmed =~ /^(?:\[|\{|\"(?:\\.|[^\"])*\"|'(?:\\.|[^'])*'|-?\d+(?:\.\d+)?|array\s*\(|hash\s*\(|trim\s*\(|lowercase\s*\(|uppercase\s*\(|length\s*\(|replace_substr\s*\(|rm_prefix\s*\(|rm_suffix\s*\(|cat\s*\(|num_abs\s*\(|num_floor\s*\(|num_ceil\s*\(|num_round\s*\(|num_sum\s*\(|num_avg\s*\(|num_median\s*\(|num_range\s*\(|num_add\s*\(|num_sub\s*\(|num_mul\s*\(|num_div\s*\(|num_mod\s*\(|num_clamp\s*\(|num_min\s*\(|num_max\s*\(|abs\s*\(|floor\s*\(|ceil\s*\(|round\s*\(|sum\s*\(|avg\s*\(|median\s*\(|range\s*\(|add\s*\(|sub\s*\(|mul\s*\(|div\s*\(|mod\s*\(|clamp\s*\(|min\s*\(|max\s*\(|starts_with\s*\(|ends_with\s*\(|contains_substr\s*\(|matches\s*\(|coalesce_nonempty\s*\(|is_empty\s*\(|is_nonempty\s*\(|count\s*\(|first\s*\(|last\s*\(|take\s*\(|slice\s*\(|take_last\s*\(|drop_back\s*\(|drop_front\s*\(|concat_arrays\s*\(|split_tagged_records\s*\(|sorted\s*\(|reversed\s*\(|contains\s*\(|index_of\s*\(|count_keys\s*\(|sorted_keys\s*\(|sorted_values\s*\(|has_key\s*\(|merge_hash\s*\(|set_key\s*\(|rename_key\s*\(|drop_keys\s*\(|pick_keys\s*\(|join_values\s*\(|coalesce\s*\(|copy\s*\(|flat_array\s*\(|flat_hash\s*\(|flat\s*\(|(?:capture_slice|capture_slice_len|capture_slice_length|capture_slice_until_cursor|capture_slice_until_cursor_len|capture_take_until_cursor|capture_take_until_cursor_len|capture_take_rest|capture_take_rest_len|capture_take|capture_take_len|capture_rest|capture_rest_len|capture_rest_length|capture_slice_pos|capture_slice_line|capture_slice_col|capture_from_rule_start|capture_len_from_rule_start|capture_from|capture_len_from|capture_until_cursor_from|capture_until_cursor_len_from|capture_take_until_cursor_from|capture_take_until_cursor_len_from|capture_take_rest_from|capture_take_rest_len_from|capture_take_len_from|capture_rest_from|capture_rest_len_from|capture_between|capture_len_between|capture_take_between|capture_take_between_len|entry_text|match_text|entry_group|match_group|entry_groups|match_groups|input_text|input_len|input_slice)\s*\()/o ? 1 : 0
}

sub _method_chain_uses_bare_zero_arg_flow_marker {
 my ($method, $args) = @_;
 return 0 unless defined($method) && $method =~ /^(?:else|endif|default|endcase|endswitch)$/o;
 return 1 unless defined $args;
 my $trimmed = _trim_bootstrap_value($args);
 return (!defined($trimmed) || !length($trimmed)) ? 1 : 0
}

#------------------------------------------------------------------------------
# Function: _render_method_call_chain
# Purpose : Render parsed method-chain calls into semicolon-joined helper-style
#           calls with entry label injected as first argument, optionally
#           preserving an attached block on the final fluent call.
# Args    : ($entry_label, $chain, $attached_block)
# Returns : rendered code string or undef
#------------------------------------------------------------------------------
sub _render_method_call_chain {
 my ($entry_label, $chain, $attached_block) = @_;
 my $calls = _parse_method_call_chain($chain);
 return undef unless $calls && @$calls;
 my $normalized_attached_block = _trim_bootstrap_value($attached_block);
 my @rendered;
 for my $idx (0 .. $#$calls) {
  my $call = $calls->[$idx];
  my $method = $call->{method};
  my $args = $call->{args};
  my $rendered;
  # Keep rendering the whole fluent chain even when a general-payload
  # return(...) appears in the middle of control-flow branch bodies.
  if (_method_chain_uses_bare_zero_arg_flow_marker($method, $args)) {
   $rendered = $method . '()';
  } elsif ($method eq 'return' && _method_chain_return_uses_general_payload($args)) {
   $rendered = $method . '(' . $args . ')';
  } else {
   $rendered = $method . "($entry_label" . ((defined($args) && length($args)) ? ",$args" : '') . ')';
  }
  if (defined($normalized_attached_block) && length($normalized_attached_block) && $idx == $#$calls) {
   $rendered .= ' ' . $normalized_attached_block;
  }
  push @rendered, $rendered;
 }
 return join '; ', @rendered
}

sub _parse_action_edge_targets {
 my ($targets_text) = @_;
 my $trimmed = _trim_bootstrap_value($targets_text);
 return undef unless defined($trimmed) && length($trimmed);

 my @targets;
 pos($trimmed) = 0;
 while ($trimmed =~ /\G\s*($rule_label_token)\s*(?:\[\s*([^\]\s]+)\s*\]\s*)?\s*(?:\||\z)/gc) {
  my ($label, $authored_selector) = ($1, $2);
  return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($label);
  my $selector = _selector_fields($authored_selector);
  push @targets, {
   label => $label,
   %$selector,
  };
 }

 return undef unless @targets;
 return undef unless defined(pos($trimmed)) && pos($trimmed) == length($trimmed);
 return \@targets
}

sub _build_action_edge_entries {
 my ($targets, $code, $descriptor_edge) = @_;
 return undef unless ref($targets) eq 'ARRAY' && @$targets;

 my @entries = map {
  ['ACODE', {
   relabel => $_->{label},
   reidx => $_->{reidx},
   selector_kind => $_->{selector_kind},
   authored_selector => $_->{authored_selector},
   line => ref($descriptor_edge) eq 'HASH' ? $descriptor_edge->{line} : undef,
   code => $code,
   descriptor_edge => {
    %{ref($descriptor_edge) eq 'HASH' ? $descriptor_edge : {}},
    target => $_->{label},
    regex_index => $_->{reidx},
    selector_kind => $_->{selector_kind},
    authored_selector => $_->{authored_selector},
   },
  }]
 } @$targets;

 return @entries == 1 ? $entries[0] : \@entries
}

#------------------------------------------------------------------------------
# Function: _parse_optional_attached_if_clause_tail
# Purpose : Parse trailing attached `elseif(...) { ... }` / `else { ... }`
#           clauses that continue an attached-block fluent `if(...)` chain.
# Args    : ($string_ref, $start_pos)
# Returns : ($tail_text, $new_pos)
#------------------------------------------------------------------------------
sub _parse_optional_attached_if_clause_tail {
 my ($string_ref, $start_pos) = @_;
 return ('', $start_pos) unless ref($string_ref) eq 'SCALAR' && defined $start_pos;

 my $source = $$string_ref;
 my $source_len = length($source);
 my $pos = $start_pos;
 my $tail = '';
 my $else_seen = 0;
 my $needs_explicit_endif = 0;

 my $skip_ws = sub {
  my ($scan_pos) = @_;
  ++$scan_pos while $scan_pos < $source_len && substr($source, $scan_pos, 1) =~ /\s/o;
  return $scan_pos
 };

 my $parse_balanced = sub {
  my ($scan_pos, $open, $close) = @_;
  return (undef, $scan_pos) unless $scan_pos < $source_len && substr($source, $scan_pos, 1) eq $open;

  if ($open eq '(') {
   my $view = _method_chain_argument_view($source);
   pos($view) = $scan_pos;
   return (undef, $scan_pos) unless $view =~ /\G$METHOD_ARGUMENTS_RE/gc;
   my $end = pos($view);
   return (substr($source, $scan_pos, $end - $scan_pos), $end);
  }

  my $depth = 0;
  my $in_single_quote = 0;
  my $in_double_quote = 0;
  my $in_slash_quote = 0;
  my $slash_escape_next = 0;
  my $escape_next = 0;

  for (my $idx = $scan_pos; $idx < $source_len; ++$idx) {
   my $char = substr($source, $idx, 1);

   if ($in_slash_quote) {
    if ($slash_escape_next) {
     $slash_escape_next = 0;
    } elsif ($char eq '\\') {
     $slash_escape_next = 1;
    } elsif ($char eq '/') {
     $in_slash_quote = 0;
    }
    next;
   }

   if ($in_single_quote) {
    if ($escape_next) {
     $escape_next = 0;
    } elsif ($char eq '\\') {
     $escape_next = 1;
    } elsif ($char eq "'") {
     $in_single_quote = 0;
    }
    next;
   }

   if ($in_double_quote) {
    if ($escape_next) {
     $escape_next = 0;
    } elsif ($char eq '\\') {
     $escape_next = 1;
    } elsif ($char eq '"') {
     $in_double_quote = 0;
    }
    next;
   }

   if ($char eq "'") {
    $in_single_quote = 1;
    next;
   }
   if ($char eq '"') {
    $in_double_quote = 1;
    next;
   }
   if ($char eq '/') {
    my $prefix = substr($source, $scan_pos, $idx - $scan_pos);
    $prefix =~ s/\s+$//o;
    if (!length($prefix) && !_looks_like_slash_symbol_call_at($source, $idx)) {
     $in_slash_quote = 1;
     $slash_escape_next = 0;
     next;
    }
   }

   if ($char eq $open) {
    ++$depth;
    next;
   }

   next unless $char eq $close;
   --$depth if $depth > 0;
   return (substr($source, $scan_pos, $idx - $scan_pos + 1), $idx + 1) if $depth == 0;
  }

  return (undef, $scan_pos)
 };

 my $parse_method_stmt = sub {
  my ($scan_pos) = @_;
  $scan_pos = $skip_ws->($scan_pos);
  return (undef, $scan_pos) if $scan_pos >= $source_len;

  if (substr($source, $scan_pos, 1) eq '.') {
   ++$scan_pos;
   $scan_pos = $skip_ws->($scan_pos);
  }

  return (undef, $scan_pos) unless substr($source, $scan_pos) =~ /\A(?<method>\w+)/o;
  my $method = $+{method};
  my $stmt_start = $scan_pos;
  $scan_pos += length($method);
  my $has_paren = 0;
  my $has_block = 0;

  my $next_pos = $skip_ws->($scan_pos);
  if ($next_pos < $source_len && substr($source, $next_pos, 1) eq '(') {
   my ($segment, $segment_end) = $parse_balanced->($next_pos, '(', ')');
   return (undef, $stmt_start) unless defined $segment;
   $scan_pos = $segment_end;
   $has_paren = 1;
   $next_pos = $skip_ws->($scan_pos);
  }

  if ($next_pos < $source_len && substr($source, $next_pos, 1) eq '{') {
   my ($segment, $segment_end) = $parse_balanced->($next_pos, '{', '}');
   return (undef, $stmt_start) unless defined $segment;
   $scan_pos = $segment_end;
   $has_block = 1;
  }

  my $text = _trim_bootstrap_value(substr($source, $stmt_start, $scan_pos - $stmt_start));
  return (undef, $stmt_start) unless defined($text) && length($text);

  return ({
   text      => $text,
   method    => $method,
   has_paren => $has_paren,
   has_block => $has_block,
  }, $scan_pos)
 };

 my $is_if_clause_boundary = sub {
  my ($stmt) = @_;
  return 0 unless ref($stmt) eq 'HASH';
  my $method = $stmt->{method} // '';
  return ($method eq 'elseif' || $method eq 'elif' || $method eq 'else' || $method eq 'otherwise' || $method eq 'endif') ? 1 : 0
 };

 while (1) {
  my ($head_stmt, $head_end) = $parse_method_stmt->($pos);
  last unless $head_stmt;

  my $head_method = $head_stmt->{method} // '';
  last unless $head_method eq 'elseif' || $head_method eq 'elif' || $head_method eq 'else' || $head_method eq 'otherwise';

  return ('', $start_pos) if $else_seen;
  $else_seen = 1 if $head_method eq 'else' || $head_method eq 'otherwise';

  $tail .= "\n" if length($tail);
  $tail .= $head_stmt->{text};
  $pos = $head_end;

  next if $head_stmt->{has_block};

  $needs_explicit_endif = 1;
  while (1) {
   my ($body_stmt, $body_end) = $parse_method_stmt->($pos);
   last if $body_stmt && $is_if_clause_boundary->($body_stmt);
   last unless $body_stmt;
   $tail .= "\n" . $body_stmt->{text};
   $pos = $body_end;
  }
 }

 if ($needs_explicit_endif) {
  my ($end_stmt, $end_pos) = $parse_method_stmt->($pos);
  if ($end_stmt && ($end_stmt->{method} // '') eq 'endif') {
   $tail .= "\n" if length($tail);
   $tail .= $end_stmt->{text};
   $pos = $end_pos;
  }
 }

 return ($tail, $pos)
}

sub _build_bootstrap_node_type_map {
 return {
  '&' => 'AND',
  '|' => 'OR',
  '+' => 'REP_PLUS',
  '*' => 'REP_STAR',
  '?' => 'REP_OPT'
 }
}

sub _parse_group_mode {
 my ($mode) = @_;
 return undef unless defined $mode;
 if ($mode =~ /\AOR\z/o) {
  return {
   node_type => 'REP_OR_EXPLICIT',
   rep_min   => 1,
   rep_max   => 10**9,
  }
 }
 if ($mode =~ /\AOR\+\z/o) {
  return {
   node_type => 'REP_OR_PLUS',
   rep_min   => 1,
   rep_max   => 10**9,
  }
 }
 if ($mode =~ /\AAND\+\z/o) {
  return {
   node_type => 'REP_AND_PLUS',
   rep_min   => 1,
   rep_max   => 10**9,
  }
 }
 if ($mode =~ /\AAND\z/o) {
  return {
   node_type => 'AND_EXPLICIT',
  }
 }
 return undef unless $mode =~ /\A(?<KIND>OR|AND)\s*\{\s*(?<BODY>[^}]*)\s*\}\z/o;

 my $kind = $+{KIND};
 my $body = $+{BODY};
 my ($rep_min, $rep_max);

 if ($body =~ /\A\s*(?<COUNT>\d+)\s*\z/o) {
  $rep_min = $+{COUNT};
  $rep_max = $+{COUNT};
 } elsif ($body =~ /\A\s*(?<MIN>\d*)\s*,\s*(?<MAX>\d*)\s*\z/o) {
  return undef unless length($+{MIN}) || length($+{MAX});
  $rep_min = length($+{MIN}) ? $+{MIN} : 0;
  $rep_max = length($+{MAX}) ? $+{MAX} : 10**9;
 } else {
  return undef
 }

 return undef if $rep_max < $rep_min;

 return {
  node_type => $kind eq 'AND' ? 'REP_AND_BOUNDED' : 'REP_OR_BOUNDED',
  rep_min   => 0 + $rep_min,
  rep_max   => 0 + $rep_max,
 }
}

sub _parse_entry_label_token {
 my ($text, $ctx) = @_;
 return undef unless defined $text;
 return undef unless ref($ctx) eq 'HASH';
 return undef unless $text =~ /\A(?<LABEL>$rule_label_token)\s*(?<COLON>::|:)\s*(?<MODE>(?:[&|\+\*\?]|OR(?:\+|\s*\{[^}]+\})?|AND(?:\+|\s*\{[^}]+\})?)?)\z/o;

 my ($label, $colons, $mode) = @+{qw/LABEL COLON MODE/};
 return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($label);
 my $target = $colons eq '::' ? '_INITIAL' : '';
 my $node_type = 'default';
 my ($rep_min, $rep_max);

 if (defined($mode) && length($mode)) {
  if (exists $ctx->{node_type}{$mode}) {
   $node_type = $ctx->{node_type}{$mode};
  } else {
   my $group_mode = _parse_group_mode($mode);
   return undef unless ref($group_mode) eq 'HASH';
   $node_type = $group_mode->{node_type};
   $rep_min = $group_mode->{rep_min};
   $rep_max = $group_mode->{rep_max};
  }
 }

 return {
  label     => $label,
  target    => $target,
  node_type => $node_type,
  rep_min   => $rep_min,
  rep_max   => $rep_max,
 }
}

sub _dispatch_curly_brace_handler {
 my ($ctx, $minfo, $rule_descriptors, $string, $dispatch_state) = @_;
 my $brace_rule_idx = $ctx->{bootstrap_rule_index}{CURLY_BRACE};
 return undef unless defined $brace_rule_idx;
 return undef unless ref($rule_descriptors->[$brace_rule_idx]) eq 'HASH';
 return undef unless ref($rule_descriptors->[$brace_rule_idx]{handler}) eq 'CODE';
 return &{$rule_descriptors->[$brace_rule_idx]{handler}}($minfo, $rule_descriptors, $string, $dispatch_state)
}

sub _build_spec_root_rule {
 my ($ctx) = @_;
 return {
  id => 'SPEC_ROOT',
  tags => { root => 1 },
  handler => sub {
   my ($rule_descriptors, $string, $dispatch_state) = @_;
   my $regex_source_tokens = $dispatch_state->{regex_source_tokens};
   my $lifecycle_source_tokens = $dispatch_state->{lifecycle_source_tokens};
   my @specentry;
   my @specs;
   while (1) {
    my $minfo = _linkedre_or($string, $dispatch_state->{start_token_re});
    unless($minfo) {
     push @specs, [@specentry] if @specentry;
     return [@specs]
    }

    my $dispatch_idx = $dispatch_state->{start_rule_dispatch}[$$minfo{index}];
    return undef unless defined $dispatch_idx;
    my $rule_descriptor = $rule_descriptors->[$dispatch_idx];
    my $capture_regex = $regex_source_tokens && $rule_descriptor->{id} =~ /\A(?:NAMED_)?RE_PATTERN\z/;
    my $capture_lifecycle = $lifecycle_source_tokens && $rule_descriptor->{tags}{lifecycle_member};

    my ($token_start, $token_end);
    if ($capture_regex || $capture_lifecycle) {
     $token_end = pos($$string);
     $token_start = $token_end - length($$minfo{match});
    }
    my $retv = $rule_descriptor->{handler}->($minfo, $rule_descriptors, $string, $dispatch_state);
    return undef unless $retv;
    my $rule_label = $dispatch_state->{current_rule_label};
    if ($capture_regex && defined $rule_label) {
     push @{$regex_source_tokens->{$rule_label}}, {
      start => $token_start,
      end => $token_end,
      pattern => $retv->[0] eq 'RE_SLOT' ? $retv->[1]{pattern} : $retv->[1],
     };
    }
    if ($capture_lifecycle && defined $rule_label) {
     my $end = pos($$string);
     my $source = substr($$string, $token_start, $end - $token_start);
     my ($indent) = $source =~ /\A([ \t]*)/;
     my ($padding) = $source =~ /([ \t]*)\z/;
     my ($marker) = $retv->[0] =~ /\A(.+)CODE\z/;
     push @{$lifecycle_source_tokens->{$rule_label}}, {
      start => $token_start + length($indent), end => $end - length($padding), marker => $marker,
     };
    }

    my @ret_entries = ref($$retv[0]) eq 'ARRAY' ? @$retv : ($retv);
    for my $entry (@ret_entries) {
     next if $$entry[0] eq 'COMMENT';
     if ($$entry[0] =~ /ELABEL/o) {
      if (@specentry) {
       push @specs, [@specentry];
       @specentry = ($entry)
      } else {
       push @specentry, $entry;
      }
     } else {
      push @specentry, $entry;
     }
    }

   }
  },
 }
}

sub _build_entry_label_rule {
 my ($ctx) = @_;
 return {
  id => 'ENTRY_LABEL',
  tags => { start_token => 1 },
  re=> [qr/${rule_label_token}[ \t]*::?[ \t]*(?:(?:&|\||\+|\*|\?|OR(?:\+|[ \t]*\{[^}]+\})?|AND(?:\+|[ \t]*\{[^}]+\})?)|(?!(?:OR|AND)\b))/o],
  handler=> sub {
   my ($info, $rule_descriptors, $string, $dispatch_state) = @_;
   my $parsed = _parse_entry_label_token($$info{match}, $ctx);
   return undef unless ref($parsed) eq 'HASH';

   $dispatch_state->{current_rule_label} = $parsed->{label};
   my $entry = [
    "ELABEL$parsed->{target}",
    $parsed->{label},
    $parsed->{node_type},
    $parsed->{rep_min},
    $parsed->{rep_max},
   ];

   # Only this cursor is eligible for a bare member on the header line.
   my $header_end = pos($$string);
   my $member = _linkedre_or($string, $dispatch_state->{header_bare_re}, 'consume');
   unless ($member) {
    pos($$string) = $header_end;
    return $entry;
   }
   my $handler = $dispatch_state->{header_bare_handlers}[$member->{index}];
   my $bare = $handler->($member, $rule_descriptors, $string, $dispatch_state);
   return $bare ? [$entry, $bare] : undef
  },
 }
}

sub _build_named_re_pattern_rule {
 return {
  id => 'NAMED_RE_PATTERN',
  tags => { start_token => 1 },
  re => [qr/(?<NAME>[^ \t=#\r\n{}()\[\]\/"']+)[ \t]*=[ \t]*\/(?<PATTERN>(?:\\.|[^\/\\])*?)(?<!\\)\//o],
  handler => sub {
   my ($info, undef, $string) = @_;
   return ['RE_SLOT', {
    name => $$info{match_hash}{NAME},
    pattern => $$info{match_hash}{PATTERN},
    line => _line_number_for_match($string, $info),
   }]
  },
 }
}

sub _build_re_pattern_rule {
 return {
  id => 'RE_PATTERN',
  tags => { start_token => 1 },
  re=> [qr/(?<!\\)\/.+?(?<!\\)\//o],
  handler=> sub {
   my ($info) = @_;
   $$info{match} =~ s/^\/|\/$//g;
   return ['RE', $$info{match}]
  },
 }
}

sub _build_capture_gaps_rule {
 return {
  id => 'CAPTURE_GAPS',
  tags => { start_token => 1 },
  re => [qr/(?m:^[ \t]*\@capture_gaps[ \t]*(?=\r?$))/o],
  handler => sub {
   my ($info, undef, $string) = @_;
   return ['CAPTURE_GAPS', {
    line => _line_number_for_match($string, $info),
   }]
  },
 }
}

sub _build_action_code_block_rule {
 my ($ctx) = @_;
 return {
  id => 'ACTION_CODE_BLOCK',
  tags => { start_token => 1 },
  re=> [qr/->\s*(?<TARGETS>(?:$rule_label_token\s*(?:\[\s*[^\]\s]+\s*\]\s*)?)(?:\s*\|\s*$rule_label_token\s*(?:\[\s*[^\]\s]+\s*\]\s*)?)*)\s*\{/o, qr/\}/o],
  handler=> sub {
   my ($info, $rule_descriptors, $string, $dispatch_state) = @_;

   my $line = _line_number_for_match($string, $info);
   my $ipos = pos($$string);
   my $targets = _parse_action_edge_targets($$info{match_hash}{TARGETS});
   return undef unless ref($targets) eq 'ARRAY' && @$targets;

   while (1) {
    my $minfo = _next_rule_brace_token($string, $dispatch_state);
    return undef unless $minfo;

    if ($$minfo{index} == 1) {
     return _build_action_edge_entries(
      $targets,
      substr($$string, $ipos, pos($$string) - $ipos - 1),
      {
       ownership => 'action',
       block => 1,
       fluent => undef,
       source_form => 'explicit',
       line => $line,
      },
     )
    } elsif ($$minfo{index} == 0) {
     _dispatch_curly_brace_handler($ctx, $minfo, $rule_descriptors, $string, $dispatch_state);
    } else {
    }
   }
  },
 }
}

sub _build_method_empty_action_code_block_rule {
 return {
  id => 'METHOD_EMPTY_ACTION_CODE_BLOCK',
  tags => { start_token => 1 },
  re=> [qr/->\s*(?<ENTRY_LABEL>$rule_label_token)\s*(?:\[\s*(?<SELECTOR>[^\]\s]+)\s*\]\s*)?(?<CHAIN>\s*\.\s*\w+)/o],
  handler=> sub {
   my ($info, undef, $string) = @_;
   my $entry_label = $$info{match_hash}{ENTRY_LABEL};
   return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($entry_label);
   return undef unless _capture_method_call_chain($info, $string, 0);
   my $line = _line_number_for_match($string, $info);
   my ($authored_selector, $chain, $block) = @{$$info{match_hash}}{qw/SELECTOR CHAIN BLOCK/};
   my $selector = _selector_fields($authored_selector);
   my $code = _render_method_call_chain($entry_label, $chain, $block);
   return undef unless defined $code;
   my $calls = _parse_method_call_chain($chain);
   if ($calls && @$calls && defined($block) && length($block)) {
    my $tail_method = $calls->[-1]{method} || '';
    if ($tail_method eq 'if' || $tail_method eq 'i' || $tail_method eq 'when') {
     my ($tail, $new_pos) = _parse_optional_attached_if_clause_tail($string, pos($$string));
     if (defined($tail) && length($tail)) {
      $code .= "\n" . $tail;
      pos($$string) = $new_pos;
     }
    }
   }
   return ['ACODE', {
    relabel => $entry_label,
    reidx => $selector->{reidx},
    selector_kind => $selector->{selector_kind},
    authored_selector => $selector->{authored_selector},
    code => $code,
    descriptor_edge => {
     ownership => 'action',
     target => $entry_label,
     regex_index => $selector->{reidx},
     selector_kind => $selector->{selector_kind},
     authored_selector => $selector->{authored_selector},
     block => defined($block) && length($block) ? 1 : 0,
     fluent => $chain,
     attached_method => $info->{match_hash}{ATTACHED_METHOD},
     source_form => 'explicit',
     line => $line,
    },
   }]
  },
 }
}

sub _build_empty_action_code_block_rule {
 return {
  id => 'EMPTY_ACTION_CODE_BLOCK',
  tags => { start_token => 1 },
  re=> [qr/->\s*(?<ENTRY_LABEL>$rule_label_token)(?:\s*\[\s*(?<SELECTOR>[^\]\s]+)\s*\])?/o],
  handler=> sub {
   my ($info, undef, $string) = @_;

   my ($entry_label, $authored_selector) = @{$$info{match_hash}}{qw/ENTRY_LABEL SELECTOR/};
   return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($entry_label);
   my $selector = _selector_fields($authored_selector);
   return ['ACODE', {
    relabel => $entry_label,
    reidx => $selector->{reidx},
    selector_kind => $selector->{selector_kind},
    authored_selector => $selector->{authored_selector},
    code => "call($entry_label)",
    descriptor_edge => {
     ownership => 'action',
     target => $entry_label,
     regex_index => $selector->{reidx},
     selector_kind => $selector->{selector_kind},
     authored_selector => $selector->{authored_selector},
     block => 0,
     fluent => undef,
     source_form => 'explicit',
     line => _line_number_for_match($string, $info),
    },
   }]
  },
 }
}

sub _build_non_action_code_block_rule {
 my ($ctx) = @_;
 return {
  id => 'NON_ACTION_CODE_BLOCK',
  tags => { start_token => 1, lifecycle_member => 1 },
  re=> [qr/(?m:(?:^[ \t]*)?(?:I|LS|LE|LX|E|EX|IT)\s*\{)/o, qr/\}/o],
  handler=> sub {
   my ($info, $rule_descriptors, $string, $dispatch_state) = @_;

   my $line = _line_number_for_match($string, $info);
   my $match_end = pos($$string);
   my $ipos = pos($$string);
   my ($type) = $$info{match} =~ /(\w+)/o;
   my $match_start = $match_end - length($$info{match}) + index($$info{match}, $type);

   while (1) {
    my $minfo = _next_rule_brace_token($string, $dispatch_state);
    return undef unless $minfo;

    if ($$minfo{index} == 1) {
     my $source_end = pos($$string);
     return [
      "${type}CODE",
      substr($$string, $ipos, $source_end - $ipos - 1),
      {
       marker => $type,
       source_form => 'explicit',
       source => substr($$string, $match_start, $source_end - $match_start),
       line => $line,
      },
     ]
    } elsif ($$minfo{index} == 0) {
     _dispatch_curly_brace_handler($ctx, $minfo, $rule_descriptors, $string, $dispatch_state);
    } else {
    }
   }
 },
}
}

sub _build_standalone_i_code_block_rule {
 my ($ctx) = @_;
 return {
  id => 'STANDALONE_I_CODE_BLOCK',
  tags => { start_token => 1, lifecycle_member => 1 },
  re => [qr/\{/o, qr/\}/o],
  handler => sub {
   my ($info, $rule_descriptors, $string, $dispatch_state) = @_;

   my $line = _line_number_for_match($string, $info);
   my $match_end = pos($$string);
   my $match_start = $match_end - length($$info{match});
   my $ipos = $match_end;

   while (1) {
    my $minfo = _next_rule_brace_token($string, $dispatch_state);
    return undef unless $minfo;

    if ($$minfo{index} == 1) {
     my $source_end = pos($$string);
     return [
      'ICODE',
      substr($$string, $ipos, $source_end - $ipos - 1),
      {
       marker => 'I',
       source_form => 'bare',
       source => substr($$string, $match_start, $source_end - $match_start),
       line => $line,
      },
     ]
    } elsif ($$minfo{index} == 0) {
     _dispatch_curly_brace_handler($ctx, $minfo, $rule_descriptors, $string, $dispatch_state);
    } else {
    }
   }
  },
 }
}

sub _build_comment_rule {
 return {
  id => 'COMMENT',
  tags => { start_token => 1 },
  re=> [qr/[ \t]*#.*/o],
  handler=> sub {return ['COMMENT']},
 }
}

sub _build_blind_call_code_block_rule {
 my ($ctx) = @_;
 return {
  id => 'BLIND_CALL_CODE_BLOCK',
  tags => { start_token => 1 },
  re=> [qr/=>\s*(?<CALL>$rule_label_token)\s*\{/o, qr/\}/o],
  handler=> sub {
   my ($info, $rule_descriptors, $string, $dispatch_state) = @_;

   my $ipos = pos($$string);
   my $call = $$info{match_hash}{CALL};
   return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($call);

   while (1) {
    my $minfo = _next_rule_brace_token($string, $dispatch_state);
    return undef unless $minfo;

    if ($$minfo{index} == 1) {
     return ['BCODE', {
      call => $call,
      code => "\$$dispatch_state->{current_rule_label} = call($call);\n".substr($$string, $ipos, pos($$string) - $ipos - 1),
      descriptor_edge => {
       ownership => 'blind',
       target => $call,
       regex_index => undef,
       block => 1,
       fluent => undef,
       source_form => 'explicit',
      },
     }]
    } elsif ($$minfo{index} == 0) {
     _dispatch_curly_brace_handler($ctx, $minfo, $rule_descriptors, $string, $dispatch_state);
    } else {
    }
   }
  },
 }
}

sub _build_method_empty_blind_code_block_rule {
 return {
  id => 'METHOD_EMPTY_BLIND_CODE_BLOCK',
  tags => { start_token => 1 },
  re=> [qr/=>\s*(?<CALL>$rule_label_token)(?<CHAIN>\s*\.\s*\w+)/o],
  handler=> sub {
   my ($info, undef, $string, $dispatch_state) = @_;
   my $call = $$info{match_hash}{CALL};
   return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($call);
   return undef unless _capture_method_call_chain($info, $string, 0);
   my $line = _line_number_for_match($string, $info);
   my ($chain, $block) = @{$$info{match_hash}}{qw/CHAIN BLOCK/};
   my $code = _render_method_call_chain($dispatch_state->{current_rule_label}, $chain, $block);
   return undef unless defined $code;
   my $calls = _parse_method_call_chain($chain);
   if ($calls && @$calls && defined($block) && length($block)) {
    my $tail_method = $calls->[-1]{method} || '';
    if ($tail_method eq 'if' || $tail_method eq 'i' || $tail_method eq 'when') {
     my ($tail, $new_pos) = _parse_optional_attached_if_clause_tail($string, pos($$string));
     if (defined($tail) && length($tail)) {
      $code .= "\n" . $tail;
      pos($$string) = $new_pos;
     }
    }
   }
   return ['BCODE', {
    call => $call,
    code => "\$$dispatch_state->{current_rule_label} = call($call);\n" . $code,
    descriptor_edge => {
     ownership => 'blind',
     target => $call,
     regex_index => undef,
     block => defined($block) && length($block) ? 1 : 0,
     fluent => $chain,
     attached_method => $info->{match_hash}{ATTACHED_METHOD},
     source_form => 'explicit',
     line => $line,
    },
   }]
  },
 }
}

sub _build_split_like_code_rule {
 return {
  id => 'SPLIT_LIKE_CODE',
  tags => { start_token => 1 },
  re=> [qr/@\s*(?:(?:capture_slice|capture_from_here|move_pos)\b|mark\s*\(\s*(?<MARK>\w+)\s*\))/o],
  handler=> sub {
   my ($info, undef, $string) = @_;
   my $mark = $info->{match_hash}{MARK};
   return (defined($mark) && length($mark))
    ? ['MARK_POS', {name => $mark, line => _line_number_for_match($string, $info)}]
    : ['MOVE_POS', {line => _line_number_for_match($string, $info)}]
  },
 }
}

sub _build_empty_blind_code_block_rule {
 return {
  id => 'EMPTY_BLIND_CODE_BLOCK',
  tags => { start_token => 1 },
  re=> [qr/=>\s*(?<CALL>$rule_label_token)/o],
  handler=> sub {
   my ($info, undef, undef, $dispatch_state) = @_;

   my $call = $$info{match_hash}{CALL};
   return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($call);
   return ['BCODE', {
    call => $call,
    code => "\$$dispatch_state->{current_rule_label} = call($call)",
    descriptor_edge => {
     ownership => 'blind',
     target => $call,
     regex_index => undef,
     block => 0,
     fluent => undef,
     source_form => 'explicit',
    },
   }]
  },
 }
}

sub _build_method_empty_non_action_code_block_rule {
 return {
  id => 'METHOD_EMPTY_NON_ACTION_CODE_BLOCK',
  tags => { start_token => 1, lifecycle_member => 1 },
  re=> [qr/(?m:(?:^[ \t]*)?)(?<TYPE>I|LS|LE|LX|E|EX|IT)(?<CHAIN>\s*\.\s*\w+)/o],
  handler=> sub {
   my ($info, undef, $string, $dispatch_state) = @_;
   return undef unless _capture_method_call_chain($info, $string, 0);
   my ($type, $chain, $block) = @{$$info{match_hash}}{qw/TYPE CHAIN BLOCK/};
   my $code = _render_method_call_chain($dispatch_state->{current_rule_label}, $chain, $block);
   return undef unless defined $code;
   my $calls = _parse_method_call_chain($chain);
   if ($calls && @$calls && defined($block) && length($block)) {
    my $tail_method = $calls->[-1]{method} || '';
    if ($tail_method eq 'if' || $tail_method eq 'i' || $tail_method eq 'when') {
     my ($tail, $new_pos) = _parse_optional_attached_if_clause_tail($string, pos($$string));
     if (defined($tail) && length($tail)) {
      $code .= "\n" . $tail;
      pos($$string) = $new_pos;
     }
    }
   }
   return ["${type}CODE", $code]
  },
 }
}

sub _build_empty_non_action_code_block_rule {
 return {
  id => 'EMPTY_NON_ACTION_CODE_BLOCK',
  tags => { start_token => 1, lifecycle_member => 1 },
  re => [qr/(?m:^[ \t]*(?<TYPE>I|LS|LE|LX|E|EX|IT)[ \t]*(?=\r?$))/o],
  handler => sub {
   my ($info) = @_;
   return ["$$info{match_hash}{TYPE}CODE", '']
  },
 }
}

sub _bare_edge_targets_from_text {
 my ($targets_text) = @_;
 my $targets = _parse_action_edge_targets($targets_text);
 return undef unless defined $targets;
 return [map { +{
  label => $_->{label},
  index => $_->{selector_kind} eq 'unindexed' ? undef : $_->{reidx},
  selector_kind => $_->{selector_kind},
  authored_selector => $_->{authored_selector},
 } } @$targets];
}

sub _build_bare_edge_block_rule {
 my $member_re = qr/[ \t]*(?<TARGETS>$rule_label_token[ \t]*(?:\[[ \t]*[^\]\s]+[ \t]*\][ \t]*)?(?:[ \t]*\|[ \t]*$rule_label_token[ \t]*(?:\[[ \t]*[^\]\s]+[ \t]*\][ \t]*)?)*)[ \t]*\{/o;
 return {
  id => 'BARE_EDGE_BLOCK',
  tags => { start_token => 1 },
  re => [qr/^$member_re/m],
  header_bare_re => $member_re,
  handler => sub {
   my ($info, undef, $string, $dispatch_state) = @_;
   my $start = pos($$string) - length($info->{match});
   my $open_end = pos($$string);
   my $line = _line_number_for_match($string, $info);
   my $end = _read_rule_block_end($string, $dispatch_state);
   return undef unless defined $end;
   my $tail = substr($$string, $end);
   die "Unsupported bare rule block remainder at line $line\n"
    unless $tail =~ /\A([ \t]*)$BARE_MEMBER_END_RE/o;
   my $spaces = length($1);
   $info->{match_hash}{BLOCK} = substr($$string, $open_end - 1, $end - $open_end + 1);
   $info->{match} = substr($$string, $start, $end + $spaces - $start);
   pos($$string) = $end + $spaces;
   my $targets = _bare_edge_targets_from_text($$info{match_hash}{TARGETS});
   return undef unless ref($targets) eq 'ARRAY' && @$targets;
   $_->{line} = $line for @$targets;
   my $block = $$info{match_hash}{BLOCK};
   $block =~ s/^\{//o;
   $block =~ s/\}$//o;
   my $target = $targets->[0]{label};
   return ['BARE_EDGE', {
    targets => $targets,
    source_form => 'bare',
    has_block => 1,
    fluent => undef,
    action_code => $block,
    blind_code => "\$$dispatch_state->{current_rule_label} = call($target);\n" . $block,
   }]
  },
 }
}

sub _build_bare_edge_fluent_rule {
 my $member_re = qr/[ \t]*(?<TARGET>$rule_label_token)[ \t]*(?:\[[ \t]*(?<SELECTOR>[^\]\s]+)[ \t]*\][ \t]*)?(?<CHAIN>\s*\.\s*\w+)/o;
 return {
  id => 'BARE_EDGE_FLUENT',
  tags => { start_token => 1 },
  re => [qr/^$member_re/m],
  header_bare_re => $member_re,
  handler => sub {
   my ($info, undef, $string, $dispatch_state) = @_;
   my $target = $$info{match_hash}{TARGET};
   return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($target);
   return undef unless _capture_method_call_chain($info, $string, 1);
   my ($authored_selector, $chain, $block) = @{$$info{match_hash}}{qw/SELECTOR CHAIN BLOCK/};
   my $selector = _selector_fields($authored_selector);
   my $action_code = _render_method_call_chain($target, $chain, $block);
   my $blind_tail = _render_method_call_chain($dispatch_state->{current_rule_label}, $chain, $block);
   return undef unless defined($action_code) && defined($blind_tail);
   return ['BARE_EDGE', {
    targets => [{
     label => $target,
     index => $selector->{selector_kind} eq 'unindexed' ? undef : $selector->{reidx},
     selector_kind => $selector->{selector_kind},
     authored_selector => $selector->{authored_selector},
     line => _line_number_for_match($string, $info),
    }],
    source_form => 'bare',
    has_block => defined($block) && length($block) ? 1 : 0,
    fluent => $chain,
    attached_method => $info->{match_hash}{ATTACHED_METHOD},
    action_code => $action_code,
    blind_code => "\$$dispatch_state->{current_rule_label} = call($target);\n" . $blind_tail,
   }]
  },
 }
}

sub _build_bare_edge_plain_rule {
 my $member_re = qr/[ \t]*(?<TARGET>$rule_label_token)[ \t]*(?:\[[ \t]*(?<SELECTOR>[^\]\s]+)[ \t]*\][ \t]*)?[ \t]*$BARE_MEMBER_END_RE/o;
 return {
  id => 'BARE_EDGE_PLAIN',
  tags => { start_token => 1 },
  re => [qr/^$member_re/m],
  header_bare_re => $member_re,
  handler => sub {
   my ($info, undef, $string, $dispatch_state) = @_;
   my ($target, $authored_selector) = @{$$info{match_hash}}{qw/TARGET SELECTOR/};
   return undef unless LinkedSpec::PerlRuleLabel::is_rule_label($target);
   my $selector = _selector_fields($authored_selector);
   return ['BARE_EDGE', {
    targets => [{
     label => $target,
     index => $selector->{selector_kind} eq 'unindexed' ? undef : $selector->{reidx},
     selector_kind => $selector->{selector_kind},
     authored_selector => $selector->{authored_selector},
     line => _line_number_for_match($string, $info),
    }],
    source_form => 'bare',
    has_block => 0,
    fluent => undef,
    action_code => "call($target)",
    blind_code => "\$$dispatch_state->{current_rule_label} = call($target)",
   }]
  },
 }
}

sub _build_curly_brace_rule {
 my ($ctx) = @_;
 return {
  id => 'CURLY_BRACE',
  tags => { start_token => 1, brace_scanner => 1 },
  re=> [qr/(?<!\\)\{/o, qr/(?<!\\)\}/o,
   qr/(?<!\\)"(?:\\.|[^"\\])*"/o, qr/(?<!\\)'(?:\\.|[^'\\])*'/o,
   qr/\//o, qr/\#[^\r\n]*/o],
  handler=> sub {
   my ($info, $rule_descriptors, $string, $dispatch_state) = @_;

   my $ipos = pos($$string);

   while (1) {
    my $minfo = _next_rule_brace_token($string, $dispatch_state);
    return undef unless $minfo;

    if ($$minfo{index} == 1) {
     return 1
    } elsif ($$minfo{index} == 0)  {
     _dispatch_curly_brace_handler($ctx, $minfo, $rule_descriptors, $string, $dispatch_state);
    } else {
    }
   }
  },
 }
}

sub _build_bootstrap_rule_descriptors {
 my ($ctx) = @_;
 return [
  _build_spec_root_rule($ctx),
  _build_entry_label_rule($ctx),
  _build_named_re_pattern_rule(),
  _build_re_pattern_rule(),
  _build_action_code_block_rule($ctx),
  _build_method_empty_action_code_block_rule(),
  _build_empty_action_code_block_rule(),
  _build_non_action_code_block_rule($ctx),
  _build_method_empty_non_action_code_block_rule(),
  _build_empty_non_action_code_block_rule(),
  _build_bare_edge_block_rule(),
  _build_bare_edge_fluent_rule(),
  _build_bare_edge_plain_rule(),
  _build_comment_rule(),
  _build_blind_call_code_block_rule($ctx),
  _build_method_empty_blind_code_block_rule(),
  _build_capture_gaps_rule(),
  _build_split_like_code_rule(),
  _build_empty_blind_code_block_rule(),
  _build_standalone_i_code_block_rule($ctx),
  _build_curly_brace_rule($ctx),
 ]
}

sub _build_bootstrap_dispatch_metadata {
 my ($rule_descriptors) = @_;

 my %bootstrap_rule_index = map {
  my $id = $rule_descriptors->[$_]{id};
  defined $id ? ($id => $_) : ()
 } 0 .. $#$rule_descriptors;

 for my $required_rule_id (qw/SPEC_ROOT CURLY_BRACE/) {
  die "(LinkedSpec.pm) -E- Missing required bootstrap rule id '$required_rule_id'"
   unless defined $bootstrap_rule_index{$required_rule_id};
 }

 my @start_token_res;
 my @start_rule_dispatch;
 my @header_bare_res;
 my @header_bare_handlers;
 for my $idx (0 .. $#$rule_descriptors) {
  my $rule = $rule_descriptors->[$idx];
  next unless ref($rule) eq 'HASH';
  next unless exists $rule->{tags} && ref($rule->{tags}) eq 'HASH' && $rule->{tags}{start_token};
  next unless exists $rule->{re} && ref($rule->{re}) eq 'ARRAY' && @{$rule->{re}};
  push @start_token_res, $rule->{re}[0];
  push @start_rule_dispatch, $idx;
  if (my $member_re = $rule->{header_bare_re}) {
   push @header_bare_res, qr/(?![ \t]*(?:I|LS|LE|LX|E|EX|IT)(?!\w))$member_re/;
   push @header_bare_handlers, $rule->{handler};
  }
 }

 die "(LinkedSpec.pm) -E- Bootstrap start-token registry is empty"
  unless @start_token_res && @start_rule_dispatch;

 my @brace_scanner_res = ();
 if (defined $bootstrap_rule_index{CURLY_BRACE}
     && exists $rule_descriptors->[$bootstrap_rule_index{CURLY_BRACE}]{re}
     && ref($rule_descriptors->[$bootstrap_rule_index{CURLY_BRACE}]{re}) eq 'ARRAY') {
  @brace_scanner_res = @{$rule_descriptors->[$bootstrap_rule_index{CURLY_BRACE}]{re}};
 }

 my $dispatch_state = {
  start_token_re      => _linkedre_ored_re(@start_token_res),
  start_rule_dispatch => \@start_rule_dispatch,
  header_bare_re      => _linkedre_ored_re(@header_bare_res),
  header_bare_handlers => \@header_bare_handlers,
  brace_scanner_re    => _linkedre_ored_re(@brace_scanner_res),
  current_rule_label  => undef,
 };

 return (\%bootstrap_rule_index, $dispatch_state);
}

#------------------------------------------------------------------------------
# Function: build_bootstrap_spec
# Purpose : Build and return the hardcoded bootstrap grammar descriptor and its
#           bootstrap rule index plus parser dispatch state.
# Args    : none
# Returns : ($rule_descriptors, $bootstrap_rule_index_ref, $dispatch_state)
#------------------------------------------------------------------------------
sub build_bootstrap_spec {
 my $ctx = {
  bootstrap_rule_index => {},
  node_type => _build_bootstrap_node_type_map(),
 };

 my $rule_descriptors = _build_bootstrap_rule_descriptors($ctx);
 my ($bootstrap_rule_index_ref, $dispatch_state) = _build_bootstrap_dispatch_metadata($rule_descriptors);
 %{$ctx->{bootstrap_rule_index}} = %$bootstrap_rule_index_ref;

 return ($rule_descriptors, $bootstrap_rule_index_ref, $dispatch_state)
}

1;
