use strict;
use warnings;
use utf8;
use Test::More;
use JSON::PP ();
use LinkedSpec ();

my $source = <<'SPEC';
fn reduced(values) { return(values.sum().mul(2)) }
Top:: I {
 items=[2,4,6]; saved=copy(items); meta={"b":4,"a":2};
 direct=[items.sum().add(1),items.avg().add(1),items.median().add(1),items.range().add(1),items.min().add(1),items.max().add(1)];
 empty=[ [].sum().add(1),[].avg().add(1),[].median().add(1),[].range().add(1),[].min().add(1),[].max().add(1) ];
 selected=[ [[2,4]].first().sum().mul(2), [[2,4]].last().max().add(1) ];
 pipeline=[items.sorted().take(2).sum().add(1),meta.sorted_values().avg().mul(2)];
 overloads=[ [2,4].sum().min(3).add(1),[2,4].sum().max(8).sub(1),5.min(3).add(1),[3].first().min(2).add(1) ];
 text=[1,2].sum().cat(" total").uppercase(); bridge=[1,2].sum().cat(":a").split(":").last().uppercase(); even=[4,1,3,2].median().mul(2);
 function=reduced(items); invalid_source=["bad"].sum().add(1);
 order="";
 summed={order=cat(order,"S");items}.sum().add({order=cat(order,"A");items+=8;1});
 effects=0;
 bad_sum={effects=num_add(effects,1);[1]}.sum({effects=num_add(effects,1);1}).add(1);
 bad_avg={effects=num_add(effects,1);[1]}.avg({effects=num_add(effects,1);1}).add(1);
 bad_median={effects=num_add(effects,1);[1]}.median({effects=num_add(effects,1);1}).add(1);
 bad_range={effects=num_add(effects,1);[1]}.range({effects=num_add(effects,1);1}).add(1);
 deferred={|| return([1,2].sum().add(1)) }; deferred_result=deferred();
 return([direct,empty,selected,pipeline,overloads,text,bridge,even,function,invalid_source,summed,order,items,saved,bad_sum,bad_avg,bad_median,bad_range,effects,deferred_result,[1,2].sum().drop_front(1),[1,2].min().sorted()]);
}
SPEC
my $json = JSON::PP->new->canonical;
my $expected = $json->decode('[[13,5,5,5,3,7],[1,null,null,null,null,null],[12,5],[7,6],[4,7,4,3],"3 TOTAL","A",5,24,null,13,"SA",[2,4,6,8],[2,4,6],null,null,null,null,0,null,null,null]');
my %context;
my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
my $input = 'x';
my $actual = $parser->(\$input);
is($context{last_error}, undef, 'aggregate continuations have no runtime error') or diag("$context{last_error}");
is($json->encode($actual), $json->encode($expected), 'native aggregate results, overloads, order and scope');
my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => 'aggregate-numeric-receiver.spec');
my $loaded = eval "package LinkedSpec::AggregateNumericReceiverGenerated; $emitted; 1";
ok($loaded, 'fresh aggregate parser compiles') or diag($@);
if ($loaded) {
    my $fresh_input = 'x';
    my $fresh = eval { LinkedSpec::AggregateNumericReceiverGenerated::Execute(\$fresh_input) };
    is("$@", '', 'fresh aggregate execution has no thrown error');
    is($json->encode($fresh), $json->encode($expected), 'fresh aggregate results, overloads, order and scope');
}

my $selected_source = <<'SPEC';
fn smallest(values) { return(num_min(values)) }
Top:: I {
    values = ["3","1","2"];
    low = min(["2","1"]);
    high = max(["0","1"]);
    middle = median(["4","1","0"]);
    named_low = values.min();
    named_high = values.max();
    named_middle = values.median();
    pipeline = values.sorted().take(2).max();
    function_value = smallest(values);
    reduce = {|numbers| return([numbers.min(),max(numbers),median(numbers)]) };
    deferred = reduce(values);
    truth = min([and(1,1),3]);
    zero = median([and(0,1)]);
    boolean_max = {|value| return(max([value,-1])) };
    items = ["zero","one","two","three"];
    items[low] = "free min";
    items[high] = "free max";
    items[middle] = "free median";
    items[named_low] = "named min";
    items[named_high] = "named max";
    items[named_middle] = "named median";
    items[pipeline] = "pipeline max";
    items[function_value] = "function min";
    items[deferred[0]] = "callback min";
    items[deferred[1]] = "callback max";
    items[deferred[2]] = "callback median";
    controls = [sum([]),avg([]),median([]),range([]),min([]),max([]),
        sum([undef]),avg(["bad"]),median([""]),range([undef]),min([" 1"]),max(["bad"]),
        median(["2","4"]),min(["-2.5","-.5"]),max([".5","2.5"]),min(and(1,1),3),min(["١"])];
    return([[low,high,middle,named_low,named_high,named_middle,pipeline,function_value],
        deferred,[truth,zero,boolean_max(and(0,1))],items,join_values(",",values),controls]);
}
SPEC
my $selected_expected = $json->decode(<<'JSON');
[
  [1,1,1,1,3,2,2,1], [1,3,2], [true,false,false],
  ["zero","callback min","callback median","callback max"],
  "3,1,2", [0,null,null,null,null,null,null,null,null,null,null,null,3,-2.5,2.5,null,"\u0661"]
]
JSON

subtest 'selected aggregate values are numeric Array indexes' => sub {
    my @warnings;
    local $SIG{__WARN__} = sub { push @warnings, @_ };
    my %context;
    my $parser = LinkedSpec::Get(\$selected_source, runtime_ctx_ref => \%context);
    my $input = 'x';
    my $actual = $parser->(\$input);
    is($context{last_error}, undef, 'native index writes accept selected results');
    is($json->encode($actual), $json->encode($selected_expected), 'native values retain exact JSON kinds');

    my $emitted = LinkedSpec::emit_generated_source(
        \$selected_source, source_identity => 'aggregate-numeric-selected-kind.spec');
    my $loaded = eval "package LinkedSpec::AggregateNumericSelectedKindGenerated; $emitted; 1";
    ok($loaded, 'generated source compiles') or diag($@);
    if ($loaded) {
        my $fresh_input = 'x';
        my $fresh = eval { LinkedSpec::AggregateNumericSelectedKindGenerated::Execute(\$fresh_input) };
        is("$@", '', 'generated index writes accept selected results');
        is($json->encode($fresh), $json->encode($selected_expected), 'generated values retain exact JSON kinds');
    }
    is_deeply(\@warnings, [], 'decimal text, Booleans and legacy singleton preserve warning behavior');
};

subtest 'reducers preserve the source Array value kinds' => sub {
    my $preservation_source = "Top:: I {\n";
    my (@rows, @expected_rows);
    for my $example ([sum => 6], [avg => 2], [median => 2], [range => 2], [min => 1], [max => 3]) {
        my ($helper, $expected) = @$example;
        $preservation_source .= <<"SPEC";
    free_$helper = ["3","1","2"];
    receiver_$helper = ["3","1","2"];
    direct_$helper = $helper(free_$helper);
    method_$helper = receiver_$helper.$helper();
    callback_$helper = {|values, other| return([
        [$helper(values),copy(values)],
        [other.$helper(),copy(other)]
    ]) };
    deferred_$helper = callback_$helper(["3","1","2"],["3","1","2"]);
SPEC
        my $deferred = "deferred_$helper";
        push @rows, "[direct_$helper,copy(free_$helper)]", "[method_$helper,copy(receiver_$helper)]",
            "${deferred}[0]", "${deferred}[1]";
        push @expected_rows, map { [$expected, ['3','1','2']] } 1 .. 4;
    }
    $preservation_source .= <<'SPEC';
    invalid_values = ["3","1","bad"];
    invalid = [min(invalid_values),copy(invalid_values)];
SPEC
    $preservation_source .= '    return([' . join(',', @rows, 'invalid') . "]);\n}\n";
    push @expected_rows, [undef, ['3','1','bad']];
    my $expected = $json->encode(\@expected_rows);

    my %context;
    my $parser = LinkedSpec::Get(\$preservation_source, runtime_ctx_ref => \%context);
    my $input = 'x';
    my $actual = $parser->(\$input);
    is($context{last_error}, undef, 'native reductions finish');
    is($json->encode($actual), $expected, 'native results and source kinds are exact');

    my $emitted = LinkedSpec::emit_generated_source(
        \$preservation_source, source_identity => 'aggregate-numeric-source-preservation.spec');
    my $loaded = eval "package LinkedSpec::AggregateNumericSourceGenerated; $emitted; 1";
    ok($loaded, 'generated source compiles') or diag($@);
    if ($loaded) {
        my $fresh_input = 'x';
        my $fresh = eval { LinkedSpec::AggregateNumericSourceGenerated::Execute(\$fresh_input) };
        is("$@", '', 'generated reductions finish');
        is($json->encode($fresh), $expected, 'generated results and source kinds are exact');
    }
};

subtest 'wide whole Perl counts clip before indexing' => sub {
    my $spec = <<'SPEC';
Top::
 -> Done {
    items = [1,2];
    wide = 100000000000000000000.0;
    return([
        input_slice(1,wide), input_slice(4,wide), input_slice(1,2),
        input_slice(1,"1e+20"),
        input_slice(4,1), input_slice(5,1), input_slice(wide,1),
        input_slice("1",1), input_slice(-1,1),
        drop_front([1,2],wide), drop_front(items,wide), items.drop_front(wide),
        drop_front(items,"1e+20"), drop_front(items,"1"), drop_front(items,2.5),
        drop_front(items,-1), drop_front(items), items
    ]);
 }
Done:
 /x/
SPEC
    my $input = 'x🙂éZ';
    my $quoted_width = '1e+20';
    my $compatibility_slice = substr($input, 1, $quoted_width);
    my $expected = $json->encode([
        '🙂éZ', '', '🙂é', $compatibility_slice,
        '', undef, undef, '🙂', 'Z',
        [], [], [], [1,2], [2], [1,2], [1,2], [2], [1,2],
    ]);

    my %context;
    my $parser = LinkedSpec::Get(\$spec, runtime_ctx_ref => \%context);
    my $actual = $parser->(\$input);
    is($context{last_error}, undef, 'native helpers finish');
    is($json->encode($actual), $expected, 'native helpers clip native counts and retain compatibility');

    my $emitted = LinkedSpec::emit_generated_source(
        \$spec, source_identity => 'wide-slice-and-drop-counts.spec');
    my $loaded = eval "package LinkedSpec::WideCountGenerated; $emitted; 1";
    ok($loaded, 'generated source compiles') or diag($@);
    if ($loaded) {
        my $fresh_input = 'x🙂éZ';
        my $fresh = eval { LinkedSpec::WideCountGenerated::Execute(\$fresh_input) };
        is("$@", '', 'generated helpers finish');
        is($json->encode($fresh), $expected, 'generated helpers clip native counts and retain compatibility');
    }
};

subtest 'wide whole Perl array starts and counts' => sub {
    my $spec = <<'SPEC';
Top:: I {
    items = [1,2];
    wide = 100000000000000000000.0;
    calls = 0;
    takes = [take([1,2],wide), items.take(wide),
        take_last([1,2],wide), items.take_last(wide)];
    slices = [slice([1,2],1,wide), items.slice(1,wide), slice([1,2],wide),
        items.slice(wide,{calls=num_add(calls,1);1}), slice(items,1),
        slice(items,2,wide)];
    drops = [drop_back([1,2],wide), items.drop_back(wide)];
    quoted = [take(items,"1e+20"), slice(items,1,"1e+20"),
        take_last(items,"1e+20"), drop_back(items,"1e+20")];
    return([takes,slices,drops,quoted,items,calls]);
}
SPEC
    my $expected = $json->encode([
        [[1,2], [1,2], [1,2], [1,2]],
        [[2], [2], [], [], [2], []],
        [[], []],
        [[], [], [], [1,2]],
        [1,2], 1,
    ]);

    my %context;
    my $parser = LinkedSpec::Get(\$spec, runtime_ctx_ref => \%context);
    my $input = 'x';
    my $actual = $parser->(\$input);
    is($context{last_error}, undef, 'native helpers finish');
    is($json->encode($actual), $expected, 'native bounds preserve quoted counts and operand effects');

    my $emitted = LinkedSpec::emit_generated_source(
        \$spec, source_identity => 'wide-array-starts-and-counts.spec');
    my $loaded = eval "package LinkedSpec::WideArrayStartAndCountGenerated; $emitted; 1";
    ok($loaded, 'generated source compiles') or diag($@);
    if ($loaded) {
        my $fresh_input = 'x';
        my $fresh = eval { LinkedSpec::WideArrayStartAndCountGenerated::Execute(\$fresh_input) };
        is("$@", '', 'generated helpers finish');
        is($json->encode($fresh), $expected, 'generated bounds preserve quoted counts and operand effects');
    }
};

done_testing() unless caller;
1;
