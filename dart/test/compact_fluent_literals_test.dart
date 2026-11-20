import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

void assertConsumers(String source, Object? expected, {String input = 'x'}) {
  final spec = parseSpec(source, sourceId: 'compact-literals.spec');
  final compiled = compileSpec(spec);
  expect(LinkedSpecRuntimeEngine(compiled).execute(input).value, expected);
  final restored = SpecFile.fromJson(
    (jsonDecode(jsonEncode(spec.toJson())) as Map).cast<String, Object?>(),
  );
  expect(
    LinkedSpecRuntimeEngine(compileSpec(restored)).execute(input).value,
    expected,
  );
  expect(
    executeGeneratedParserV2(
      compiled,
      buildGeneratedRulePlan(compiled),
      input,
      spec.sourceId,
    ),
    expected,
  );
}

void main() {
  test('quoted compact arguments retain their exact authored expression', () {
    for (final argument in [r'"("', r'")"', r'"é🦀)("']) {
      final compact = parseSpec('Top::\n I.return($argument)\n /x/');
      final element = compact.rules.single.body.first;
      expect(
        (element.kind as CodeBlockBodyElementKind).code,
        'return($argument)',
      );
      expect(element.line, 2);
      expect(element.source, 'I');
      final expected = jsonDecode(argument);
      assertConsumers('Top:: I.return($argument) /x/', expected);
      assertConsumers('Top:: I { return($argument) } /x/', expected);
    }
  });

  test(
    'regex parentheses survive compact extraction and attached conditions',
    () {
      assertConsumers(r'Top:: I.return(matches(")", /\)/)) /x/', true);
      assertConsumers(
        r'Top:: I.when(matches(")", /\)/)) { return("yes") }.otherwise { return("no") } /x/',
        'yes',
      );
    },
  );

  test('an unfinished edge call cannot become a valid empty call', () {
    expect(
      () => parseSpec('Top::\n -> Child.return(\nChild: /x/'),
      throwsA(
        isA<SpecParseException>().having(
          (error) => error.line,
          'opening line',
          2,
        ),
      ),
    );
  });

  final cases = <(String, Object?)>[
    (r"')('", ')('),
    (r'"escaped \" ) ( end"', 'escaped " ) ( end'),
    (r'cat(")", "(")', ')('),
    (
      r'[matches(")", /\)/), matches("(", /[(]/), matches("}", /(})/)]',
      [true, true, true],
    ),
    (r'[/(8,2), / (8,2), /(8,/(4,2)), matches("x", /x/)]', [4, 4, 4, true]),
    (r'matches("a/b", /(a\/b)/)', true),
    (r'matches("ab", / (a b) $/x)', true),
    (
      r'["", [], {}, cat("a", "b")]',
      ['', <Object?>[], <String, Object?>{}, 'ab'],
    ),
  ];
  for (var index = 0; index < cases.length; index += 1) {
    final (argument, expected) = cases[index];
    test('compact lexical control $index', () {
      for (final gap in ['', ' ', '\t']) {
        assertConsumers('Top::\n I.return$gap($argument)\n /x/', expected);
      }
    });
  }

  test(
    'multiline compact calls preserve closing-line source and successors',
    () {
      for (final newline in ['\n', '\r\n']) {
        final source = 'Top::\n I.set(\n out, "(") E.return(\n out) /x/'
            .replaceAll('\n', newline);
        final spec = parseSpec(source);
        expect(spec.rules.single.body.map((element) => element.line), [
          2,
          3,
          4,
        ]);
        expect(
          (spec.rules.single.body[0].kind as CodeBlockBodyElementKind).code,
          'set(out, "(")',
        );
        expect(
          (spec.rules.single.body[1].kind as CodeBlockBodyElementKind).code,
          'return(out)',
        );
        assertConsumers(source, '(');
      }
    },
  );

  test('multiline compact header keeps its successor line', () {
    const source = 'Top:: I.return(\n "é🦀)(") /x/';
    final spec = parseSpec(source);
    expect(spec.rules.single.body.map((element) => element.line), [1, 2]);
    assertConsumers(source, 'é🦀)(');
  });

  test('multiline arguments work on edge and standalone fluent carriers', () {
    for (final edge in ['-> Child', '=> Child', 'Child']) {
      final source = 'Top::\n /x/\n $edge.return(\n "(")\nChild: /x/';
      assertConsumers(source, edge == '=> Child' ? ['('] : '(');
    }
    final standalone = parseSpec('Top::\n .return(\n "(")\n /x/');
    final chain =
        standalone.rules.single.body.first.kind as FluentChainBodyElementKind;
    expect(chain.calls.single.args.trim(), '"("');
    assertConsumers('Top::\n -> Child\n .return(\n "(")\nChild: /x/', '(');
  });

  test('multiline attached conditions keep their complete body and else', () {
    for (final owner in ['I', '-> Child']) {
      for (final (subject, expected) in [(')', 'yes'), ('x', 'no')]) {
        final source =
            'Top::\n $owner.when(\n matches("$subject", /\\)/)\n ) { return("yes") }.otherwise { return("no") }\n /x/\nChild: /x/';
        final spec = parseSpec(source);
        final kind = spec.rules.first.body.first.kind;
        final code = switch (kind) {
          CodeBlockBodyElementKind(:final code) => code,
          ActionEdgeBodyElementKind(:final code) => code,
          _ => null,
        };
        expect(code, contains('otherwise'));
        expect(code, contains('return("yes")'));
        assertConsumers(source, expected);
      }
    }
  });

  test('all malformed compact carriers reject at the opening call line', () {
    for (final owner in ['I', 'E', 'V', '', '-> Child', '=> Child', 'Child']) {
      for (final argument in ['', '"(', 'matches("x", /x']) {
        expect(
          () => parseSpec('Top::\n $owner.return($argument\nChild: /x/'),
          throwsA(
            isA<SpecParseException>()
                .having((error) => error.line, 'opening line', 2)
                .having(
                  (error) => error.message,
                  'diagnostic',
                  contains('unterminated argument list'),
                ),
          ),
        );
      }
    }
    expect(
      () => parseSpec('Top::\n I.set(\n out, "ok").return('),
      throwsA(
        isA<SpecParseException>().having(
          (error) => error.line,
          'second call line',
          3,
        ),
      ),
    );
    expect(
      () => parseSpec('Top::\n -> Child\n .return(\nChild: /x/'),
      throwsA(
        isA<SpecParseException>().having(
          (error) => error.line,
          'continuation line',
          3,
        ),
      ),
    );
  });

  test('multiline literal whitespace remains part of the argument value', () {
    assertConsumers('Top::\n I.return("a\n  (")\n /x/', 'a\n  (');
    assertConsumers('Top:: I { return("a\n  (") } /x/', 'a\n  (');
    assertConsumers(
      'Top::\n I.return(matches("a  (", /a\n  \\(/x))\n /x/',
      false,
    );
    assertConsumers(
      'Top::\n I.return(matches("a\n  (", /a\n  \\(/))\n /x/',
      true,
    );
  });

  test('division cannot borrow a slash from a following rule operand', () {
    for (final head in ['I.return(/(8,2))', 'I.return(\n /(8,2))']) {
      assertConsumers('Top:: $head /}/', 4);
    }
  });

  test('multiline grouped classes cannot close compact arguments early', () {
    assertConsumers('Top::\n I.return(matches(")", /([))])\n /x))\n /x/', true);
  });

  test('argument lookahead preserves detached statement boundaries', () {
    final spec = parseSpec('Top:: I.set(out, "ok")\n .return(out)\n /x/');
    expect(spec.rules.single.body[0].kind, isA<CodeBlockBodyElementKind>());
    expect(spec.rules.single.body[1].kind, isA<FluentChainBodyElementKind>());
    expect(spec.rules.single.body.map((element) => element.line), [1, 2, 3]);
    final bare = parseSpec('Top:: I.return\n ("x")');
    expect(
      (bare.rules.single.body[0].kind as CodeBlockBodyElementKind).code,
      'return()',
    );
    expect(bare.rules.single.body[1].kind, isA<RawBodyElementKind>());
  });

  test('bare and explicit empty calls retain their existing meaning', () {
    for (final spelling in ['.return', '.return()']) {
      final spec = parseSpec('Top:: I$spelling /x/');
      expect(
        (spec.rules.single.body.first.kind as CodeBlockBodyElementKind).code,
        'return()',
      );
      assertConsumers('Top:: I$spelling /x/', null);
    }
  });

  test(
    'authored compact example and emitted modules execute on reuse',
    () async {
      final source = File(
        '../examples/compact-fluent-literals.spec',
      ).readAsStringSync();
      final expected = [')', '(', ')(', 'é🦀)(', ')(', true, true];
      assertConsumers(source, expected);
      final root = Directory.current.parent;
      final scratchParent = Directory('${root.path}/.linkedspec-data/scratch')
        ..createSync(recursive: true);
      final scratch = scratchParent.createTempSync('dart-compact-literals-');
      try {
        File('${scratch.path}/generated.dart').writeAsStringSync(
          emitDartSourceV2(
            compileSpec(parseSpec(source)),
            'compact-example.spec',
          ),
        );
        File('${scratch.path}/division.dart').writeAsStringSync(
          emitDartSourceV2(
            compileSpec(parseSpec('Top:: I.return(/(8,2)) /x/')),
            'compact-division.spec',
          ),
        );
        File('${scratch.path}/main.dart').writeAsStringSync(r"""
import 'dart:convert';
import 'generated.dart' as generated;
import 'division.dart' as division;
void main() {
 print(jsonEncode([generated.execute('x'), division.execute('x'), generated.execute('x'), division.execute('x')]));
}
""");
        final result = await Process.run(Platform.resolvedExecutable, [
          '--packages=${Directory.current.path}/.dart_tool/package_config.json',
          '${scratch.path}/main.dart',
        ]);
        expect(
          result.exitCode,
          0,
          reason: '${result.stdout}\n${result.stderr}',
        );
        expect(jsonDecode((result.stdout as String).trim()), [
          expected,
          4,
          expected,
          4,
        ]);
      } finally {
        scratch.deleteSync(recursive: true);
      }
    },
  );
}
