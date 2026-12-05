#!/usr/bin/env perl
use strict;
use warnings;
use utf8;

use FindBin qw($Bin);
use Test::More;

use lib "$Bin/../perl";
use LinkedSpec ();

sub slurp {
 my ($path) = @_;
 open my $fh, '<:raw', $path or die "cannot read $path: $!";
 local $/;
 my $bytes = <$fh>;
 close $fh or die "cannot close $path: $!";
 return $bytes
}

my $grammar = slurp("$Bin/../specs/spec.spec");
my $parser = LinkedSpec::Get(\$grammar, top_rule => 'spec_file');
ok(ref($parser) eq 'CODE', 'permanent self-hosted grammar compiles');

sub parse_source {
 my ($source) = @_;
 my $input = $source;
 return $parser->(\$input)
}

my $explicit = parse_source(qq{Top::\n I { return("same") }\n});
my $shorthand = parse_source(qq{Top::\n { return("same") }\n});

is_deeply(
 $explicit,
 [[
  {type => 'rule', label => 'Top', top => 1, mode => ''},
  {
   type => 'lifecycle',
   marker => 'I',
   code => '{ return("same") }',
   source_form => 'explicit',
  },
 ]],
 'reserved explicit I is owned by lifecycle syntax rather than a bare edge',
);
is_deeply(
 $shorthand,
 [[
  {type => 'rule', label => 'Top', top => 1, mode => ''},
  {
   type => 'lifecycle',
   marker => 'I',
   code => '{ return("same") }',
   source_form => 'bare',
  },
 ]],
 'standalone block projects as lifecycle I with bare provenance',
);

my $explicit_semantic = {%{$explicit->[0][1]}};
my $shorthand_semantic = {%{$shorthand->[0][1]}};
delete $explicit_semantic->{source_form};
delete $shorthand_semantic->{source_form};
is_deeply($shorthand_semantic, $explicit_semantic, 'explicit and shorthand projections are semantically equal');

for my $marker (qw(I LS LE LX E EX IT)) {
 my $ast = parse_source("Top::\n $marker { return(\"$marker\") }\n");
 is($ast->[0][1]{type}, 'lifecycle', "$marker complete-line block retains lifecycle ownership");
 is($ast->[0][1]{marker}, $marker, "$marker marker is preserved");
 ok(!exists($ast->[0][1]{targets}), "$marker is never projected as a bare-edge target");
}

subtest 'lifecycle fluents retain marker ownership across indentation' => sub {
 for my $marker (qw(I LS LE LX E EX IT)) {
  my $fluent = qq~$marker .return(cat("$marker", "}"))~;
  for my $indent ('', ' ', "\t") {
   my $ast = parse_source("Top::\n$indent$fluent\n");
   is_deeply($ast->[0][1], {type => 'lifecycle', marker => $marker, fluent => '1', raw => $fluent},
    "$marker keeps its complete chain at indentation ".unpack('H*', $indent));
  }
 }

 my $with_body = qq~LS.when(1) {\n return(cat("body", "}"))\n}~;
 my $attached = parse_source("Top::\n\t$with_body\n IChild.return(\"neighbor\")\n");
 is_deeply($attached->[0][1], {type => 'lifecycle', marker => 'LS', fluent => '1', raw => $with_body},
  'an indented fluent retains its multiline attached body');
 is_deeply($attached->[0][2], {type => 'bare_edge', target => 'IChild', index => undef,
   fluent => '.return("neighbor")', source_form => 'bare'}, 'a marker-prefixed ordinary label remains an edge');

 my $header = parse_source('Top:: I.return("inline")');
 is_deeply($header->[0][1], {type => 'lifecycle', marker => 'I', fluent => '1', raw => 'I.return("inline")'},
  'header-rest lifecycle fluent retains marker ownership');

 my $indexed = parse_source("Top::\n I[second].return(\"indexed\")\n");
 is_deeply($indexed->[0][1], {type => 'bare_edge', target => 'I', index => 'second',
   fluent => '.return("indexed")', source_form => 'bare'}, 'an indexed comparison edge retains its selector');
};

subtest 'bare fluent edges retain optional attached block text' => sub {
 my $bare = {
  type => 'bare_edge',
  target => 'Child',
  index => '1',
  fluent => '.with()',
  source_form => 'bare',
 };
 for my $value (qw(a b)) {
  my $body = qq[{ return("$value") }];
  my $ast = parse_source("Top::\n Child[1].with() $body\n");
  is_deeply($ast->[0][1], {%$bare, code => $body}, "indexed fluent retains the $value body");
 }

 my $nested = <<'BLOCK';
{
 if (1) { return("}") }
 return('{')
}
BLOCK
 chomp $nested;
 my $inline = parse_source("Top:: Child[second].with() $nested\nFollowing: /b/\n");
 is_deeply(
  $inline->[0][1],
  {%$bare, index => 'second', code => $nested},
  'header-rest member retains the named selector and complete string-aware nested block',
 );
 is($inline->[1][0]{label}, 'Following', 'a following paragraph remains independent');

 my $unindexed = parse_source("Top::\n Child.with() $nested\n");
 is_deeply(
  $unindexed->[0][1],
  {%$bare, index => undef, code => $nested},
  'an absent selector preserves its null value and leaves the chain and block intact',
 );
 is_deeply(parse_source("Top::\n Child[1].with()\n")->[0][1], $bare, 'a bare fluent without a block keeps its original fields');
 is_deeply(
  parse_source("Top::\n Child[1].with() {}\n")->[0][1],
  {%$bare, code => '{}'},
  'an empty attached block retains its braces',
 );

 my $body = '{ return("control") }';
 for my $case (['->', 'action_edge'], ['=>', 'blind_edge']) {
  my ($operator, $type) = @$case;
  my $edge = "$operator Child.with() $body";
  is_deeply(
   parse_source("Top::\n $edge\n")->[0][1],
   {type => $type, target => 'Child', fluent => '1', raw => $edge},
   "$type fluent keeps its complete raw source",
  );
 }
 is_deeply(
  parse_source("Top::\n Child[1] | Other $body\n")->[0][1],
  {type => 'bare_edge', targets => 'Child[1] | Other', code => $body, source_form => 'bare'},
  'a grouped bare edge retains its shared block field',
 );

 for my $member ('Child[1]', '-> Child[1]') {
  my $source = "Top::\n $member.if(1) { return(\"marked\") }\nChild:\n /a/\n second=/b/\n";
  my $runtime = LinkedSpec::Get(\$source);
  my $input = 'b';
  is($runtime->(\$input), 'marked', "$member primary parser executes the attached conditional");
 }
};

subtest 'bare fluent selector participation preserves the whole chain' => sub {
 my $chain = '.if(1).return(match_text()).endif()';
 for my $fixture (['Child', undef, 'a'], ['Child[1]', '1', 'b'], ['Child[second]', 'second', 'b']) {
  my ($target, $selector, $expected) = @$fixture;
  my $source = "Top:: $target$chain\nChild:\n /a/\n second=/b/\n";
  is_deeply(
   parse_source($source)->[0][1],
   {
    type => 'bare_edge', target => 'Child', index => $selector,
    fluent => $chain, source_form => 'bare',
   },
   "$target preserves its selector and complete chain at the header boundary",
  );
  my $runtime = LinkedSpec::Get(\$source);
  my $input = $expected;
  is($runtime->(\$input), $expected, "$target executes the selected regex slot through the primary parser");
 }
};

done_testing();
