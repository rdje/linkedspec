#------------------------------------------------------------------------------
# Package: LinkedSpec::HandlerVariantEmitter
# Purpose: Generate Perl source strings for each handler variant (AND, OR, REP,
#          and their acode/bcode/combination shapes).  Extracted from SpecEntry.pm
#          to keep the variant builders in one focused module.
#
# All functions here produce HandlerIR nodes (hashref-based ASTs) that describe
# handler structure — loop type, match expression, dispatch style, lifecycle slot
# placement — without raw Perl source strings.  _emit_handler_perl() consumes
# HandlerIR nodes to generate the final Perl source.
#
# =head1 HandlerIR Structure
#
#   {
#     kind       => 'default' | 'and_bcode' | 'and_single_acode' | 'and_acode_seq'
#                 | 'or_bcode' | 'or_acode' | 'rep_bcode' | 'rep_and_bcode'
#                 | 'rep_and_acode' | 'rep_acode',
#     label      => '<rule_label>',
#     cursor_policy => 'seek' | 'consume',
#
#     # Lifecycle code bodies (strings from ActionIR lowering)
#     preamble   => '<icode>;',         # I-block (Initial) — code executed when the handler is first entered
#     lxcode     => '<lxcode>;',        # Loop eXit — no-match / failure path
#     lscode     => '<lscode>;',        # Loop Start — after successful match
#     lecode     => '<lecode>;',        # Loop End — before collection / return
#     ecode      => '<ecode>;',         # End — exhaustion / final return
#     excode     => '<excode>;',        # EXit — REP loop exhaustion fallback
#     itcode     => '<itcode>;',        # ITeration — REP per-iteration collection
#
#     # Dispatch (raw refs — emitter builds the if/elsif dispatch strings)
#     acodes_ref => [ '<acode_0>', '<acode_1>', ... ],
#     bcodes_ref => { call1 => '<bcode>', ... },
#     bcalls_ref => [ 'call1', 'call2', ... ],
#
#     # Repetition bounds (only for REP_* variants; undef for others)
#     rep_min => undef | int,
#     rep_max => undef | int,
#   }
#
# =head1 Variant Kinds
#
#   default          while(1) loop, LinkedRE::or match, acode if/elsif dispatch
#   and_bcode        foreach call loop, bcode if/elsif dispatch
#   and_single_acode single match, index==0 check, acode if/elsif dispatch
#   and_acode_seq    while(idx<N) loop, LinkedRE::or + index check, acode dispatch
#   or_bcode         foreach call loop, first-match-wins bcode dispatch
#   or_acode         single match, no index check, acode if/elsif dispatch
#   rep_bcode        while(1) + rep bounds, inner OR_BCODE as coderef
#   rep_and_bcode    while(1) + rep bounds, inner AND_BCODE as coderef
#   rep_and_acode    while(1) + rep bounds, inner AND_ACODE as coderef
#   rep_acode        while(1) + rep bounds, LinkedRE::or + acode dispatch
#
# =head1 Emitter Contract
#
#   _emit_handler_perl($ir) takes a HandlerIR hashref and returns the identical
#   Perl source string that the old inline builders used to produce.  The emitter
#   is the single source of truth for Perl code generation; variant builders only
#   make structural decisions (which kind, what the match expression is, which
#   lifecycle slots are active).
#------------------------------------------------------------------------------
package LinkedSpec::HandlerVariantEmitter;

use 5.010;
use B ();
use LinkedSpec::PerlRuleLabel ();

# REP node-type min/max bounds (used by _resolve_rep_bounds)
my $rep_nodes_minmax = {
    REP_PLUS    => [1, 10**9],
    REP_STAR    => [0, 10**9],
    REP_OPT     => [0, 1],
    REP_OR_PLUS => [1, 10**9],
};

#------------------------------------------------------------------------------
# Function: _resolve_rep_bounds
# Purpose : Resolve min/max repetition bounds from node type or explicit args.
#------------------------------------------------------------------------------
sub _resolve_rep_bounds {
    my (%args) = @_;
    my $node_type = $args{node_type};
    my $rep_min   = $args{rep_min};
    my $rep_max   = $args{rep_max};

    if (defined($rep_min) || defined($rep_max)) {
        $rep_min = defined($rep_min) ? $rep_min : 0;
        $rep_max = defined($rep_max) ? $rep_max : 10**9;
        return ($rep_min, $rep_max);
    }

    return unless defined($node_type) && exists $rep_nodes_minmax->{$node_type};
    return @{$rep_nodes_minmax->{$node_type}};
}

#===========================================================================
# HandlerIR variant builders — return hashref AST, NOT Perl source strings
#===========================================================================

#------------------------------------------------------------------------------
# _build_default_handler_variant — while(1) loop with LinkedRE::or + acode dispatch.
#------------------------------------------------------------------------------
sub _build_default_handler_variant {
    my (%args) = @_;
    my $acodes_ref = $args{acodes_ref};
    my $has_acodes = ref($acodes_ref) eq 'ARRAY' && @$acodes_ref;
    my $local_regexes = $args{local_regexes};
    return undef unless $has_acodes || $args{lifecycle_only_body} || $local_regexes;
    # Other rule modes can use this handler as a dispatch fallback.
    my $ecode = ($args{node_type} // 'default') eq 'default' ? ($args{ecode} // '') : '';
    my $ir = {
        kind       => 'default',
        label      => $args{label},
        cursor_policy => $args{cursor_policy} // 'seek',
        preamble   => $args{preamble}   // '',
        lxcode     => $args{lxcode}     // '',
        lscode     => $args{lscode}     // '',
        lecode     => $args{lecode}     // '',
        ecode      => $ecode,
        acodes_ref => $acodes_ref,
        capture_gaps => $args{capture_gaps} ? 1 : 0,
    };
    if ($args{lifecycle_only_body}) {
        $ir->{excode} = $args{excode} // '';
        $ir->{empty_body_phases} = [qw(lscode excode lxcode ecode)];
    } elsif ($local_regexes) {
        $ir->{local_regexes} = $local_regexes;
        $ir->{excode} = $args{excode} // '';
        $ir->{itcode} = $args{itcode} // '';
    }
    return $ir;
}

#------------------------------------------------------------------------------
# _build_and_bcode_sequence_body — foreach call loop with bcode dispatch.
#------------------------------------------------------------------------------
sub _build_and_bcode_sequence_body {
    my (%args) = @_;
    my $bcodes_ref = $args{bcodes_ref};
    my $bcalls_ref = $args{bcalls_ref};
    return undef unless ref($bcodes_ref) eq 'HASH' && keys %$bcodes_ref;
    return undef unless ref($bcalls_ref) eq 'ARRAY' && @$bcalls_ref;
    my $ir = {
        kind       => 'and_bcode',
        label      => $args{label},
        preamble   => $args{preamble} // '',
        lxcode     => $args{lxcode}   // '',
        lecode     => $args{lecode}   // '',
        ecode      => $args{ecode}    // '',
        bcodes_ref => $bcodes_ref,
        bcalls_ref => $bcalls_ref,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    # Optional fields for AND rules that also have a regex + per-regex I-block:
    # REs (for match expression) and and_icode (IMATCH bridge + return->assignment).
    $ir->{REs} = $args{REs} if ref($args{REs}) eq 'ARRAY' && @{$args{REs}};
    $ir->{cursor_policy} = $args{cursor_policy} if defined($args{cursor_policy});
    $ir->{and_icode} = $args{and_icode} if defined($args{and_icode}) && length($args{and_icode});
    return $ir;
}

sub _build_and_bcode_variant {
    my (%args) = @_;
    return _build_and_bcode_sequence_body(%args);
}

#------------------------------------------------------------------------------
# _build_and_single_acode_variant — single match, index==0 check, acode dispatch.
# Accepts optional 'and_icode' — per-regex I-block code that runs after regex match
# with return→assignment applied, before edge acode dispatch.
#------------------------------------------------------------------------------
sub _build_and_single_acode_variant {
    my (%args) = @_;
    my $acodes_ref = $args{acodes_ref};
    my $and_icode  = $args{and_icode};
    return undef unless (ref($acodes_ref) eq 'ARRAY' && @$acodes_ref)
                     || defined($and_icode) || $args{structural_and_lifecycle};
    my $ir = {
        kind       => 'and_single_acode',
        label      => $args{label},
        cursor_policy => $args{cursor_policy} // 'seek',
        preamble   => $args{preamble} // '',
        lxcode     => $args{lxcode}   // '',
        lscode     => $args{lscode}   // '',
        lecode     => $args{lecode}   // '',
        ecode      => $args{ecode}    // '',
        acodes_ref => $acodes_ref,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    $ir->{and_icode} = $and_icode if defined($and_icode);
    $ir->{structural_and_lifecycle} = 1 if $args{structural_and_lifecycle};
    $ir->{required_slot_mode} = $args{required_slot_mode}
        if defined($args{required_slot_mode});
    return $ir;
}

#------------------------------------------------------------------------------
# _build_and_acode_sequence_body — sequential index matching for AND+acode.
#------------------------------------------------------------------------------
sub _build_and_acode_sequence_body {
    my (%args) = @_;
    my $acodes_ref  = $args{acodes_ref};
    my $acode_count = $args{acode_count};
    return undef unless ref($acodes_ref) eq 'ARRAY';
    return undef unless @$acodes_ref
        || (ref($args{and_icode_slots}) eq 'ARRAY' && @{$args{and_icode_slots}})
        || $args{structural_and_lifecycle};
    return undef unless defined($acode_count) && $acode_count >= 0;
    my $ir = {
        kind        => 'and_acode_seq',
        label       => $args{label},
        cursor_policy => $args{cursor_policy} // 'seek',
        preamble    => $args{preamble} // '',
        lxcode      => $args{lxcode}   // '',
        lscode      => $args{lscode}   // '',
        lecode      => $args{lecode}   // '',
        ecode       => $args{ecode}    // '',
        acodes_ref  => $acodes_ref,
        acode_count => $acode_count,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    $ir->{required_slot_mode} = $args{required_slot_mode}
        if defined($args{required_slot_mode});
    $ir->{required_slot_count} = $args{required_slot_count}
        if defined($args{required_slot_count});
    $ir->{acode_dispatch_indices} = [@{$args{acode_dispatch_indices}}]
        if ref($args{acode_dispatch_indices}) eq 'ARRAY';
    $ir->{and_icode_slots} = [map { { %$_ } } @{$args{and_icode_slots}}]
        if ref($args{and_icode_slots}) eq 'ARRAY' && @{$args{and_icode_slots}};
    $ir->{structural_and_lifecycle} = 1 if $args{structural_and_lifecycle};
    return $ir;
}

sub _build_and_acode_variant {
    my (%args) = @_;
    return _build_and_acode_sequence_body(%args);
}

#------------------------------------------------------------------------------
# _build_or_bcode_choice_body — first-match-wins loop over bcalls.
#------------------------------------------------------------------------------
sub _build_or_bcode_choice_body {
    my (%args) = @_;
    my $bcodes_ref = $args{bcodes_ref};
    my $bcalls_ref = $args{bcalls_ref};
    return undef unless ref($bcodes_ref) eq 'HASH' && keys %$bcodes_ref;
    return undef unless ref($bcalls_ref) eq 'ARRAY' && @$bcalls_ref;
    my $ir = {
        kind       => 'or_bcode',
        label      => $args{label},
        preamble   => $args{preamble} // '',
        lxcode     => $args{lxcode}   // '',
        ecode      => $args{ecode}    // '',
        bcodes_ref => $bcodes_ref,
        bcalls_ref => $bcalls_ref,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    return $ir;
}

#------------------------------------------------------------------------------
# _build_or_acode_variant — single match, no index check, acode dispatch.
#------------------------------------------------------------------------------
sub _build_or_acode_variant {
    my (%args) = @_;
    my $acodes_ref = $args{acodes_ref};
    my $has_acodes = ref($acodes_ref) eq 'ARRAY' && @$acodes_ref;
    return undef unless $has_acodes || $args{local_regexes};
    my $entry_only_indices = $args{entry_only_acode_indices} // [];
    if (!$args{has_rule_end} && @$entry_only_indices) {
        # A child call as the last Perl expression would become the parent's result.
        $acodes_ref = [@$acodes_ref];
        for my $index (@$entry_only_indices) {
            $acodes_ref->[$index] .= ";\n    undef";
        }
    }
    my $ir = {
        kind       => 'or_acode',
        label      => $args{label},
        cursor_policy => $args{cursor_policy} // 'seek',
        preamble   => $args{preamble} // '',
        lxcode     => $args{lxcode}   // '',
        acodes_ref => $acodes_ref,
        entry_regexes => $args{entry_regexes},
        dependency_refs => $args{dependency_refs},
    };
    if ($args{has_rule_end}) {
        $ir->{has_rule_end} = 1;
        $ir->{ecode} = $args{ecode} // '';
        $ir->{lecode} = $args{lecode} // '';
    }
    $ir->{local_regexes} = $args{local_regexes} if $args{local_regexes};
    return $ir;
}

sub _build_or_bcode_variant {
    my (%args) = @_;
    return _build_or_bcode_choice_body(%args);
}

#------------------------------------------------------------------------------
# _build_rep_bcode_variant — repeat loop with min/max, bcode choice body.
#------------------------------------------------------------------------------
sub _build_rep_bcode_variant {
    my (%args) = @_;
    my ($min, $max) = _resolve_rep_bounds(%args);
    if (!defined($min) || !defined($max)) {
        my $node_type = $args{node_type} // '';
        if ($node_type eq 'default') {
            ($min, $max) = (1, 10**9);
        }
    }
    return undef unless defined $min && defined $max;
    my $bcodes_ref = $args{bcodes_ref};
    my $bcalls_ref = $args{bcalls_ref};
    return undef unless ref($bcodes_ref) eq 'HASH' && keys %$bcodes_ref;
    return undef unless ref($bcalls_ref) eq 'ARRAY' && @$bcalls_ref;
    my $ir = {
        kind       => 'rep_bcode',
        label      => $args{label},
        preamble   => $args{preamble} // '',
        excode     => $args{excode}   // '',
        ecode      => $args{ecode}    // '',
        itcode     => $args{itcode}   // '',
        bcodes_ref => $bcodes_ref,
        bcalls_ref => $bcalls_ref,
        rep_min    => $min,
        rep_max    => $max,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    return $ir;
}

#------------------------------------------------------------------------------
# _build_rep_and_bcode_variant — repeat loop with min/max, and bcode sequence.
#------------------------------------------------------------------------------
sub _build_rep_and_bcode_variant {
    my (%args) = @_;
    my ($min, $max) = _resolve_rep_bounds(%args);
    return undef unless defined $min && defined $max;
    my $bcodes_ref = $args{bcodes_ref};
    my $bcalls_ref = $args{bcalls_ref};
    return undef unless ref($bcodes_ref) eq 'HASH' && keys %$bcodes_ref;
    return undef unless ref($bcalls_ref) eq 'ARRAY' && @$bcalls_ref;
    my $ir = {
        kind       => 'rep_and_bcode',
        label      => $args{label},
        preamble   => $args{preamble} // '',
        excode     => $args{excode}   // '',
        ecode      => $args{ecode}    // '',
        itcode     => $args{itcode}   // '',
        bcodes_ref => $bcodes_ref,
        bcalls_ref => $bcalls_ref,
        rep_min    => $min,
        rep_max    => $max,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    return $ir;
}

#------------------------------------------------------------------------------
# _build_rep_and_acode_variant — repeat loop with min/max, and acode sequence.
#------------------------------------------------------------------------------
sub _build_rep_and_acode_variant {
    my (%args) = @_;
    my ($min, $max) = _resolve_rep_bounds(%args);
    return undef unless defined $min && defined $max;
    my $acodes_ref = $args{acodes_ref};
    return undef unless ref($acodes_ref) eq 'ARRAY'
        && (@$acodes_ref || $args{structural_and_lifecycle});
    my $ir = {
        kind        => 'rep_and_acode',
        label       => $args{label},
        cursor_policy => $args{cursor_policy} // 'seek',
        preamble    => $args{preamble} // '',
        lscode      => $args{lscode}   // '',
        lecode      => $args{lecode}   // '',
        lxcode      => $args{lxcode}   // '',
        excode      => $args{excode}   // '',
        ecode       => $args{ecode}    // '',
        itcode      => $args{itcode}   // '',
        acodes_ref  => $acodes_ref,
        acode_count => scalar(@$acodes_ref),
        rep_min     => $min,
        rep_max     => $max,
        structural_and_lifecycle => $args{structural_and_lifecycle} ? 1 : 0,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    $ir->{required_slot_mode} = $args{required_slot_mode}
        if defined($args{required_slot_mode});
    $ir->{required_slot_count} = $args{required_slot_count}
        if defined($args{required_slot_count});
    $ir->{acode_dispatch_indices} = [@{$args{acode_dispatch_indices}}]
        if ref($args{acode_dispatch_indices}) eq 'ARRAY';
    return $ir;
}

#------------------------------------------------------------------------------
# _build_rep_acode_variant — repeat loop with min/max, acode dispatch.
#------------------------------------------------------------------------------
sub _build_rep_acode_variant {
    my (%args) = @_;
    my $acodes_ref = $args{acodes_ref};
    return undef unless ref($acodes_ref) eq 'ARRAY' && (@$acodes_ref || $args{local_regexes});
    my ($min, $max) = _resolve_rep_bounds(%args);
    return undef unless defined $min && defined $max;
    my $ir = {
        kind       => 'rep_acode',
        label      => $args{label},
        cursor_policy => $args{cursor_policy} // 'seek',
        preamble   => $args{preamble} // '',
        lscode     => $args{lscode}   // '',
        lecode     => $args{lecode}   // '',
        excode     => $args{excode}   // '',
        ecode      => $args{ecode}    // '',
        itcode     => $args{itcode}   // '',
        acodes_ref => $acodes_ref,
        local_regexes => $args{local_regexes},
        entry_regexes => $args{entry_regexes},
        dependency_refs => $args{dependency_refs},
        entry_only_acode_indices => $args{entry_only_acode_indices},
        rep_min    => $min,
        rep_max    => $max,
        capture_gaps => $args{capture_gaps} ? 1 : 0,
    };
    $ir->{storage_name} = $args{storage_name}
        if defined($args{storage_name}) && $args{storage_name} ne $args{label};
    return $ir;
}

#===========================================================================
# Emitter helpers — build Perl source fragments from HandlerIR fields
#===========================================================================

#------------------------------------------------------------------------------
# Function: _linkedre_or_expr
# Purpose : Build the LinkedRE::or(...) call expression for a given rule label.
#------------------------------------------------------------------------------
sub _linkedre_or_expr {
    my (%args) = @_;
    my $key = LinkedSpec::PerlRuleLabel::source_key($args{label});
    my $cursor_policy = defined($args{cursor_policy}) && length($args{cursor_policy})
        ? $args{cursor_policy}
        : 'seek';
    return $cursor_policy eq 'consume'
        ? "LinkedRE::or(\$STRING, \$\$descr{dependency_regex_map}{$key}, 'consume', \$info)"
        : "LinkedRE::or(\$STRING, \$\$descr{dependency_regex_map}{$key}, \$info)";
}

sub _linkedre_local_choice_expr {
    my ($ir) = @_;
    my $cursor_policy = _quote_perl_string($ir->{cursor_policy});
    my $regexes = join(', ', map { B::perlstring("$_") } @{$ir->{local_regexes}});
    return "do { use feature 'state'; "
        . "state \$__ls_local_regex = LinkedRE::oredRE(map { qr/\$_/ } ($regexes)); "
        . "LinkedRE::or(\$STRING, \$__ls_local_regex, $cursor_policy, \$info) }";
}

sub _linkedre_entry_choice_expr {
    my ($ir, $entry_index) = @_;
    my $label = _quote_perl_string($ir->{label});
    my $cursor_policy = _quote_perl_string($ir->{cursor_policy});
    my $regexes = join(', ', map { B::perlstring("$_") } @{$ir->{entry_regexes}});
    my $no_action = scalar @{$ir->{acodes_ref}};
    my @dispatch = ($no_action) x @{$ir->{entry_regexes}};
    my $refs = $ir->{dependency_refs};
    # Equal choices use the first authored action for the exact slot.
    for my $action (reverse 0 .. $#$refs) {
        my $ref = $refs->[$action];
        next unless $ref->{label} eq $ir->{label};
        $dispatch[$ref->{idx}] = $action;
    }
    my $dispatch_indices = join(', ', @dispatch);
    my $consume_index = $ir->{kind} eq 'rep_acode' ? "$entry_index = 0; " : '';
    return "do { use feature 'state'; "
        . "state \$__ls_entry_regexes = [map { qr/\$_/ } ($regexes)]; "
        . "my \$slot = $entry_index; $consume_index"
        . "LinkedRE::match_slot(\$STRING, \$__ls_entry_regexes->[\$slot], "
        . "($dispatch_indices)[\$slot], $label, $label, \$slot, $cursor_policy, \$info) }";
}

sub _choice_match_source {
    my ($ir) = @_;
    my $ordinary_match = $ir->{local_regexes}
        ? _linkedre_local_choice_expr($ir) : _linkedre_or_expr(%$ir);
    return ('', $ordinary_match, undef) unless $ir->{entry_regexes};

    my $entry_index = _private_handler_variable($ir, '__ls_pending_entry_slot');
    my $initialization = "my $entry_index = LinkedSpec::RecognitionTransactionRuntime::entry_regex_index("
        . '$__ls_recognition_invocation);';
    my $entry_match = _linkedre_entry_choice_expr($ir, $entry_index);
    return ($initialization, "$entry_index ? $entry_match : $ordinary_match", $entry_index);
}

sub _dependency_ref_expr {
    my (%args) = @_;
    my $key = LinkedSpec::PerlRuleLabel::source_key($args{label});
    my $index_expr = $args{index_expr};
    return '(exists($$descr{dependency_slot_map})'
        . ' ? $$descr{dependency_slot_map}{' . $key . '}[' . $index_expr . ']'
        . ' : $$descr{spec}{' . $key . '}{dependency_refs}[' . $index_expr . '])';
}

sub _linkedre_required_slot_expr {
    my (%args) = @_;
    my $label = $args{label};
    my $index_expr = $args{index_expr};
    my $cursor_policy = defined($args{cursor_policy}) && length($args{cursor_policy})
        ? $args{cursor_policy}
        : 'consume';
    my $dependency_ref = _dependency_ref_expr(label => $label, index_expr => $index_expr);
    my $slot_re = '($$required_slot{re}'
        . ' // $$descr{spec}{$$required_slot{label}}{re}[$$required_slot{idx}])';
    return 'do { my $required_slot = ' . $dependency_ref
        . '; LinkedRE::match_slot($STRING, ' . $slot_re . ', ' . $index_expr . ', '
        . _quote_perl_string($label)
        . ', $$required_slot{label}, $$required_slot{idx}, '
        . _quote_perl_string($cursor_policy)
        . ', $info) }';
}

sub _linkedre_local_structural_slot_expr {
    my (%args) = @_;
    my $label = $args{label};
    my $key = LinkedSpec::PerlRuleLabel::source_key($label);
    my $index_expr = $args{index_expr};
    my $cursor_policy = defined($args{cursor_policy}) && length($args{cursor_policy})
        ? $args{cursor_policy}
        : 'consume';
    my $slot_re = '(exists($$descr{dependency_slot_map})'
        . ' ? $$descr{dependency_slot_map}{' . $key . '}[' . $index_expr . ']{re}'
        . ' : $$descr{spec}{' . $key . '}{re}[' . $index_expr . '])';
    return 'LinkedRE::match_slot($STRING, ' . $slot_re . ', ' . $index_expr . ', '
        . _quote_perl_string($label) . ', ' . _quote_perl_string($label) . ', '
        . $index_expr . ', ' . _quote_perl_string($cursor_policy) . ', $info)';
}

sub _slot_identity_condition {
    my (%args) = @_;
    my $label = $args{label};
    my $index_expr = $args{index_expr};
    my $dependency_ref = _dependency_ref_expr(label => $label, index_expr => $index_expr);
    return 'do { my $required_slot = ' . $dependency_ref
        . '; LinkedRE::assert_slot_identity($minfo, '
        . _quote_perl_string($label)
        . ', ' . $index_expr
        . ', $$required_slot{label}, $$required_slot{idx}) }';
}

sub _local_structural_slot_identity_condition {
    my (%args) = @_;
    my $label = $args{label};
    my $index_expr = $args{index_expr};
    return 'LinkedRE::assert_slot_identity($minfo, '
        . _quote_perl_string($label) . ', ' . $index_expr . ', '
        . _quote_perl_string($label) . ', ' . $index_expr . ')';
}

sub _slot_selection_observation_and_trace {
    my (%args) = @_;
    my $selection_role = $args{selection_role};
    my $target_rule_expr;
    my $regex_index_expr;
    if ($args{local_regexes}) {
        $target_rule_expr = _quote_perl_string($args{label});
        $regex_index_expr = '$$minfo{index}';
    } elsif ($selection_role eq 'ordered_required') {
        $target_rule_expr = '$$minfo{target_rule}';
        $regex_index_expr = '$$minfo{regex_index}';
    } else {
        my $dependency_ref = _dependency_ref_expr(
            label => $args{label},
            index_expr => '$$minfo{index}',
        );
        $target_rule_expr = $dependency_ref . '->{label}';
        $regex_index_expr = $dependency_ref . '->{idx}';
    }
    my $observation = ($args{indent} // '')
        . 'LinkedSpec::RuntimeSemanticObservation::emit_slot_selected('
        . '$descr, rule_label => ' . _quote_perl_string($args{label})
        . ', target_rule => ' . $target_rule_expr
        . ', regex_index => ' . $regex_index_expr
        . ', position => pos($$STRING));' . "\n";
    my $trace = _trace_branch_statement(
        enabled => $args{enabled},
        indent => $args{indent},
        label => $args{label},
        handler_kind => $args{handler_kind},
        branch => 'regex_slot_selected',
        taken_expr => '1',
        meta => [
            [ selection_role => _quote_perl_string($selection_role) ],
            [ target_rule => $target_rule_expr ],
            [ regex_index => $regex_index_expr ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "compiled_structural_slot" }',
    );
    return $observation . $trace;
}

sub _choice_slot_observation_and_trace {
    my ($ir, $indent) = @_;
    my %args = (
        enabled => _trace_branches_enabled($ir),
        indent => $indent,
        label => $ir->{label},
        handler_kind => $ir->{kind},
    );
    my $ordinary = _slot_selection_observation_and_trace(
        %args, selection_role => 'choice', local_regexes => $ir->{local_regexes},
    );
    return $ordinary unless $ir->{entry_regexes};

    my $pinned = _slot_selection_observation_and_trace(%args, selection_role => 'ordered_required');
    return "if (exists \$\$minfo{regex_index}) {\n$pinned$indent} else {\n$ordinary$indent}\n";
}

#------------------------------------------------------------------------------
# Function: _build_acodes_dispatch_block
# Purpose : Build the if/elsif dispatch block for per-regex acode entries.
#------------------------------------------------------------------------------
sub _build_acodes_dispatch_block {
    my ($acodes_ref, %args) = @_;
    return '' unless ref($acodes_ref) eq 'ARRAY' && @$acodes_ref;
    my $trace_enabled = $args{trace_enabled} ? 1 : 0;
    my $label = $args{label};
    my $handler_kind = $args{handler_kind};
    my $match_index_expr = $args{match_index_expr} // '$$minfo{index}';
    my $once   = 0;
    my $idx    = 0;
    my $acodes = '';
    foreach my $acode (@$acodes_ref) {
        my $expected_idx = ref($args{dispatch_indices}) eq 'ARRAY'
            && defined($args{dispatch_indices}->[$idx])
            ? $args{dispatch_indices}->[$idx]
            : $idx;
        ++$idx;
        my $condition = _trace_branch_condition(
            enabled => $trace_enabled,
            label => $label,
            handler_kind => $handler_kind,
            branch => 'acode_index_' . $expected_idx,
            taken_expr => $match_index_expr . ' == ' . $expected_idx,
            meta => [
                [ match_index => $match_index_expr ],
                [ pos => 'pos($$STRING)' ],
            ],
            details_expr => 'sub { ' . _quote_perl_string('expected_index=' . $expected_idx) . ' }',
        );
        $acodes .= ($once++ ? " elsif " : "\n   if")
            . "($condition) {\n    $acode\n   }";
    }
    return $acodes;
}

#------------------------------------------------------------------------------
# Function: _build_bcodes_dispatch_block
# Purpose : Build the if/elsif dispatch block for per-edge bcode entries.
#------------------------------------------------------------------------------
sub _build_bcodes_dispatch_block {
    my ($bcalls_ref, $bcodes_ref, %args) = @_;
    return '' unless ref($bcalls_ref) eq 'ARRAY' && @$bcalls_ref;
    return '' unless ref($bcodes_ref) eq 'HASH';
    my $trace_enabled = $args{trace_enabled} ? 1 : 0;
    my $label = $args{label};
    my $handler_kind = $args{handler_kind};
    my $once   = 0;
    my $bcodes = '';
    foreach my $call (@$bcalls_ref) {
        my $call_code = defined($bcodes_ref->{$call}) ? $bcodes_ref->{$call} : '';
        my $condition = _trace_branch_condition(
            enabled => $trace_enabled,
            label => $label,
            handler_kind => $handler_kind,
            branch => 'bcode_call_' . $call,
            taken_expr => '$call eq ' . _quote_perl_string($call),
            meta => [
                [ call => '$call' ],
                [ pos => 'pos($$STRING)' ],
            ],
            details_expr => 'sub { ' . _quote_perl_string('expected_call=' . $call) . ' }',
        );
        $bcodes .= ($once++ ? " elsif " : "\n   if")
            . "($condition) {\n    $call_code\n   }";
    }
    return $bcodes;
}

#------------------------------------------------------------------------------
# Function: _build_lmatch_extraction
# Purpose : Common LMATCH/LMATCH_LIST/LMATCH_HASH/LINDEX/LSPOS extraction block.
#------------------------------------------------------------------------------
sub _build_lmatch_extraction {
    my (%args) = @_;
    my $label = _quote_perl_string($args{label});
    my $handler_kind = _quote_perl_string($args{handler_kind});
    my $declaration = $args{reuse_preamble_locals} ? '' : 'my ';
    # The first selected match supplies the entry registers of a root choice.
    my $root_entry = $args{seed_root_entry} ? '
   if (!defined($IMATCH) && LinkedSpec::RecognitionTransactionRuntime::is_root_invocation(
          $__ls_recognition_invocation)) {
    $IMATCH      = $LMATCH;
    @IMATCH_LIST = @LMATCH_LIST;
    %IMATCH_HASH = %LMATCH_HASH;
    $IINDEX      = $LINDEX;
    $$info{__linkedspec_selected_match_end} = LinkedSpec::SourceLocation::Runtime::capture_boundary_write_position(
     $info, $STRING, $LSPOS, "root_choice_entry"
    );
   }' : '';
    return '
   ' . $declaration . '$LMATCH      = $$minfo{match};
   ' . $declaration . '@LMATCH_LIST = @{$$minfo{match_list} // []};
   ' . $declaration . '%LMATCH_HASH = %{$$minfo{match_hash} // {}};
   ' . $declaration . '$LINDEX      = $$minfo{index};
   ' . $declaration . '$LSPOS       = pos $$STRING;
   $$minfo{__linkedspec_selected_match_end} = $LSPOS;
   LinkedSpec::RecognitionTransactionRuntime::note_match(
    $descr, $STRING, ' . $label . ', ' . $handler_kind . ',
    $LSPOS - length($LMATCH // ""), $LSPOS
   );' . $root_entry;
}

# The leading preamble declaration block is emitted before I-code. Inspect only
# that block, so text inside authored strings or nested code is never a declaration.
sub _rule_scalar_declaration {
    my ($ir) = @_;
    my $declaration = 'my $' . ($ir->{storage_name} // $ir->{label}) . ';';
    my $preamble = $ir->{_source_preamble} // '';
    while ($preamble =~ /\G(my [\$\@\%][^\s;]+;)\n/g) {
        return '' if $1 eq $declaration;
    }
    return $declaration;
}

# Collect returns in the enclosing action so the handler can continue.
# These fragments already contain Perl, including quote operators emitted by helpers.
sub _capture_action_returns {
    my ($code, $target, $require_space) = @_;
    return $code if index($code, 'return') < 0;
    require Text::Balanced;

    my $identifier = qr/(?:::)?\w+(?:(?:::|')\w+)*/;
    my $variable = qr/[\$@%&*](?:\#?$identifier|\{\^?$identifier\}|\^[A-Z])/;
    my $return_spacing = $require_space ? qr/\s+/ : qr/\s*/;
    my $quote_operator = qr/(?:q[qwrx]?|m|s|tr|y)\b(?:[^\s\w]|[ \t]+[^\s\w#])/;
    my $sub_header = '\s*(?:\w+(?:::\w+)*\s*)?(?:\([^()]*\)\s*)?(?::\w+(?:\([^()]*\))?\s*)*';

    local $@;
    pos($code) = 0;
    my $expects_value = 1;
    my $previous = '';
    my @returns;
    while (pos($code) < length($code)) {
        next if $code =~ /\G(?:\s+|\#[^\n]*)/gc;
        my $start = pos($code);
        if ($code =~ /\G(?=["'\x60])/gc
            || ($expects_value && $code =~ m{\G(?=/)}gc)
            || ($previous ne '->' && $code =~ /\G(?=$quote_operator)/gc)) {
            my ($quote) = Text::Balanced::extract_quotelike($code, '');
            if (defined $quote) {
                $expects_value = 0;
                $previous = '';
                next;
            }
        }
        if ($previous =~ /\A(?:[\$@%].*|->|[}\]])\z/ && $code =~ /\G\{\s*return\s*\}/gc) {
            $expects_value = 0;
            $previous = '}';
            next;
        }
        $code =~ m{\G($variable|$identifier|->|=>|=~|!~|&&|\|\||//|.)}gcs;
        my $token = $1;
        if ($token eq 'sub' && $previous ne '->') {
            my ($body) = Text::Balanced::extract_codeblock($code, '{}', $sub_header, '{}()[]');
            if (defined $body) {
                $expects_value = 0;
                $previous = '';
                next;
            }
        }
        if ($token eq 'return' && $previous ne '->' && $code !~ /\G(?=\s*=>)/gc
            && $code =~ /\G$return_spacing/gc) {
            push @returns, [$start, pos($code) - $start];
        }
        $expects_value = $token =~ m{\A(?:[\[\(\{;,=:?!+*%|&^~/.-]|=>|[!=]~|&&|\|\||//|return|and|or|not|split|grep|map)\z};
        $previous = $token;
    }
    for my $span (reverse @returns) {
        substr($code, $span->[0], $span->[1], "$target = ");
    }
    return $code;
}

# Slot presence records a return even when its value is undef.
sub _isolated_action_capture {
    my ($ir, $fallback) = @_;
    $fallback //= '$' . ($ir->{storage_name} // $ir->{label});
    my $capture = substr(_private_handler_variable($ir, '__ls_action_capture'), 1);
    my $target = '$' . $capture . '[0]';
    my $value = '(@' . $capture . ' ? ' . $target . ' : ' . $fallback . ')';
    return ($target, $value, 'my @' . $capture . ';');
}

sub _recognition_miss_statement {
    my ($label) = @_;
    return 'LinkedSpec::RecognitionTransactionRuntime::note_miss($descr, $STRING, '
        . _quote_perl_string($label) . '); '
}

sub _recognition_acceptance_statement {
    my ($label, $predicate) = @_;
    return 'LinkedSpec::RecognitionTransactionRuntime::note_rule_acceptance($descr, $STRING, '
        . _quote_perl_string($label) . ', (' . $predicate . ')); ';
}

sub _quote_perl_string {
    my ($value) = @_;
    $value = '' unless defined $value;
    $value =~ s/\\/\\\\/g;
    $value =~ s/'/\\'/g;
    $value =~ s/\r/\\r/g;
    $value =~ s/\n/\\n/g;
    return "'" . $value . "'";
}

sub _trace_branches_enabled {
    my ($ir) = @_;
    return 0 if ref($ir) eq 'HASH'
        && exists($ir->{trace_generated_handler_branches})
        && !$ir->{trace_generated_handler_branches};
    return 1;
}

sub _trace_branch_condition {
    my (%args) = @_;
    my $taken_expr = $args{taken_expr} // '0';
    return $taken_expr unless $args{enabled};

    my @fields = (
        'rule_label => ' . _quote_perl_string($args{label}),
        'handler_kind => ' . _quote_perl_string($args{handler_kind}),
        'branch => ' . _quote_perl_string($args{branch}),
        'taken => (' . $taken_expr . ')',
    );
    if (ref($args{meta}) eq 'ARRAY') {
        foreach my $pair (@{$args{meta}}) {
            next unless ref($pair) eq 'ARRAY' && @$pair == 2;
            push @fields, $pair->[0] . ' => ' . $pair->[1];
        }
    }
    push @fields, 'details => ' . $args{details_expr}
        if defined($args{details_expr}) && length($args{details_expr});
    return 'LinkedSpec::Trace::trace_generated_handler_branch(' . join(', ', @fields) . ')';
}

sub _trace_branch_statement {
    my (%args) = @_;
    return '' unless $args{enabled};
    my $indent = defined($args{indent}) ? $args{indent} : '';
    return $indent . _trace_branch_condition(%args) . ";\n";
}

#===========================================================================
# Backend dispatch table — maps backend names to emitter functions.
# The "perl" backend is the default and only backend; additional backends
# (e.g. JSON/AST diagnostic) register here through MEDIUM-IMPACT.1.5.
#===========================================================================
my %BACKEND_EMITTERS = (
    perl => \&_emit_handler_perl,
    json => \&_emit_handler_json,
);

#------------------------------------------------------------------------------
# Function: _emit_handler
# Purpose : Backend-aware dispatch — select emitter by name (default: "perl").
# Args    : ($ir, %opts) where %opts may include backend => '<name>'
# Returns : handler source string for the selected backend, or undef
#------------------------------------------------------------------------------
sub _emit_handler {
    my ($ir, %opts) = @_;
    return undef unless ref($ir) eq 'HASH';
    my $backend = $opts{backend} // 'perl';
    my $emitter = $BACKEND_EMITTERS{$backend};
    return undef unless defined $emitter;
    # Only the built-in Perl renderer consumes physical declaration context.
    # Other backends keep their existing single-argument IR contract.
    if ($emitter == \&_emit_handler_perl) {
        return $emitter->($ir, source_preamble => $opts{source_preamble});
    }
    return $emitter->($ir);
}

#===========================================================================
# _emit_handler_perl — dispatch handler IR to the matching Perl code template
#===========================================================================
sub _emit_handler_perl {
    my ($ir, %opts) = @_;
    return undef unless ref($ir) eq 'HASH';
    my $kind = $ir->{kind} // '';
    my %emit = (
        default          => \&_emit_default_handler,
        and_bcode        => \&_emit_and_bcode_handler,
        and_single_acode => \&_emit_and_single_acode_handler,
        and_acode_seq    => \&_emit_and_acode_seq_handler,
        or_bcode         => \&_emit_or_bcode_handler,
        or_acode         => \&_emit_or_acode_handler,
        rep_bcode        => \&_emit_rep_bcode_handler,
        rep_and_bcode    => \&_emit_rep_and_bcode_handler,
        rep_and_acode    => \&_emit_rep_and_acode_handler,
        rep_acode        => \&_emit_rep_acode_handler,
    );
    my $emitter = $emit{$kind};
    return undef unless defined $emitter;
    return $emitter->({
        %$ir,
        _source_preamble => $opts{source_preamble} // '',
    });
}

#------------------------------------------------------------------------------
# _emit_default_handler — while(1) loop, LinkedRE::or match, acode dispatch.
#------------------------------------------------------------------------------
sub _emit_default_handler {
    my ($ir) = @_;
    return _emit_default_local_handler($ir) if $ir->{local_regexes};
    if (ref($ir->{empty_body_phases}) eq 'ARRAY') {
        my @code = map { $ir->{$_} } @{$ir->{empty_body_phases}};
        return "\n " . join("\n ", grep { length $_ } @code) . "\n return undef;\n";
    }

    my $label      = $ir->{label};
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $match_expr = _linkedre_or_expr(%$ir, label => $label);
    my $ecode = $ir->{ecode} // '';
    my $has_finalizer = length($ecode) > 0;
    my $lx = $ir->{lxcode} // '';
    my $on_exhaustion = $has_finalizer ? "$lx;\n   last" : ($lx || 'return undef');
    my $gap_tail = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::install_tail($descr, $STRING, '
            . _quote_perl_string($label) . ', "LX"); '
        : '';
    my $lxcode     = _recognition_miss_statement($label) . $gap_tail . $on_exhaustion;
    my $lscode     = $ir->{lscode} || '';
    my $lecode     = $ir->{lecode} || '';
    my $acodes     = _build_acodes_dispatch_block(
        $ir->{acodes_ref},
        label => $label,
        handler_kind => $handler_kind,
        trace_enabled => $trace_enabled,
    );
    my $lmatch = _build_lmatch_extraction(
        label => $label,
        handler_kind => $handler_kind,
        reuse_preamble_locals => $has_finalizer,
        seed_root_entry => 1,
    );
    my $gap_candidate = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::install_candidate($descr, $STRING, $minfo, '
            . _quote_perl_string($label) . ');'
        : '';
    my $gap_ls = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::set_phase($descr, $STRING, '
            . _quote_perl_string($label) . ', "LS");'
        : '';
    my $gap_edge = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::set_phase($descr, $STRING, '
            . _quote_perl_string($label) . ', "edge");'
        : '';
    my $gap_le = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::set_phase($descr, $STRING, '
            . _quote_perl_string($label) . ', "LE");'
        : '';
    my $gap_commit = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::commit_candidate($descr, $STRING, '
            . _quote_perl_string($label) . ');'
        : '';
    my $match_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '  ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'match',
        taken_expr => 'defined($minfo) ? 1 : 0',
        meta => [
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { defined($minfo) ? "match_index=$$minfo{index}" : "no_match" }',
    );
    my $slot_trace = _slot_selection_observation_and_trace(
        enabled => $trace_enabled,
        indent => '  ',
        label => $label,
        handler_kind => $handler_kind,
        selection_role => 'choice',
    );
    my $lx_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '   ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'no_match_lx',
        taken_expr => '1',
        meta => [
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "no regex match; executing LX/default miss path" }',
    );
    return '

 while (1) {
  my $minfo = ' . $match_expr . ';
' . $match_trace . '

  unless($minfo) {
' . $lx_trace . '
  ' . $lxcode . '
  }
' . $slot_trace . '
' . $lmatch . '

  ' . $gap_candidate . '

  ' . $gap_ls . '

  ' . $lscode . '

  ' . $gap_edge . '

  ' . $acodes . '

  ' . $gap_le . '

  ' . $lecode . '

  ' . $gap_commit . '

 }' . ($has_finalizer ? "\n\n $ecode\n return undef;\n" : '');
}

sub _private_handler_variable {
    my ($ir, $base_name) = @_;
    # These variables span authored hooks, so choose unused spellings.
    my $authored_code = join("\n", map { $_ // '' }
        @{$ir}{qw(_source_preamble and_icode lscode lecode itcode excode lxcode ecode)},
        @{$ir->{acodes_ref} // []});
    my %used_names = map { $_ => 1 } $authored_code =~ /\b(\Q$base_name\E(?:_[0-9]+)?)\b/g;
    my $name = $base_name;
    my $suffix = 0;
    $name = $base_name . '_' . ++$suffix while $used_names{$name};
    return '$' . $name;
}

sub _emit_default_local_handler {
    my ($ir) = @_;
    my $label = $ir->{label};
    my $quoted_label = _quote_perl_string($label);
    my $match_expr = _linkedre_local_choice_expr($ir);
    my $before_attempt = _private_handler_variable($ir, '__ls_before_attempt');
    # A plain edge supplies its selected entry to the preamble. Only an
    # explicit invocation starts a new scan for a Default rule without E.
    my $entry_guard = length($ir->{ecode}) ? '' : " return undef if \$_[3];\n";
    my $trace_enabled = _trace_branches_enabled($ir);
    my $match_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '   ',
        label => $label,
        handler_kind => $ir->{kind},
        branch => 'match',
        taken_expr => 'defined($minfo) ? 1 : 0',
        meta => [[ pos => 'pos($$STRING)' ]],
        details_expr => 'sub { defined($minfo) ? "match_index=$$minfo{index}" : "no_match" }',
    );
    my $slot_trace = _slot_selection_observation_and_trace(
        enabled => $trace_enabled,
        indent => '   ',
        label => $label,
        handler_kind => $ir->{kind},
        selection_role => 'choice',
        local_regexes => 1,
    );
    my $lmatch = _build_lmatch_extraction(
        label => $label,
        handler_kind => $ir->{kind},
        reuse_preamble_locals => 1,
    );

    return <<"PERL";
${entry_guard} my $before_attempt;
 LINKEDSPEC_LOCAL_SCAN: while (1) {
  $before_attempt = pos(\$\$STRING) // 0;
  $ir->{lscode}
  {
   my \$minfo = $match_expr;
   $match_trace
   last LINKEDSPEC_LOCAL_SCAN unless \$minfo;
   $slot_trace$lmatch
  }
  $ir->{lecode}
  LinkedSpec::RecognitionTransactionRuntime::assert_repetition_progress(
   \$descr, \$STRING, $quoted_label, $before_attempt, pos(\$\$STRING)
  );
  $ir->{itcode}
 } continue {
  last if (pos(\$\$STRING) // 0) <= $before_attempt;
 }
 $ir->{excode}
 $ir->{lxcode}
 $ir->{ecode}
 return undef;
PERL
}

#------------------------------------------------------------------------------
# _emit_and_bcode_handler — foreach call loop, bcode dispatch, collect array.
#------------------------------------------------------------------------------
sub _emit_and_bcode_handler {
    my ($ir, $miss_statement) = @_;
    $miss_statement //= '';
    my $label      = $ir->{label};
    my $storage    = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $lxcode     = $miss_statement . _recognition_miss_statement($label) . ($ir->{lxcode} || 'return undef');
    my $lecode     = $ir->{lecode} || 'push @' . $storage . '_collect, $' . $storage;
    my $ecode      = $ir->{ecode}  || 'return \@' . $storage . '_collect';
    my $bcodes     = _build_bcodes_dispatch_block(
        $ir->{bcalls_ref},
        $ir->{bcodes_ref},
        label => $label,
        handler_kind => $handler_kind,
        trace_enabled => $trace_enabled,
    );
    my $bcalls     = join(' ', @{$ir->{bcalls_ref}});
    my $child_result_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'bcode_child_result',
        taken_expr => 'LinkedSpec::RecognitionTransactionRuntime::result_is_match($descr, $STRING, $' . $storage . ')',
        meta => [
            [ call => '$current_call' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "return_ref=" . (ref($' . $storage . ') || "") }',
    );

    # When REs + and_icode are present (AND rule with per-regex I-block), emit
    # regex match + IMATCH bridge + return->assignment + push before edge dispatch.
    # This is the AND_BCODE-with-match extension that avoids MIXED_ACTIONS.
    my $match_section = '';
    if (ref($ir->{REs}) eq 'ARRAY' && @{$ir->{REs}}) {
        my $match_expr = _linkedre_or_expr(%$ir, label => $label);
        my $lmatch = _build_lmatch_extraction(label => $label, handler_kind => $handler_kind);
        my $match_trace = _trace_branch_statement(
            enabled => $trace_enabled,
            indent => '  ',
            label => $label,
            handler_kind => $handler_kind,
            branch => 'match',
            taken_expr => 'defined($minfo) ? 1 : 0',
            meta => [
                [ pos => 'pos($$STRING)' ],
            ],
            details_expr => 'sub { defined($minfo) ? "match_index=$$minfo{index}" : "no_match" }',
        );
        my $lx_trace = _trace_branch_statement(
            enabled => $trace_enabled,
            indent => '   ',
            label => $label,
            handler_kind => $handler_kind,
            branch => 'no_match_lx',
            taken_expr => '1',
            meta => [
                [ pos => 'pos($$STRING)' ],
            ],
            details_expr => 'sub { "no regex match; executing LX/default miss path" }',
        );
        $match_section .= '
  my $minfo = ' . $match_expr . ';
' . $match_trace . '
  unless($minfo) {
' . $lx_trace . '
   ' . $lxcode . '
  }
 ' . $lmatch . '
';

        # Per-regex I-block: apply return->assignment + IMATCH bridge + push
        my $and_icode = $ir->{and_icode};
        if (defined($and_icode) && length($and_icode)) {
            my $transformed = _capture_action_returns($and_icode, '$' . $storage);
            $match_section .= '
   # IMATCH bridge — let I-block code read the regex captures
   $IMATCH      = $LMATCH;
   @IMATCH_LIST = @LMATCH_LIST;
   %IMATCH_HASH = %LMATCH_HASH;
   $IINDEX      = $LINDEX;
   $IPOS        = LinkedSpec::SourceLocation::Runtime::capture_boundary_write_position(
    $info, $STRING, $LSPOS, "and_imatch_bridge"
   );

   ' . $transformed . ';

   push @' . $storage . '_collect, $' . $storage . ';
';
        }
    }

    return '

  ' . _rule_scalar_declaration($ir) . '
  my @' . $storage . '_collect;
 ' . $match_section . '
  foreach my $call (qw(' . $bcalls . ')) {
   my $current_call = $call;

   ' . $bcodes . '

   unless (' . $child_result_condition . ') {
    ' . $lxcode . '
   }

   ' . $lecode . '
  }

  ' . $ecode . '
 ';
}

#------------------------------------------------------------------------------
# _emit_and_single_acode_handler — single match, index==0, acode dispatch.
#------------------------------------------------------------------------------
sub _emit_and_single_acode_handler {
    my ($ir) = @_;
    my $label      = $ir->{label};
    my $storage = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $local_structural = ($ir->{required_slot_mode} // '') eq 'local_structural';
    my $match_expr = $local_structural
        ? _linkedre_local_structural_slot_expr(%$ir, label => $label, index_expr => '0')
        : _linkedre_required_slot_expr(%$ir, label => $label, index_expr => '0');
    # A required-slot miss ends here even when the authored LX falls through.
    my $lxcode     = _recognition_miss_statement($label)
        . ($ir->{lxcode} ? "$ir->{lxcode};\n  " : '') . 'return undef';
    my $lscode     = $ir->{lscode} || '';
    my $lecode     = $ir->{lecode} || '';
    my $ecode      = $ir->{ecode} // '';
    my $finalizer  = length($ecode) ? " $ecode\n" : '';
    # Edge acodes are emitted verbatim (already lowered): a `return(...)` edge lowers
    # to `return [...]` and surfaces the author payload directly (a single-regex AND
    # has one slot, index 0, so the edge return is the rule's result). Earlier code
    # looped over the acodes but never collected the rewritten string — the
    # `push @acodes_transformed` was missing — so the edge action was dropped and the
    # handler fell through to an empty `[]`; it also used the same broken `\$"`
    # substitution (a reference to the list-separator $") as the multi-regex handler.
    my $acodes = _build_acodes_dispatch_block(
        $ir->{acodes_ref},
        label => $label,
        handler_kind => $handler_kind,
        trace_enabled => $trace_enabled,
    );
    # This extraction is at handler scope; SpecEntry owns its declarations.
    my $lmatch = _build_lmatch_extraction(
        label => $label,
        handler_kind => $handler_kind,
        reuse_preamble_locals => 1,
    );
    my $match_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => ' ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'match',
        taken_expr => 'defined($minfo) ? 1 : 0',
        meta => [
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { defined($minfo) ? "match_index=$$minfo{index}" : "no_match" }',
    );
    my $lx_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '  ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'no_match_lx',
        taken_expr => '1',
        meta => [
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "no regex match; executing LX/default miss path" }',
    );
    my $index_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'required_index_0',
        taken_expr => $local_structural
            ? _local_structural_slot_identity_condition(label => $label, index_expr => '0')
            : _slot_identity_condition(label => $label, index_expr => '0'),
        meta => [
            [ match_index => '$$minfo{index}' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "expected_index=0" }',
    );
    my $slot_trace = _slot_selection_observation_and_trace(
        enabled => $trace_enabled,
        indent => ' ',
        label => $label,
        handler_kind => $handler_kind,
        selection_role => 'ordered_required',
    );

    # Per-regex I-block code (routed through acode_entries by RuleIR for AND rules).
    # It runs after the regex match with return→assignment so the handler collects
    # the result instead of exiting early, and with an IMATCH←LMATCH bridge so
    # entry_group / match_text helpers can read the regex captures.
    my $and_icode_block = '';
    my $and_icode = $ir->{and_icode};
    my $collect = !$ir->{structural_and_lifecycle} || defined($and_icode);
    my $collection_declaration = $collect ? 'my @' . $storage . '_collect;' : '';
    my $result = $collect ? '\@' . $storage . '_collect' : 'undef';
    my $rule_scalar = '';
    if (defined($and_icode) && length($and_icode)) {
        my $return_target = '$' . $storage;
        my $collected_value = $return_target;
        $rule_scalar = _rule_scalar_declaration($ir);
        unless (length($rule_scalar)) {
            ($return_target, $collected_value, $rule_scalar) = _isolated_action_capture($ir);
        }
        my $transformed = _capture_action_returns($and_icode, $return_target);
        $and_icode_block = '
   # IMATCH←LMATCH bridge — let I-block code read regex captures
   $IMATCH      = $LMATCH;
   @IMATCH_LIST = @LMATCH_LIST;
   %IMATCH_HASH = %LMATCH_HASH;
   $IINDEX      = $LINDEX;
   $IPOS        = LinkedSpec::SourceLocation::Runtime::capture_boundary_write_position(
    $info, $STRING, $LSPOS, "and_imatch_bridge"
   );

   ' . $transformed . ';

   push @' . $storage . '_collect, ' . $collected_value . ';
';
    }

    $rule_scalar .= "\n " if length($rule_scalar);
    return '

 ' . $rule_scalar . $collection_declaration . '
 my $minfo = ' . $match_expr . ';
' . $match_trace . '
 unless($minfo) {
' . $lx_trace . '
  ' . $lxcode . '
 }

 unless(' . $index_condition . ') {
  ' . $lxcode . '
 }
' . $slot_trace . '
' . $lmatch . '
' . $and_icode_block . '
 ' . $lscode . '

 ' . $acodes . '

 ' . $lecode . '

' . $finalizer . ' return ' . $result . ';
 ';
}

#------------------------------------------------------------------------------
# _build_and_icode_slot_dispatch — per-regex payloads before LS/action dispatch.
#------------------------------------------------------------------------------
sub _build_and_icode_slot_dispatch {
    my ($ir, $storage) = @_;
    my $code = '';
    for my $slot (@{$ir->{and_icode_slots} || []}) {
        next unless defined($slot->{code}) && length($slot->{code});
        my $transformed = _capture_action_returns($slot->{code}, '$__ls_and_icode_result');
        $code .= '
  if ($idx == ' . $slot->{regex_index} . ') {
   my $__ls_and_icode_result;
   $IMATCH      = $LMATCH;
   @IMATCH_LIST = @LMATCH_LIST;
   %IMATCH_HASH = %LMATCH_HASH;
   $IINDEX      = $LINDEX;
   $IPOS        = LinkedSpec::SourceLocation::Runtime::capture_boundary_write_position(
    $info, $STRING, $LSPOS, "and_imatch_bridge"
   );
   ' . $transformed . ';
   push @' . $storage . '_collect, $__ls_and_icode_result;
  }
';
    }
    return $code;
}

#------------------------------------------------------------------------------
# _emit_and_acode_seq_handler — sequential index matching loop, acode dispatch.
#------------------------------------------------------------------------------
sub _emit_and_acode_seq_handler {
    my ($ir, $on_miss) = @_;
    my $label       = $ir->{label};
    my $storage     = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $uses_local_structural_slots = ($ir->{required_slot_mode} // '') eq 'local_structural';
    my $match_expr  = $uses_local_structural_slots
        ? _linkedre_local_structural_slot_expr(%$ir, label => $label, index_expr => '$idx')
        : _linkedre_required_slot_expr(%$ir, label => $label, index_expr => '$idx');
    my $lxcode      = ($on_miss // '') . _recognition_miss_statement($label)
        . ($ir->{lxcode} ? "$ir->{lxcode};\n   " : '') . 'return undef';
    my $lscode      = $ir->{lscode} || '';
    my $lecode      = $ir->{lecode} || '';
    my $ecode       = $ir->{ecode} // '';
    my $finalizer   = length($ecode) ? " $ecode\n" : '';
    my $acode_count = $ir->{acode_count};
    my $required_slot_count = $uses_local_structural_slots
        ? $ir->{required_slot_count}
        : $acode_count;
    # Edge acodes are emitted verbatim: they are already lowered (e.g.
    # return(array(...)) -> `return [...]`, assignment helpers -> in-place mutation). A
    # `return` edge then surfaces the author payload directly — from the whole
    # handler in a direct AND, or from the per-iteration coderef in a REP-AND
    # (`:AND+`, where _emit_rep_and_acode_handler wraps this body in `sub { ... }`),
    # which is the correct collection point in both cases. Earlier code rewrote
    # `return` into a `$<label> =` assignment with a mis-written `\$"` substitution —
    # `\$"` parses as a reference to the list-separator variable $", so the emitter
    # produced invalid `SCALAR(0x..)<label> = ...` Perl (compile-fail for a top rule,
    # dropped payload for a child) AND the wrong (collect-wrapped) result shape.
    my $acodes = _build_acodes_dispatch_block(
        $ir->{acodes_ref},
        label => $label,
        handler_kind => $handler_kind,
        trace_enabled => $trace_enabled,
        dispatch_indices => $ir->{acode_dispatch_indices},
    );
    my $and_icodes = _build_and_icode_slot_dispatch($ir, $storage);
    my $collect = !$ir->{structural_and_lifecycle} || length($and_icodes);
    my $collection_declaration = $collect ? 'my @' . $storage . '_collect;' : '';
    my $result = $collect ? '\@' . $storage . '_collect' : 'undef';
    my $lmatch = _build_lmatch_extraction(
        label => $label,
        handler_kind => $handler_kind,
        reuse_preamble_locals => $ir->{retain_local_match} || length($ecode),
    );
    my $match_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '  ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'match',
        taken_expr => 'defined($minfo) ? 1 : 0',
        meta => [
            [ loop_count => '$idx' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { defined($minfo) ? "match_index=$$minfo{index}" : "no_match" }',
    );
    my $index_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'required_sequence_index',
        taken_expr => $uses_local_structural_slots
            ? _local_structural_slot_identity_condition(label => $label, index_expr => '$idx')
            : _slot_identity_condition(label => $label, index_expr => '$idx'),
        meta => [
            [ loop_count => '$idx' ],
            [ match_index => '$$minfo{index}' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "expected_index=$idx" }',
    );
    my $slot_trace = _slot_selection_observation_and_trace(
        enabled => $trace_enabled,
        indent => '  ',
        label => $label,
        handler_kind => $handler_kind,
        selection_role => 'ordered_required',
    );
    return '

 ' . $collection_declaration . '
 my $idx = 0;

 while ($idx < ' . $required_slot_count . ') {
  my $minfo = ' . $match_expr . ';
' . $match_trace . '
  unless($minfo) {
   ' . $lxcode . '
  }

  unless(' . $index_condition . ') {
   ' . $lxcode . '
  }
' . $slot_trace . '
' . $lmatch . '
' . $and_icodes . '

  ' . $lscode . '

  ' . $acodes . '

  ' . $lecode . '

  $idx++;
 }

' . $finalizer . ' return ' . $result . ';
 ';
}

#------------------------------------------------------------------------------
# _emit_or_bcode_handler — first-match-wins foreach over bcalls.
#------------------------------------------------------------------------------
sub _emit_or_bcode_handler {
    my ($ir, $miss_statement) = @_;
    $miss_statement //= '';
    my $label  = $ir->{label};
    my $storage = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $lxcode = $ir->{lxcode} || 'return $' . $storage;
    my $ecode  = $ir->{ecode}  || 'return undef';
    my $bcodes = _build_bcodes_dispatch_block(
        $ir->{bcalls_ref},
        $ir->{bcodes_ref},
        label => $label,
        handler_kind => $handler_kind,
        trace_enabled => $trace_enabled,
    );
    my $bcalls = join(' ', @{$ir->{bcalls_ref}});
    my $child_result_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'bcode_child_result',
        taken_expr => 'LinkedSpec::RecognitionTransactionRuntime::result_is_match($descr, $STRING, $' . $storage . ')',
        meta => [
            [ call => '$current_call' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "return_ref=" . (ref($' . $storage . ') || "") }',
    );
    my $no_child_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '  ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'bcode_no_child_match',
        taken_expr => '1',
        meta => [
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "executing OR bcode miss/default E path" }',
    );
    return '

  ' . _rule_scalar_declaration($ir) . '
  foreach my $call (qw(' . $bcalls . ')) {
   my $current_call = $call;

   ' . $bcodes . '

   if (' . $child_result_condition . ') {
    ' . $lxcode . '
   }
  }

' . $no_child_trace . '
  ' . $miss_statement . $ecode . '
 ';
}

#------------------------------------------------------------------------------
# _emit_or_acode_handler — single match, no index check, acode dispatch.
#------------------------------------------------------------------------------
sub _emit_or_acode_handler {
    my ($ir) = @_;
    my $label      = $ir->{label};
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my ($entry_initialization, $match_expr, $entry_index) = _choice_match_source($ir);
    my $miss      = _recognition_miss_statement($label);
    my $acodes     = _build_acodes_dispatch_block(
        $ir->{acodes_ref},
        label => $label,
        handler_kind => $handler_kind,
        trace_enabled => $trace_enabled,
        match_index_expr => $ir->{has_rule_end} ? '$LINDEX' : '($LINDEX // 0)',
    );
    # OR extraction also shares handler scope with the preamble declarations.
    my $lmatch = _build_lmatch_extraction(
        label => $label,
        handler_kind => $handler_kind,
        reuse_preamble_locals => 1,
        seed_root_entry => scalar @{$ir->{acodes_ref} || []},
    );
    my $match_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => ' ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'match',
        taken_expr => 'defined($minfo) ? 1 : 0',
        meta => [
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { defined($minfo) ? "match_index=$$minfo{index}" : "no_match" }',
    );
    my $slot_trace = _choice_slot_observation_and_trace($ir, ' ');
    my $lx_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '  ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'no_match_lx',
        taken_expr => '1',
        meta => [
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "no regex match; executing LX/default miss path" }',
    );
    my $selected = <<"PERL";
 do {
   \$minfo = $match_expr;
   $match_trace
   if (\$minfo) {
    $slot_trace$lmatch
   }
   defined \$minfo;
 }
PERL
    if ($ir->{has_rule_end}) {
        return <<"PERL";
 $entry_initialization
 my \$minfo;
 if ($selected) {
  $acodes
  $ir->{lecode}
 } else {
  $lx_trace
  $miss$ir->{lxcode}
 }
 $ir->{ecode}
 return undef;
PERL
    }

    # A legacy LX fallthrough dispatches action zero with no local match.
    # Keep its cursor baseline for action helpers without recording a selection.
    my $entry_miss = defined($entry_index) ? " return undef if $entry_index;" : '';
    my $lxcode = $ir->{lxcode}
        ? $ir->{lxcode} . ';' . $entry_miss . ' $LSPOS = pos $$STRING;'
        : 'return undef;';
    return <<"PERL";
 $entry_initialization
 my \$minfo;
 unless ($selected) {
  $lx_trace
  $miss$lxcode
 }
 $acodes
PERL
}

#------------------------------------------------------------------------------
# _emit_rep_bcode_handler — repeat loop with min/max, inner OR_BCODE coderef.
#------------------------------------------------------------------------------
sub _emit_rep_bcode_handler {
    my ($ir) = @_;
    my $label  = $ir->{label};
    my $storage = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $min    = $ir->{rep_min};
    my $max    = $ir->{rep_max};
    my $excode = $ir->{excode} || 'return \@' . $storage . '_collect';
    my $ecode  = $ir->{ecode}  || 'return \@' . $storage . '_collect';
    my $itcode = $ir->{itcode} || 'push @' . $storage . '_collect, $or_ret;';
    my $acceptance = _recognition_acceptance_statement($label, '$ccount > 0');
    my $miss_acceptance = _recognition_acceptance_statement($label, '0');
    my $loop_enter_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '    ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'loop_enter',
        taken_expr => '1',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "starting REP bcode iteration" }',
    );
    my $or_result_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'iteration_result',
        taken_expr => '$or_group_matched',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "return_ref=" . (ref($or_ret) || "") }',
    );
    my $miss_min_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'miss_min_satisfied',
        taken_expr => '$ccount >= $min',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "inner OR_BCODE dispatch did not match" }',
    );
    my $zero_progress_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'zero_progress',
        taken_expr => '$loop_end_pos == $loop_start_pos',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => '$loop_end_pos' ],
        ],
        details_expr => 'sub { "loop_start_pos=$loop_start_pos loop_end_pos=$loop_end_pos" }',
    );
    my $zero_progress_min_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'zero_progress_min_satisfied',
        taken_expr => '$ccount >= $min',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => '$loop_end_pos' ],
        ],
        details_expr => 'sub { "zero progress cutoff" }',
    );
    my $max_continue_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'max_continue',
        taken_expr => '$ccount < $max',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "continue while loop_count < max" }',
    );

    # Build inner OR_BCODE as a coderef
    my $or_body = _emit_or_bcode_handler({
        %$ir,
        # The outer preamble is not replayed inside this coderef.
        _source_preamble => '',
        kind   => 'or_bcode',
        ecode  => 'return undef',
        lxcode => $ir->{lxcode} || 'return $' . $storage,
        trace_generated_handler_branches => 0,
    }, '${$_[0]} = 0; ');
    return undef unless defined $or_body;

    return '
   my $min=' . $min . ';
   my $max=' . $max . ';
   ' . _rule_scalar_declaration($ir) . '
   my @' . $storage . '_collect;

   my $ccount = 0;
   my $or_code = sub {' . $or_body . '
   };

   while(1) {
' . $loop_enter_trace . '
    my $loop_start_pos = defined(pos $$STRING) ? pos $$STRING : -1;
    my $or_group_matched = 1;
    my $or_ret = $or_code->(\$or_group_matched);
    unless (' . $or_result_condition . ') {
     if (' . $miss_min_condition . ') {
      ' . $acceptance . $excode . '
     } else {
      ' . $miss_acceptance . '
      return undef
     }
    }

    my $loop_end_pos = defined(pos $$STRING) ? pos $$STRING : -1;
    LinkedSpec::RecognitionTransactionRuntime::assert_repetition_progress(
     $descr, $STRING, ' . _quote_perl_string($label) . ', $loop_start_pos, $loop_end_pos
    );
    if (' . $zero_progress_condition . ') {
     if (' . $zero_progress_min_condition . ') {
      ' . $acceptance . $excode . '
     } else {
      ' . $miss_acceptance . '
      return undef
     }
    }

    ++$ccount;
    ' . $acceptance . '

    ' . $itcode . '

    last unless ' . $max_continue_condition . '
   }

   ' . $acceptance . $ecode . '
   ';
}

#------------------------------------------------------------------------------
# _emit_rep_and_bcode_handler — repeat loop with min/max, inner AND_BCODE coderef.
#------------------------------------------------------------------------------
sub _emit_rep_and_bcode_handler {
    my ($ir) = @_;
    my $label  = $ir->{label};
    my $storage = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $min    = $ir->{rep_min};
    my $max    = $ir->{rep_max};
    my $excode = $ir->{excode} || 'return \@' . $storage . '_collect';
    my $ecode  = $ir->{ecode}  || 'return \@' . $storage . '_collect';
    my $itcode = $ir->{itcode} || 'push @' . $storage . '_collect, $and_ret;';
    my $acceptance = _recognition_acceptance_statement($label, '$ccount > 0');
    my $miss_acceptance = _recognition_acceptance_statement($label, '0');
    my $loop_enter_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '    ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'loop_enter',
        taken_expr => '1',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "starting REP AND_BCODE iteration" }',
    );
    my $and_result_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'iteration_result',
        taken_expr => '$and_group_matched',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "return_ref=" . (ref($and_ret) || "") }',
    );
    my $miss_min_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'miss_min_satisfied',
        taken_expr => '$ccount >= $min',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "inner AND_BCODE group did not match" }',
    );
    my $zero_progress_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'zero_progress',
        taken_expr => '$loop_end_pos == $loop_start_pos',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => '$loop_end_pos' ],
        ],
        details_expr => 'sub { "loop_start_pos=$loop_start_pos loop_end_pos=$loop_end_pos" }',
    );
    my $zero_progress_min_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'zero_progress_min_satisfied',
        taken_expr => '$ccount >= $min',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => '$loop_end_pos' ],
        ],
        details_expr => 'sub { "zero progress cutoff" }',
    );
    my $max_continue_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'max_continue',
        taken_expr => '$ccount < $max',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "continue while loop_count < max" }',
    );

    # Build inner AND_BCODE as a coderef
    my $and_body = _emit_and_bcode_handler({
        %$ir,
        # The outer preamble is not replayed inside this coderef.
        _source_preamble => '',
        kind  => 'and_bcode',
        ecode => 'return \@' . $storage . '_collect',
        trace_generated_handler_branches => 0,
    }, '${$_[0]} = 0; ');
    return undef unless defined $and_body;

    return '
   my $min=' . $min . ';
   my $max=' . $max . ';
   ' . _rule_scalar_declaration($ir) . '
   my @' . $storage . '_collect;

   my $ccount = 0;
   my $and_code = sub {' . $and_body . '
   };

   while(1) {
' . $loop_enter_trace . '
    my $loop_start_pos = defined(pos $$STRING) ? pos $$STRING : -1;
    my $and_group_matched = 1;
    my $and_ret = $and_code->(\$and_group_matched);
    unless (' . $and_result_condition . ') {
     if (' . $miss_min_condition . ') {
      ' . $acceptance . $excode . '
     } else {
      ' . $miss_acceptance . '
      return undef
     }
    }

    my $loop_end_pos = defined(pos $$STRING) ? pos $$STRING : -1;
    LinkedSpec::RecognitionTransactionRuntime::assert_repetition_progress(
     $descr, $STRING, ' . _quote_perl_string($label) . ', $loop_start_pos, $loop_end_pos
    );
    if (' . $zero_progress_condition . ') {
     if (' . $zero_progress_min_condition . ') {
      ' . $acceptance . $excode . '
     } else {
      ' . $miss_acceptance . '
      return undef
     }
    }

    ++$ccount;
    ' . $acceptance . '

    ' . $itcode . '

    last unless ' . $max_continue_condition . '
   }

   ' . $acceptance . $ecode . '
   ';
}

#------------------------------------------------------------------------------
# _emit_rep_and_acode_handler — repeat loop with min/max, inner AND_ACODE coderef.
#------------------------------------------------------------------------------
sub _emit_rep_and_acode_handler {
    my ($ir) = @_;
    my $label  = $ir->{label};
    my $storage = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $min    = $ir->{rep_min};
    my $max    = $ir->{rep_max};
    my $collect = !$ir->{structural_and_lifecycle};
    my $declaration = $collect ? 'my @' . $storage . '_collect;' : '';
    my $default_result = $collect ? 'return \@' . $storage . '_collect;' : 'return undef;';
    my $itcode = $ir->{itcode} || ($collect ? 'push @' . $storage . '_collect, $and_ret;' : '');
    my $miss = _recognition_miss_statement($label);
    my $acceptance = _recognition_acceptance_statement($label, '$ccount > 0');
    my $lscode = length($ir->{lscode}) ? $acceptance . $ir->{lscode} : '';
    my $lecode = $ir->{lecode};
    my $group_call = 'my $and_ret = $and_code->(\$and_group_matched);';
    if (length($lecode)) {
        # A local-end return exits the rule. Action returns leave this flag unset.
        $lecode = '${$_[1]} = 1; {' . "\n" . $lecode . "\n" . '} ${$_[1]} = 0;';
        $group_call = 'my $and_ret;
    {
     my $le_returned = 0;
     $and_ret = $and_code->(\$and_group_matched, \$le_returned);
     return $and_ret if $le_returned;
    }';
    }
    my $loop_enter_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '    ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'loop_enter',
        taken_expr => '1',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "starting REP AND_ACODE iteration" }',
    );
    my $and_result_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'iteration_result',
        taken_expr => '$and_group_matched',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "return_ref=" . (ref($and_ret) || "") }',
    );
    my $miss_min_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '     ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'miss_min_satisfied',
        taken_expr => '$ccount >= $min',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "inner AND_ACODE group did not match" }',
    );
    my $max_continue_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '    ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'max_continue',
        taken_expr => '$ccount < $max',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "continue while loop_count < max" }',
    );

    # The inner coderef may return any authored value, including undef. Pass a
    # separate per-call match flag by reference and clear it only on a real
    # sequence miss. Its loop-local binding is outside the authored code's
    # lexical scope, and the inner body needs no new named author-visible local.
    # Rule-level E runs in the outer repetition after all groups complete.
    my $and_body = _emit_and_acode_seq_handler({
        %$ir,
        kind        => 'and_acode_seq',
        acode_count => $ir->{acode_count},
        lscode      => '',
        lecode      => $lecode,
        lxcode      => '',
        ecode       => '',
        retain_local_match => 1,
        trace_generated_handler_branches => 0,
    }, '${$_[0]} = 0; ');
    return undef unless defined $and_body;

    return '

   my $min=' . $min . ';
   my $max=' . $max . ';
   ' . $declaration . '
   my $ccount = 0;
   my $loop_start_pos;
   my $and_code = sub {' . $and_body . '
   };

   while ($ccount < $max) {
' . $loop_enter_trace . '
    $loop_start_pos = pos($$STRING) // 0;
    ' . $lscode . '
    my $and_group_matched = 1;
    ' . $group_call . '
    unless (' . $and_result_condition . ') {
' . $miss_min_trace . '
     last;
    }

    my $loop_end_pos = pos($$STRING) // 0;
    LinkedSpec::RecognitionTransactionRuntime::assert_repetition_progress(
     $descr, $STRING, ' . _quote_perl_string($label) . ', $loop_start_pos, $loop_end_pos
    );

    ++$ccount;

    ' . $itcode . '

' . $max_continue_trace . '
   } continue {
    last if (pos($$STRING) // 0) <= $loop_start_pos;
   }

   if ($ccount < $min) {
    ' . $miss . $ir->{lxcode} . '
    return undef;
   }
   ' . $acceptance . '
   if ($ccount < $max) {
    ' . $ir->{excode} . '
    ' . $ir->{lxcode} . '
   }
   ' . $ir->{ecode} . '
   ' . $default_result . '
 ';
}

#------------------------------------------------------------------------------
# _emit_rep_acode_handler — repeat loop with min/max, acode dispatch.
#------------------------------------------------------------------------------
sub _emit_rep_acode_handler {
    my ($ir) = @_;
    my $label      = $ir->{label};
    my $storage    = $ir->{storage_name} // $label;
    my $handler_kind = $ir->{kind};
    my $trace_enabled = _trace_branches_enabled($ir);
    my $local_regexes = $ir->{local_regexes};
    my ($entry_initialization, $match_expr) = _choice_match_source($ir);
    my $min        = $ir->{rep_min};
    my $max        = $ir->{rep_max};
    my $lscode     = $ir->{lscode} || '';
    my $lecode     = $ir->{lecode} || '';
    my $default_result = $local_regexes ? 'return undef;' : 'return \@' . $storage . '_collect;';
    my $rule_scalar = _rule_scalar_declaration($ir);
    my $result_binding = '$' . $storage;
    my $result_alias = '';
    if ($storage eq 'minfo') {
        # A rule named minfo has a result scalar outside the per-match lexical.
        my $result_ref = _private_handler_variable($ir, '__ls_choice_result_ref');
        $result_alias = "   my $result_ref = \\$result_binding;\n";
        $result_binding = '$' . $result_ref;
    }
    my $return_target = $result_binding;
    my $collected_value = $return_target;
    my $private_capture = '';
    if (!length($rule_scalar) && @{$ir->{acodes_ref}}) {
        ($return_target, $collected_value, $private_capture) = _isolated_action_capture($ir, $result_binding);
        $private_capture = "    $private_capture\n";
    }
    my $collect = $local_regexes ? '' : 'push @' . $storage . '_collect, ' . $collected_value;
    my $entry_only_indices = $ir->{entry_only_acode_indices} // [];
    my $entry_only_flag = length($collect) && !$ir->{itcode} && @$entry_only_indices
        ? _private_handler_variable($ir, '__ls_entry_only_action')
        : '';
    my @collect_guards;
    push @collect_guards, '$LINDEX < ' . scalar(@{$ir->{acodes_ref}}) if $ir->{entry_regexes};
    push @collect_guards, '!' . $entry_only_flag if length($entry_only_flag);
    $collect .= ' if ' . join(' && ', @collect_guards) if length($collect) && @collect_guards;
    my $itcode = $ir->{itcode} || (length($collect) ? "$collect;" : '');
    my $gap_ex = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::install_tail($descr, $STRING, '
            . _quote_perl_string($label) . ', "EX");'
        : '';
    my $gap_e = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::install_tail($descr, $STRING, '
            . _quote_perl_string($label) . ', "E");'
        : '';
    my $structural_entry_arg = $ir->{entry_regexes}
        ? ', $LINDEX == ' . scalar(@{$ir->{acodes_ref}})
        : '';
    my $gap_candidate = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::install_candidate($descr, $STRING, $minfo, '
            . _quote_perl_string($label) . $structural_entry_arg . ');'
        : '';
    my $gap_ls = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::set_phase($descr, $STRING, '
            . _quote_perl_string($label) . ', "LS");'
        : '';
    my $gap_edge = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::set_phase($descr, $STRING, '
            . _quote_perl_string($label) . ', "edge");'
        : '';
    my $gap_le = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::set_phase($descr, $STRING, '
            . _quote_perl_string($label) . ', "LE");'
        : '';
    my $gap_commit = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::commit_candidate($descr, $STRING, '
            . _quote_perl_string($label) . ');'
        : '';
    my $gap_it = $ir->{capture_gaps}
        ? 'LinkedSpec::InterMatchGapRuntime::set_phase($descr, $STRING, '
            . _quote_perl_string($label) . ', "IT");'
        : '';

    my @acodes_transformed = map { _capture_action_returns($_, $return_target, 1) } @{$ir->{acodes_ref}};
    my $entry_only_declaration = '';
    if (length($entry_only_flag)) {
        # A child-entry-only action has no caller result to collect.
        $entry_only_declaration = "    my $entry_only_flag;\n";
        for my $action_index (@$entry_only_indices) {
            $acodes_transformed[$action_index] =
                "$entry_only_flag = 1;\n" . $acodes_transformed[$action_index];
        }
    }
    my $acodes = _build_acodes_dispatch_block(
        \@acodes_transformed,
        label => $label,
        handler_kind => $handler_kind,
        trace_enabled => $trace_enabled,
        match_index_expr => '$LINDEX',
    );
    my $lmatch = _build_lmatch_extraction(
        label => $label, handler_kind => $handler_kind, reuse_preamble_locals => 1,
        seed_root_entry => scalar @{$ir->{acodes_ref} || []},
    );
    my $loop_enter_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '    ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'loop_enter',
        taken_expr => '1',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "starting REP acode iteration" }',
    );
    my $match_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'match',
        taken_expr => 'defined($minfo) ? 1 : 0',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { defined($minfo) ? "match_index=$$minfo{index}" : "no_match" }',
    );
    my $miss_min_condition = _trace_branch_condition(
        enabled => $trace_enabled,
        label => $label,
        handler_kind => $handler_kind,
        branch => 'miss_min_satisfied',
        taken_expr => '$ccount >= $min',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "regex match was false" }',
    );
    my $iteration_success_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '    ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'iteration_result',
        taken_expr => '1',
        meta => [
            [ loop_count => '$ccount' ],
            [ match_index => '$LINDEX' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "return_ref=" . (ref(' . $collected_value . ') || "") }',
    );
    my $slot_trace = _choice_slot_observation_and_trace($ir, '    ');
    my $max_continue_trace = _trace_branch_statement(
        enabled => $trace_enabled,
        indent => '    ',
        label => $label,
        handler_kind => $handler_kind,
        branch => 'max_continue',
        taken_expr => '$ccount < $max',
        meta => [
            [ loop_count => '$ccount' ],
            [ rep_min => '$min' ],
            [ rep_max => '$max' ],
            [ pos => 'pos($$STRING)' ],
        ],
        details_expr => 'sub { "continue while loop_count < max" }',
    );

    my $miss = _recognition_miss_statement($label);
    my $before_attempt = _private_handler_variable($ir, '__ls_before_attempt');
    $rule_scalar = "   $rule_scalar\n" if length($rule_scalar);

    return <<"PERL";
${rule_scalar}${result_alias}   my \$min = $min;
   my \$max = $max;
   my \@${storage}_collect;
   my \$ccount = 0;
   $entry_initialization

   LINKEDSPEC_REPEATED_CHOICE: while (\$ccount < \$max) {
    $loop_enter_trace
    my $before_attempt = pos(\$\$STRING) // 0;
    my \$minfo = $match_expr;
    unless ($match_condition) {
     last LINKEDSPEC_REPEATED_CHOICE if $miss_min_condition;
     ${miss}return undef;
    }
    $slot_trace$lmatch
    $gap_candidate

    $gap_ls
    $lscode
    $gap_edge
${private_capture}${entry_only_declaration}    $acodes
    $gap_le
    $lecode
    $gap_commit
    $iteration_success_trace
    ++\$ccount;
    $gap_it
    $itcode
    $max_continue_trace
    last if (pos(\$\$STRING) // 0) <= $before_attempt;
   }

   if (\$ccount < \$min) { ${miss}return undef; }
   if (\$ccount < \$max) {
    $gap_ex
    $ir->{excode}
   }
   $gap_e
   $ir->{ecode}
   $default_result
PERL
}

#===========================================================================
# JSON/AST diagnostic backend — serializes HandlerIR to structured JSON.
# Uses JSON::PP (Perl core since 5.14) for safe, deterministic output.
#===========================================================================

#------------------------------------------------------------------------------
# _emit_handler_json — emit HandlerIR as a JSON document.
# Returns a JSON string with kind, label, cursor_policy, lifecycle slots,
# dispatch refs, and repetition bounds (where applicable).
#------------------------------------------------------------------------------
sub _emit_handler_json {
    my ($ir) = @_;
    return undef unless ref($ir) eq 'HASH';

    require JSON::PP;
    my $json = JSON::PP->new->canonical(1)->pretty(1);

    # Build a clean serializable structure — drop undef/empty values
    my %obj;
    $obj{kind}       = $ir->{kind};
    $obj{label}      = $ir->{label};
    $obj{cursor_policy} = $ir->{cursor_policy}
        if defined $ir->{cursor_policy} && length($ir->{cursor_policy});

    # Lifecycle slots (only include non-empty)
    foreach my $slot (qw(preamble lxcode lscode lecode ecode excode itcode)) {
        $obj{$slot} = $ir->{$slot} if defined $ir->{$slot} && length($ir->{$slot});
    }

    # Dispatch refs (acodes and bcodes)
    if (ref($ir->{acodes_ref}) eq 'ARRAY' && @{$ir->{acodes_ref}}) {
        $obj{acodes} = $ir->{acodes_ref};
    }
    if (ref($ir->{bcodes_ref}) eq 'HASH' && keys %{$ir->{bcodes_ref}}) {
        $obj{bcodes} = $ir->{bcodes_ref};
    }
    if (ref($ir->{bcalls_ref}) eq 'ARRAY' && @{$ir->{bcalls_ref}}) {
        $obj{bcalls} = $ir->{bcalls_ref};
    }

    # Repetition bounds (REP variants only)
    $obj{rep_min} = $ir->{rep_min} if defined $ir->{rep_min};
    $obj{rep_max} = $ir->{rep_max} if defined $ir->{rep_max};

    # Sequence count (AND_ACODE_SEQ variants)
    $obj{acode_count} = $ir->{acode_count} if defined $ir->{acode_count};

    return $json->encode(\%obj);
}

1;
