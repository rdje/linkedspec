use strict;
use warnings;
use LinkedSpec ();
use JSON::PP ();

my ($fixture, $trace) = @ARGV;
my $json = JSON::PP->new->canonical;
open my $file, '<', $fixture or die "$fixture: $!";
my $cases = $json->decode(do { local $/; <$file> });
close $file or die "$fixture: $!";
$| = 1;

for my $case (@$cases) {
    my ($id, $source, $inputs) = @$case{qw(id source inputs)};
    my (%context, $generated, @outcomes);
    LinkedSpec::configure_trace(trace_level => 'none', trace_log_mode => 'stdout', trace_log_file => '');
    my $parser = LinkedSpec::Get(\$source, top_rule => 'Top',
        runtime_ctx_ref => \%context, dump_parser_source => 1, parser_source_ref => \$generated);
    die $json->encode({id => $id, error => $context{last_error}}) unless $parser;
    for my $input (@$inputs) {
        my @events;
        my $remaining = $input;
        my $value = $parser->(\$remaining, {semantic_observation_sink => sub { push @events, $_[0] }});
        my $outcome = {
            input => $input, value => $value, error => $context{last_error},
            position => pos($remaining) // 0, events => [map { +{%$_} } @events],
        };
        if (defined $trace) {
            LinkedSpec::configure_trace(trace_level => 'debug', trace_log_mode => 'route', trace_log_file => $trace);
            my $traced_input = $input;
            $outcome->{traced_value} = $parser->(\$traced_input);
            LinkedSpec::configure_trace(trace_level => 'none', trace_log_mode => 'stdout', trace_log_file => '');
        }
        push @outcomes, $outcome;
    }
    my @emit = grep { /INITIAL_VALUE|EARLY_VALUE|END_VALUE|return.*copy|return.*collect/ }
        split /\n/, ($generated // '');
    print $json->encode({id => $id, outcomes => \@outcomes, emit => \@emit}), "\n";
}
