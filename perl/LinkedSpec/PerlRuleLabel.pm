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
