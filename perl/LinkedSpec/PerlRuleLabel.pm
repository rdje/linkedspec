package LinkedSpec::PerlRuleLabel;

use strict;
use warnings;
use B ();
use LinkedSpec::UnicodeXIDContinue ();

# Keep ASCII token boundaries. The pinned classifier decides membership for
# the non-ASCII candidates admitted by this lexical search.
sub rule_label_token_pattern {
 return qr/(?:[A-Za-z0-9_]|[^\x00-\x7F\s])+/;
}

sub is_rule_label {
 my ($label) = @_;
 return 0 unless defined($label) && !ref($label);
 return $label =~ /\A[A-Za-z0-9_]+\z/
  || LinkedSpec::UnicodeXIDContinue::is_xid_continue_string($label);
}

sub _host_identifier {
 my ($label) = @_;
 return $label =~ /\A\w+\z/
  && $label =~ /\A(?:_|\p{XID_Start})\p{XID_Continue}*\z/;
}

sub source_key {
 my ($label) = @_;
 return _host_identifier($label) ? $label : B::perlstring($label);
}

sub handler_call_source {
 my ($label, $entry_only) = @_;
 my $key = source_key($label);
 my $arguments = '$descr, $STRING, $minfo' . ($entry_only ? ', 1' : '');
 return '&{$$descr{spec}{'.$key.'}{handler}}('.$arguments.')' if $key eq $label;

 # Quoted keys work in both descriptor layouts. Generated source stores a
 # coderef directly, while the native descriptor stores a rule record.
 return 'do { my $__ls_rule_entry = $$descr{spec}{'.$key.'}; '
  .'(ref($__ls_rule_entry) eq "CODE" ? $__ls_rule_entry : $__ls_rule_entry->{handler})'
  .'->('.$arguments.') }';
}

sub storage_name {
 my ($label, @code) = @_;
 # Perl reserves @_ and $_ even though _ is a valid rule label.
 return $label if $label ne '_' && _host_identifier($label);

 # Reserve both the generated storage name and its collection spelling.
 my $authored = join("\n", map { $_ // '' } @code);
 my $base = '__ls_rule_storage';
 my $name = $base;
 my $suffix = 0;
 $name = $base . '_' . ++$suffix while $authored =~ /\b\Q$name\E(?:_collect)?\b/;
 return $name;
}

1;
