#!/usr/bin/env perl
use strict;
use warnings;
use utf8;
use Test::More;

use File::Basename qw(dirname);
use File::Spec;
use JSON::PP ();

BEGIN {
 my $repo_root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
 unshift @INC, File::Spec->catdir($repo_root, 'perl');
}

use LinkedSpec;

my $repo_root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
my $contract_path = File::Spec->catfile(
 $repo_root,
 qw(capability_conformance scalar_text_contract.json),
);
open my $contract_fh, '<:encoding(UTF-8)', $contract_path
 or die "cannot read $contract_path: $!";
my $json = JSON::PP->new->canonical(1)->allow_nonref(1);
my $contract = $json->decode(do { local $/; <$contract_fh> });
close $contract_fh or die "cannot close $contract_path: $!";

is($contract->{format}, 1, 'scalar-text contract format is pinned');
is($contract->{contract_id}, 'linkedspec-scalar-text-v1', 'scalar-text contract id is pinned');
is_deeply($contract->{retired_names}, ['concat'], 'retired concat is not restored by coercion parity');
ok(!defined($contract->{policy}{codeblock}), 'codeblock is explicitly non-text');

my $spec = $contract->{spec_source};
my $parser = LinkedSpec::Get(\$spec);
ok(ref($parser) eq 'CODE', 'Perl reference compiles the neutral scalar-text fixture');
my $input = 'xx';
is_deeply($parser->(\$input), $contract->{expected}, 'Perl reference matches the neutral scalar-text fixture');

my $retired = LinkedSpec::call_spec_handler_subst('Top', 'return(concat("a", "b"))');
like($retired, qr/LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:concat/, 'retired concat remains unsupported');

my $arity_path = File::Spec->catfile($repo_root, 'examples', 'cat-arity.spec');
open my $arity_fh, '<:encoding(UTF-8)', $arity_path or die "cannot read $arity_path: $!";
my $arity_source = do { local $/; <$arity_fh> };
close $arity_fh or die "cannot close $arity_path: $!";
my %cat_ctx;
my $cat_parser = LinkedSpec::Get(\$arity_source, runtime_ctx_ref => \%cat_ctx);
ok(ref($cat_parser) eq 'CODE', 'reference compiles the public cat arity example');
my $cat_input = 'xy';
my $cat_value = eval { $cat_parser->(\$cat_input) };
is($@, '', 'invalid cat arities do not throw');
is_deeply($cat_value, [undef, undef, 'ab', 'é🦀12', '', undef, undef, undef, undef,
 [undef, 0], ['ab', 'LR'], [undef, 'LR'], undef],
 'cat arity, typed fragments, operand effects and variable shadowing follow the contract');
ok(!defined($cat_ctx{last_error}), 'invalid cat arities add no runtime diagnostic');

my $collision = 'fn cat(value) { return(value) }' . "\nTop:: I { return(cat(\"a\")) }\n";
my %collision_ctx;
my $collision_parser = LinkedSpec::Get(\$collision, runtime_ctx_ref => \%collision_ctx);
ok(ref($collision_parser) ne 'CODE', 'user functions cannot replace the builtin cat helper');
like($collision_ctx{last_error}{detail}, qr/collides with built-in helper\/control name 'cat'/,
 'cat function collision retains its registry diagnostic');

done_testing;
