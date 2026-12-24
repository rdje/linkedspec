import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

String fixture(String name, String extension) {
  final repositoryRoot = Directory.current.parent;
  return File.fromUri(
    repositoryRoot.uri.resolve('tests/fixtures/$name.$extension'),
  ).readAsStringSync();
}

void assertConsumers(String source, Object? expected) {
  final parsed = parseSpecWithStagedUserFunctionDefinitions(source);
  final compiled = compileSpec(parsed);
  final actual = LinkedSpecRuntimeEngine(compiled).execute('x').value;
  expect(actual, expected, reason: 'native: ${jsonEncode(actual)}');
  final restored = SpecFile.fromJson(
    (jsonDecode(jsonEncode(parsed.toJson())) as Map).cast<String, Object?>(),
  );
  expect(
    LinkedSpecRuntimeEngine(compileSpec(restored)).execute('x').value,
    expected,
  );
  expect(
    executeGeneratedParserV2(
      compiled,
      buildGeneratedRulePlan(compiled),
      'x',
      'scalar-string-results.spec',
    ),
    expected,
  );
}

void main() {
  test('cat renders finite numeric fragments in plain decimal', () {
    final smallest = '0.${'0' * 323}5';
    final largest = '17976931348623157${'0' * 292}';
    assertConsumers(
      '''
Top::
 I {
   small = 0.0000001;
   deferred = {|| return(cat(0.0000001, "!")) };
   return([
     cat(100000000000000000000.0, ""),
     cat(-100000000000000000000.0, ""),
     small.cat("!"),
     cat(1.0000000000000002, ""),
     cat(num_div(1, 16777216), ""),
     cat(1000000000000000100.0, ""),
     cat(-0.0, ""),
     cat("-0", "", "-0.0", "1e+20"),
     deferred(),
     cat(9007199254740993, ""),
     cat($smallest, ""),
     cat($largest.0, "")
   ])
 }
 /x/
''',
      [
        '100000000000000000000',
        '-100000000000000000000',
        '0.0000001!',
        '1.0000000000000002',
        '0.00000005960464477539063',
        '1000000000000000100',
        '0',
        '-0-0.01e+20',
        '0.0000001!',
        '9007199254740993',
        smallest,
        largest,
      ],
    );
  });

  test(
    'basic scalar String producers retain Unicode strict null and eager order',
    () {
      assertConsumers(
        r'''Top:: I { source="a-b";order="";value=replace_substr({order=cat(order,"S");source},{order=cat(order,"O");source="changed";"-"},{order=cat(order,"N");"_"});return([[trim(" a "),lowercase("AB"),uppercase("ab"),replace_substr("a-b","-","_"),rm_prefix("pre_a","pre_"),rm_suffix("a_end","_end"),substr("abc",1),cat("a","b")],[lowercase("ΟΣ"),uppercase("Straße ﬃ"),substr("a🙂b",1,1)],cat(undef,"x"),value,order,source]); }''',
        jsonDecode(
          r'''[["a","ab","AB","a_b","a","a","bc","ab"],["ος","STRASSE FFI","🙂"],null,"a_b","SON","changed"]''',
        ),
      );
    },
  );
  test(
    'identity producers preserve Number Boolean String and explicit null operands',
    () {
      assertConsumers(
        r'''Top:: I { return([replace_substr(0,"","X"),rm_prefix(0,"x"),rm_suffix(0,"x"),rm_prefix(false,"x"),rm_suffix(false,"x"),rm_prefix("0","x"),replace_substr("abc",undef,"x"),replace_substr("abc","a",undef),rm_prefix("abc",undef),rm_suffix("abc",undef)]); }''',
        [0, 0, 0, false, false, '0', null, null, null, null],
      );
    },
  );
  test('receiver scalar and shape boundaries preserve prefix effects', () {
    assertConsumers(
      r'''Top:: I { order="";value={order=cat(order,"S");" a "}.trim().cat({order=cat(order,"C");"!"}).take({order=cat(order,"A");1});bad_order="";bad={bad_order=cat(bad_order,"S");"a"}.replace_substr({bad_order=cat(bad_order,"A");"x"}).cat({bad_order=cat(bad_order,"C");"!"});return([value,order,bad,bad_order]); }''',
      [null, 'SC', null, ''],
    );
  });

  test(
    'existing scalar String producers preserve values Unicode identity and indices',
    () {
      assertConsumers(
        r'''Top:: I { raw=[trim(" a "),lowercase("AB"),uppercase("ab"),replace_substr("a-b","-","_"),rm_prefix("pre_a","pre_"),rm_suffix("a_end","_end"),substr("abc",1),cat("a","b")];identity=[replace_substr(0,"","X"),rm_prefix(0,"x"),rm_suffix(false,"x")];values=["zero","one"];values[rm_prefix(0,"x")]="prefix";values[rm_suffix(1,"x")]="suffix";unicode=[lowercase("ΟΣ"),uppercase("Straße ﬃ"),substr("a🙂b",1,1)];source="a-b";order="";replaced=replace_substr({order=cat(order,"S");source},{order=cat(order,"O");source="changed";"-"},{order=cat(order,"N");"_"});return([raw,identity,values,unicode,replaced,order,source,cat(undef,"x")]); }''',
        jsonDecode(
          r'''[["a","ab","AB","a_b","a","a","bc","ab"],[0,0,false],["prefix","suffix"],["ος","STRASSE FFI","🙂"],"a_b","SON","changed",null]''',
        ),
      );
    },
  );
  test(
    'scalar String results preserve kinds bridges shapes and source snapshots',
    () {
      assertConsumers(
        fixture('scalar_string_result_receiver_values', 'spec'),
        jsonDecode(fixture('scalar_string_result_receiver_values', 'json')),
      );
    },
  );
  test(
    'substring guards preserve eager operands and reference argument semantics',
    () {
      assertConsumers(
        r'''Top:: I { order="";source=substr({order=cat(order,"S");undef},{order=cat(order,"I");0},{order=cat(order,"L");1});start=substr("abc",undef);return([source,start,undef.substr(0),"abc".substr(undef),substr("abc",0,undef),order,substr("abc",1.5),substr("abc",-1,1),substr("abc",0,1.5),substr("abc",0,-1),substr("abc",true)]); }''',
        [null, null, null, null, null, 'SIL', 'abc', 'a', '', '', 'bc'],
      );
    },
  );
  test('named target regex mutation keeps its dedicated overload', () {
    assertConsumers(
      r'''Top:: I { text="aba";substr(text,/a/,"x","g");other="aba";regex_subst(other,/a/,"y","");return([text,other]); }''',
      ['xbx', 'yba'],
    );
  });

  test(
    'named target substitution rejects unsupported flags in each carrier',
    () {
      for (final call in [
        'regex_subst(text, /A/, "X", e)',
        'substr(Top, text, /A/, "X", "ge")',
      ]) {
        final parsed = parseSpecWithStagedUserFunctionDefinitions(
          'Top:: I { text = "AA"; $call; return(text) } /x/',
        );
        final compiled = compileSpec(parsed);
        final restored = SpecFile.fromJson(
          (jsonDecode(jsonEncode(parsed.toJson())) as Map)
              .cast<String, Object?>(),
        );
        final invalidFlags = throwsA(
          predicate<Object>(
            (error) => error.toString().contains('invalid flags'),
          ),
        );
        for (final candidate in [compiled, compileSpec(restored)]) {
          expect(
            () => LinkedSpecRuntimeEngine(candidate).execute('x'),
            invalidFlags,
          );
        }
        expect(
          () => executeGeneratedParserV2(
            compiled,
            buildGeneratedRulePlan(compiled),
            'x',
            'substitution-flags.spec',
          ),
          invalidFlags,
        );
      }
    },
  );

  test('statement substitution applies extended spacing exactly once', () {
    assertConsumers(
      r'''Top:: I {
        explicit = "AA aa";
        regex_subst(explicit, /a a/, "X", gix);
        slash = "AA";
        substr(Top, slash, /A A/x, "Y", "");
        repeated = "A A";
        regex_subst(repeated, /A\ A/x, "Z", "x");
        return([explicit, slash, repeated]);
      } /x/''',
      ['X X', 'Y', 'Z'],
    );
  });

  test(
    'scoped regex substitution updates the named scalar in each carrier',
    () {
      for (final helper in ['substr', 'regex_subst']) {
        assertConsumers(
          '''
Top::
 I {
   text = "AA";
   $helper(Top, text, /A/, "X", "g");
   tree = ["leaf"];
   tree.map_leaves!() { $helper(Top, text, /X/, "Y", g); return(text) };
   slices = ["leaf"];
   sample = "abcd";
   slices.map_leaves!() { substr(sample, 1, 2) };
   return([text, tree, slices]);
 }
 /x/
''',
          [
            'YY',
            ['YY'],
            ['bc'],
          ],
        );
      }
    },
  );
}
