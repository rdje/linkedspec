use strict;
use warnings;
use Test::More;
use JSON::PP ();
use LinkedSpec ();

# TYPE-REFERENCE-BOOK.1.2.23.3.40.1.2. Match lexicals have one declaration owner.
my $json=JSON::PP->new->canonical->ascii->allow_nonref;
open my $fh,'<:raw','tests/fixtures/perl_blind_scalar_declarations.json' or die $!;
my $raw;{local $/;$raw=<$fh>}close $fh or die $!;
my $fixtures=JSON::PP->new->utf8->decode($raw);
my $number=0;
for my $fixture(@$fixtures) {
 subtest $fixture->{name} => sub {
  my($source,%context,@build,@emission,@load,$parser,$emitted,$loaded,$load_error)=($fixture->{source});
  {local $SIG{__WARN__}=sub{push @build,@_};$parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%context)}
  ok(ref($parser) eq 'CODE','native parser builds') or return;
  is_deeply(\@build,[],'native build has no warnings');
  {local $SIG{__WARN__}=sub{push @emission,@_};$emitted=LinkedSpec::emit_generated_source(\$source,source_identity=>'blind-scalar.spec')}
  is_deeply(\@emission,[],'emission has no warnings');
  my $package='LinkedSpec::BlindScalarDeclarationTest'.++$number;
  {local $SIG{__WARN__}=sub{push @load,@_};$loaded=eval "package $package; $emitted; 1";$load_error=$@}
  ok($loaded,'warning-enabled emitted source loads') or do{diag($load_error);return};
  is_deeply(\@load,[],'emitted loading has no warnings');
  is($json->encode($package->can('LinkedSpecGeneratedMetadata')->()),$json->encode($fixture->{expected_metadata}),'full generated metadata unchanged');
  for my $route(['native',$parser],['emitted',$package->can('Execute')]) {
   my($input,$value,$error,@warnings,$output)=($fixture->{input});
   {local *STDOUT;open STDOUT,'>:encoding(UTF-8)',\$output or die $!;
    local $SIG{__WARN__}=sub{push @warnings,@_};$value=eval{$route->[1]->(\$input)};$error=$@}
   is_deeply(\@warnings,[],"$route->[0] run has no warnings");
   is($json->encode($value),$json->encode($fixture->{expected}),"$route->[0] value and kinds preserved");
   is(pos($input),$fixture->{expected_cursor},"$route->[0] cursor preserved");
   if($fixture->{expected_error_code}) {
    my $record=$route->[0] eq 'native'?$context{last_error}:$error;
    ok(ref($record) eq 'HASH',"$route->[0] retains typed error record");
    is($record->{detail}{code},$fixture->{expected_error_code},"$route->[0] unsupported callback stays fail closed");
   } else {
    is("$error",'',"$route->[0] has no exception");
    ok(!$context{last_error},"$route->[0] has no context failure");
   }
  }
 };
}
subtest 'Perl declaration context preserves diagnostic IR' => sub {
 my $ir=LinkedSpec::HandlerVariantEmitter::_build_and_bcode_variant(
  label=>'Probe',bcodes_ref=>{Child=>'$Probe = "C";'},bcalls_ref=>['Child'],
 );
 $ir->{preamble}="my \$Probe;\n"; # Metadata is not physical context.
 my $before=$json->encode($ir);
 my $diagnostic=LinkedSpec::HandlerVariantEmitter::_emit_handler($ir,backend=>'json');
 my $context="my \$Probe;\n";
 is(LinkedSpec::HandlerVariantEmitter::_emit_handler($ir,
  backend=>'json',source_preamble=>$context),$diagnostic,'diagnostic JSON unchanged');
 my $without=LinkedSpec::HandlerVariantEmitter::_emit_handler($ir);
 my $with=LinkedSpec::HandlerVariantEmitter::_emit_handler($ir,source_preamble=>$context);
 like($without,qr/my \$Probe;/,'standalone body retains its declaration');
 unlike($with,qr/my \$Probe;/,'supplied declaration context owns the scalar');
 is($json->encode($ir),$before,'caller IR is not mutated by source rendering');
};

subtest 'blind AND generation is independent of package values' => sub {
 no warnings 'once';
 my $spec = <<'SPEC';
Top::AND
 /a/ I { return("parent") }
 => Child { return("edge") }

Child:
 I { return("child") }
SPEC

 my $reference;
 my $package_number = 0;
 for my $case (['unseeded',0,0], ['regex seed',1,0], ['I-block seed',0,1], ['both seeds',1,1]) {
  my ($name, $seed_regex, $seed_icode) = @$case;
  local @LinkedSpec::SpecEntry::REs = $seed_regex ? (qr/z/) : ();
  local $LinkedSpec::SpecEntry::and_icode = $seed_icode ? 'die "seeded lifecycle"' : undef;
  my @warnings;
  local $SIG{__WARN__} = sub { push @warnings, @_ };

  my $parser = LinkedSpec::Get(\$spec, trace_level => -1);
  ok(ref($parser) eq 'CODE', "$name native parser builds") or next;
  my $source = eval {
   LinkedSpec::emit_generated_source(\$spec, trace_level => -1, source_identity => 'blind-package-scope.spec')
  };
  ok(defined($source) && length($source), "$name emits source") or next;
  $reference = $source unless defined $reference;
  ok($source eq $reference, "$name emits identical source");

  my $package = 'LinkedSpec::BlindPackageStateTest'.++$package_number;
  my $loaded = eval "package $package;\n$source\n1";
  ok($loaded, "$name source loads independently") or next;
  for my $route (['native', $parser], ['emitted', $package->can('Execute')]) {
   my ($route_name, $execute) = @$route;
   for my $input ('a', 'z') {
    my $text = $input;
    my $value = eval { $execute->(\$text) };
    is("$@", '', "$name $route_name $input has no invocation error");
    is($value, 'edge', "$name $route_name $input invokes the blind edge");
    is(pos($text), 0, "$name $route_name $input preserves the entry cursor");
   }
  }
  is_deeply(\@warnings, [], "$name compiles and executes without warnings");
 }
};

subtest 'explicit blind AND match capture preserves literal and callable results' => sub {
 require LinkedRE;
 require LinkedSpec::SourceLocation;
 require LinkedSpec::RecognitionTransactionRuntime;
 require LinkedSpec::Trace;

 my $ir = LinkedSpec::HandlerVariantEmitter::_build_and_bcode_variant(
  label => 'Probe',
  cursor_policy => 'consume',
  REs => [qr/x/],
  and_icode => q{
   my $reader = sub { return "nested return"; "late" };
   return ["returning", $reader->(), $IMATCH];
  },
  bcodes_ref => {Child => q{$Probe = "child";}},
  bcalls_ref => ['Child'],
 );
 my $body = LinkedSpec::HandlerVariantEmitter::_emit_handler($ir);
 my $preamble = <<'PERL';
sub {
 my ($descr, $STRING, $info) = @_;
 my ($IMATCH, $IINDEX, $IPOS);
 my (@IMATCH_LIST, %IMATCH_HASH);
 LinkedSpec::SourceLocation::Runtime::ensure_authority($info, $STRING);
 $IPOS = LinkedSpec::SourceLocation::Runtime::capture_boundary_write_position(
  $info, $STRING, pos($$STRING), 'handler_entry',
 );
 my $__ls_recognition_invocation = LinkedSpec::RecognitionTransactionRuntime::enter_invocation(
  $descr, $STRING, $info, \$IPOS, 'Probe',
 );
PERL
 my @warnings;
 local $SIG{__WARN__} = sub { push @warnings, @_ };
 my $execute = eval "$preamble\n$body\n}";
 ok(ref($execute) eq 'CODE', 'emitted HandlerIR executes') or return;
 my $descriptor = {dependency_regex_map => {Probe => LinkedRE::oredRE(qr/x/)}};
 my $match = 'x';
 is_deeply($execute->($descriptor, \$match, {}), [['returning','nested return','x'],'child'],
  'I-block preserves its payload, reads its match, and collects the child result');
 is(pos($match), 1, 'match consumes the explicitly supplied parent regex');
 my $miss = 'z';
 is($execute->($descriptor, \$miss, {}), undef, 'a required parent miss yields null');
 is(pos($miss), 0, 'a required parent miss preserves the cursor');
 is_deeply(\@warnings, [], 'explicit match and miss run without warnings');
};

done_testing();
