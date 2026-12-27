package LinkedSpec::PerlRuleLabel;

use strict;
use warnings;
use B ();

sub _host_identifier {
 my ($label) = @_;
 return $label =~ /\A(?:_|\p{XID_Start})\p{XID_Continue}*\z/;
}

sub source_key {
 my ($label) = @_;
 return _host_identifier($label) ? $label : B::perlstring($label);
}

sub handler_call_source {
 my ($label) = @_;
 my $key = source_key($label);
 return '&{$$descr{spec}{'.$key.'}{handler}}($descr, $STRING, $minfo)' if $key eq $label;

 # Quoted keys work in both descriptor layouts. Generated source stores a
 # coderef directly, while the native descriptor stores a rule record.
 return 'do { my $__ls_rule_entry = $$descr{spec}{'.$key.'}; '
  .'(ref($__ls_rule_entry) eq "CODE" ? $__ls_rule_entry : $__ls_rule_entry->{handler})'
  .'->($descr, $STRING, $minfo) }';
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
