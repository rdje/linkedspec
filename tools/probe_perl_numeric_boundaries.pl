use strict;
use warnings;
use JSON::PP;
use Scalar::Util qw(looks_like_number);
use LinkedSpec;

my ($check, $include_qualified) = (0, 0);
while (@ARGV && $ARGV[0] =~ /^--/) {
    my $flag = shift @ARGV;
    if ($flag eq '--check') { $check = 1; }
    elsif ($flag eq '--include-qualified') { $include_qualified = 1; }
    else { die "unknown option: $flag\n"; }
}
die "usage: probe_perl_numeric_boundaries.pl [--check] [--include-qualified] <fixture>\n"
    unless @ARGV == 1;
my $json = JSON::PP->new->canonical(1)->allow_nonref(1);
open my $input, '<', $ARGV[0] or die "$ARGV[0]: $!";
my $raw; { local $/; $raw = <$input>; }
close $input or die "$ARGV[0]: $!";
my $fixture = $json->decode($raw);
die "unsupported numeric fixture schema\n"
    unless $fixture->{schema} eq 'authored-dart-finite-numeric-contract-v1';
my $carrier = $fixture->{carrier};
my (@rows, $failed);
for my $entry (grep {
    $_->{origin} eq 'original11'
        || ($include_qualified && $_->{origin} eq 'qualified_reference')
} @{$fixture->{cases}}) {
    my $expression = $entry->{expression};
    my $source = "$carrier->{prefix}$expression$carrier->{suffix}";
    my $row = { id => $entry->{id}, expression => $expression };
    my %context;
    eval {
        my $lowering = LinkedSpec::call_spec_handler_subst('Top', "return($expression)");
        my $emitted;
        my $parser = LinkedSpec::Get(\$source,
            runtime_ctx_ref => \%context, dump_parser_source => 1,
            parser_source_ref => \$emitted);
        my $text = $carrier->{input};
        $row->{value} = $parser->(\$text);
        $row->{context_error} = $context{last_error};
        $row->{lowering_present} = index($emitted, $lowering) >= 0
            ? JSON::PP::true : JSON::PP::false;
        my $expected = $entry->{expected}{value};
        my $observed = $row->{value};
        # This peer probe compares finite value, including numeric text magnitude.
        # Perl scientific spelling does not ratify Dart's local text spelling.
        # Coerce only a copy: numeric comparison can change JSON::PP's scalar kind.
        my $same = !defined($expected) ? !defined($observed)
            : defined($observed) && looks_like_number($observed)
              && looks_like_number($expected) && $observed == $expected;
        $row->{matches_finite_value} = $same && !$row->{context_error}
            && $row->{lowering_present} ? JSON::PP::true : JSON::PP::false;
        1;
    } or do {
        $row->{error} = "$@";
        $row->{matches_finite_value} = JSON::PP::false;
    };
    $failed ||= !$row->{matches_finite_value};
    push @rows, $row;
}
print $json->encode(\@rows), "\n";
exit($check && $failed ? 1 : 0);
