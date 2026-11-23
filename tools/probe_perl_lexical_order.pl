use strict;
use warnings;
use JSON::PP;
use LinkedSpec;

my $check = @ARGV && $ARGV[0] eq '--check' ? shift @ARGV : '';
die "usage: probe_perl_lexical_order.pl [--check] <fixture>\n" unless @ARGV == 1;
my $json = JSON::PP->new->canonical(1)->allow_nonref(1)->utf8(1);
open my $input, '<', $ARGV[0] or die "$ARGV[0]: $!";
my $raw; { local $/; $raw = <$input>; }
close $input or die "$ARGV[0]: $!";
my $fixture = $json->decode($raw);
die "unsupported lexical fixture schema\n"
    unless $fixture->{schema} eq 'authored-dart-lexical-order-contract-v1';
my $carrier = $fixture->{carrier};
my (@rows, $failed);
for my $entry (grep { $_->{peer} } @{$fixture->{cases}}) {
    my $expression = $entry->{expression};
    my $source = "$carrier->{prefix}$expression$carrier->{suffix}";
    my $row = {id => $entry->{id}, expression => $expression};
    my %context;
    my $producer_output = '';
    {
        local *STDOUT;
        open STDOUT, '>', \$producer_output or die "capture producer output: $!";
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
            $row->{matches_value} = !$row->{context_error} && $row->{lowering_present}
                && $json->encode($row->{value}) eq $json->encode($entry->{expected})
                ? JSON::PP::true : JSON::PP::false;
            1;
        } or do {
            $row->{error} = "$@";
            $row->{matches_value} = JSON::PP::false;
        };
    }
    $row->{producer_output} = $producer_output;
    $failed ||= !$row->{matches_value};
    push @rows, $row;
}
print $json->encode(\@rows), "\n";
exit($check && $failed ? 1 : 0);
