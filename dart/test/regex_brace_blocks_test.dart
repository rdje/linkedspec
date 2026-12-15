import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

SpecFile programmatic(String code, {String? source}) {
  final header = parseSpec('Top::').rules.single.header;
  return SpecFile(
    sourceId: 'programmatic-regex-braces.spec',
    rules: [
      Rule(
        header: header,
        body: [
          BodyElement(
            kind: CodeBlockBodyElementKind(lifecycle: 'I', code: code),
            source: source ?? code,
            line: 7,
          ),
        ],
      ),
    ],
  );
}

void assertConsumers(SpecFile spec, Object? expected) {
  final compiled = compileSpec(spec);
  expect(LinkedSpecRuntimeEngine(compiled).execute('x').value, expected);
  final restored = SpecFile.fromJson(
    (jsonDecode(jsonEncode(spec.toJson())) as Map).cast<String, Object?>(),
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
      spec.sourceId,
    ),
    expected,
  );
}

void main() {
  test('action comments separate complete statements with original spans', () {
    const first = 'name="é#🦀"';
    const last = 'return(name)';
    for (final newline in ['\n', '\r', '\r\n']) {
      for (final separator in ['', ' ', '; ']) {
        final prefix = '# start$newline$first$separator# } ; ) 🦀$newline';
        final source = '$prefix$last # eof';
        final block = parseActionBlock(source);
        expect(block.source, source);
        expect(block.statements.map((s) => s.source), [first, last]);
        expect(block.statements.first.expr, isA<ActionAssignScalarExpr>());
        expect(block.statements.last.expr, isA<ActionCallExpr>());
        expect(block.statements.first.sourceSpan.start, source.indexOf(first));
        expect(block.statements.last.sourceSpan.toJson(), {
          'start': prefix.length,
          'end': prefix.length + last.length,
        });
      }
    }
    expect(parseActionBlock('# only').statements, isEmpty);
    final single = parseActionStatement('  $last # trailing');
    expect(single.source, last);
    expect(single.sourceSpan.start, 2);
    expect(single.expr, isA<ActionCallExpr>());
    expect(parseActionStatement('a()\nb() # tail').expr, isA<ActionRawExpr>());
  });

  test('action comments keep braces out of edge capture and validation', () {
    for (final newline in ['\n', '\r', '\r\n']) {
      const code = 'name="ok" # ignored }\nreturn(name)';
      final spec = parseSpec(
        'Top::\n /x/ -> Top {\n$code\n }\n'.replaceAll('\n', newline),
      );
      final edge =
          spec.rules.single.body.last.kind as ActionEdgeBodyElementKind;
      final authoredCode = code.replaceFirst('\n', newline);
      expect(edge.code, authoredCode);
      assertConsumers(spec, 'ok');
      assertConsumers(programmatic(authoredCode), 'ok');
    }
  });

  test('action comments protect nested branches and literal payloads', () {
    for (final (code, value) in <(String, Object)>[
      ('if(true) { # } ) ; " /\n name="ok" # {\n return(name)\n}', 'ok'),
      ('if(false) { return(0) } # }\nelse { return(7) }', 7),
      (
        'switch(1) { # }\ncase(1) { return(7) } # {\ndefault { return(0) } }',
        7,
      ),
      ('# " {\nname="a#b" # text\nreturn(name)', 'a#b'),
      ('name=/(14,2) # text\nreturn(name)', 7),
      ('rx=/(x)#y/ # }\nreturn(matches("x#y", /(x)#y/))', true),
    ]) {
      final spec = parseSpec('Top:: I {\n$code\n}\n /x/');
      assertConsumers(spec, value);
    }
    final malformed = parseSpec('Top:: I {\n return(1) # }\n');
    expect(
      () => compileSpec(malformed),
      throwsA(isA<SpecValidationException>()),
    );
  });

  test('action comments cannot provide a missing edge close', () {
    final closed = parseSpec('Top::|\n Child { rx=/(x)/ # }\n }\nChild: /x/');
    final kind = closed.rules.first.body.first.kind;
    expect(
      kind,
      isA<BareEdgeBodyElementKind>(),
      reason: kind.toJson().toString(),
    );
    expect((kind as BareEdgeBodyElementKind).code, 'rx=/(x)/ # }');
    final invalid = parseSpec('Top::|\n bad name=/x/');
    final declaration = invalid.rules.single.body.single.kind;
    expect((declaration as RegexBodyElementKind).slotId, 'bad name');
    expect(() => compileSpec(invalid), throwsA(isA<SpecValidationException>()));
    for (final marker in ['-> Top', '=> Top', 'Top', 'I.when(true)']) {
      for (final body in ['return(7)', 'return(7) # }', 'rx=/(x)/ # }']) {
        expect(
          () => parseSpec('Top::\n $marker { $body\n'),
          throwsA(isA<SpecParseException>().having((e) => e.line, 'line', 2)),
          reason: '$marker { $body',
        );
      }
    }
  });

  test('action comments end before synthesized branch closers', () {
    for (final condition in [true, false]) {
      final spec = parseSpec(
        'Top:: I.when($condition) { return(1) # yes\n'
        ' }.otherwise { return(2) # no\n }\n /x/',
      );
      assertConsumers(spec, condition ? 1 : 2);
    }
  });

  test('source block retains regex braces and exact source ownership', () {
    const code = r'return(matches("}", /(})/))';
    const block = 'I { $code }';
    final spec = parseSpec('Top::\n $block\n /x/', sourceId: 'brace.spec');
    final element = spec.rules.single.body.first;
    expect((element.kind as CodeBlockBodyElementKind).code, code);
    expect(element.source, block);
    expect(element.line, 2);
    assertConsumers(spec, true);
  });

  test('programmatic validation independently preserves regex braces', () {
    for (final pattern in ['/}/', '/(})/', '/[}]/', '/a{1}/']) {
      final subject = pattern == '/a{1}/' ? 'a' : '}';
      assertConsumers(
        programmatic('return(matches("$subject", $pattern))'),
        true,
      );
    }
  });

  final expressions = <(String, Object?)>[
    (
      r'[matches("}", /}/), matches("{", /[{]/), matches("}", /(?:}){1}/), matches("/", /[\/{ }]/), matches("x", /}/), /(8,2), / (8,2), "é🦀}"]',
      [true, true, true, true, false, 4, 4, 'é🦀}'],
    ),
    (r'if(true) { return(matches("}", /(})/)) }', true),
    (r'if(true) { return(matches("}", / (}) /x)) }', true),
    (
      r'return([matches("a}b", /a}b/), matches("}", "}"), matches("x", /x/), /(8,/(4,2)).add(1)])',
      [true, true, true, 5],
    ),
    ('return(matches("a}b", /a}\nb/x))', true),
    ('return("é🦀}\n{")', 'é🦀}\n{'),
  ];
  for (var index = 0; index < expressions.length; index += 1) {
    final (expression, expected) = expressions[index];
    final code = expression.startsWith('return') || expression.startsWith('if')
        ? expression
        : 'return($expression)';
    test('explicit and shorthand lexical controls $index', () {
      for (final marker in ['I ', '']) {
        final block = '$marker{\n $code\n }';
        for (final newline in ['\n', '\r\n']) {
          final source = 'Top::\n $block\n /x/'.replaceAll('\n', newline);
          final spec = parseSpec(source, sourceId: 'unicode-$index.spec');
          final element = spec.rules.single.body.first;
          expect(
            (element.kind as CodeBlockBodyElementKind).code,
            code.replaceAll('\n', newline),
          );
          expect(element.source, block.replaceAll('\n', newline));
          expect(element.line, 2);
          final authoredValue = expected is String
              ? expected.replaceAll('\n', newline)
              : expected;
          assertConsumers(spec, authoredValue);
        }
      }
      assertConsumers(programmatic(code), expected);
    });
  }

  test('all braced edge collectors preserve complete nested code', () {
    const code = 'if(true) {\r\n  return(matches("}", /(})/))\r\n}';
    for (final edge in ['-> Child', '=> Child', 'Child']) {
      final source = 'Top::\n /x/\n $edge { $code }\n\nChild:\n /x/';
      final spec = parseSpec(source);
      final kind = spec.rules.first.body[1].kind;
      final captured = switch (kind) {
        ActionEdgeBodyElementKind(:final code) => code,
        BlindEdgeBodyElementKind(:final code) => code,
        BareEdgeBodyElementKind(:final code) => code,
        _ => null,
      };
      expect(captured, code, reason: edge);
      assertConsumers(spec, edge == '=> Child' ? [true] : true);
    }
  });

  test('header inline and closing-line suffix ownership survives', () {
    const code = r'return(matches("}", /}/))';
    for (final source in [
      'Top:: I { $code } /x/',
      'Top::\n I {\n $code\n } /x/',
    ]) {
      final spec = parseSpec(source);
      expect(spec.rules.single.body.length, 2);
      assertConsumers(spec, true);
    }
  });

  test('division lookahead cannot consume a later rule regex', () {
    for (final division in ['/(8,2)', '/ (8,2)', '/(8,/(4,2))']) {
      final code = 'return($division)';
      final spec = parseSpec('Top:: I { $code }\n\nOther:\n /}/');
      expect(spec.rules.length, 2);
      expect(
        (spec.rules.first.body.single.kind as CodeBlockBodyElementKind).code,
        code,
      );
      assertConsumers(spec, 4);
    }
  });

  test('genuine multiline grouped regex keeps regex-first precedence', () {
    const code = 'return(matches("}", /(})\n/x))';
    final spec = parseSpec('Top:: I { $code } /x/\n\nOther:\n /}/');
    expect(spec.rules.length, 2);
    expect(
      (spec.rules.first.body.first.kind as CodeBlockBodyElementKind).code,
      code,
    );
    assertConsumers(spec, true);
  });

  test('malformed blocks reject in source and independent validation', () {
    for (final source in [
      r'Top:: I { return(matches("}", /}/))',
      r'Top:: I { return(matches("}", /}/)) } }',
      r'Top:: I { if(true) { return(matches("}", /}/)) }',
    ]) {
      expect(
        () => compileSpec(parseSpec(source)),
        throwsA(isA<SpecValidationException>()),
      );
    }
    for (final code in ['{', '}', '}{', r'{ return(matches("}", /}/))']) {
      expect(
        () => compileSpec(programmatic(code)),
        throwsA(isA<SpecValidationException>()),
      );
    }
    for (final (code, message) in [
      ('}}', "rule 'Top' has unbalanced braces: 2 unmatched close"),
      ('{{', "rule 'Top' has unbalanced braces: 2 unmatched open"),
      ('}{', "rule 'Top' has unbalanced braces: 1 unmatched close"),
    ]) {
      expect(
        () => compileSpec(programmatic(code)),
        throwsA(
          isA<SpecValidationException>().having(
            (error) => error.message,
            'message',
            message,
          ),
        ),
      );
    }
    final first = programmatic('}');
    final second = programmatic('{');
    final oppositeBlocks = SpecFile(
      sourceId: first.sourceId,
      rules: [
        Rule(
          header: first.rules.single.header,
          body: [...first.rules.single.body, ...second.rules.single.body],
        ),
      ],
    );
    expect(
      () => compileSpec(oppositeBlocks),
      throwsA(isA<SpecValidationException>()),
    );
    const code = r'return(matches("}", /}/))';
    expect(
      () => compileSpec(programmatic(code, source: 'I { $code')),
      throwsA(isA<SpecValidationException>()),
    );
    assertConsumers(programmatic(code, source: 'I { $code }'), true);
  });

  test(
    'emitted libraries execute independently and retain repeated results',
    () async {
      final scratch = Directory.systemTemp.createTempSync('dart-regex-braces-');
      try {
        const source =
            r'Top:: I { if(true) { return([matches("}", /(})/), /(8,2), "é🦀}"]) } } /x/';
        final compiled = compileSpec(
          parseSpec(source, sourceId: 'emitted-brace.spec'),
        );
        File(
          '${scratch.path}/generated.dart',
        ).writeAsStringSync(emitDartSourceV2(compiled, 'emitted-brace.spec'));
        final division = compileSpec(
          parseSpec('Top:: I { return(/(8,2)) }\nOther:\n /}/'),
        );
        File('${scratch.path}/division.dart').writeAsStringSync(
          emitDartSourceV2(division, 'division-boundary.spec'),
        );
        final profiles = <(String, String, Object?)>[
          (
            'comments',
            'Top::\n /x/ -> Top {\n  name="ok" # ignored }\n  return(name)\n }\n',
            'ok',
          ),
          (
            'compound',
            r'Top:: I { return([/(8,2), matches("}", /}/)]) }',
            [4, true],
          ),
          (
            'compact',
            r'Top:: I.return([/(8,2), matches("}", /}/)]) /x/',
            [4, true],
          ),
          (
            'condition',
            r'Top:: I.when(and(/(8,2), matches("}", /}/))) { return("yes") }.otherwise { return("no") } /x/',
            'yes',
          ),
          (
            'multiline',
            '''Top:: I {
label = "é🦀"
count = /(9,3)
text = "}
  tail"
return([count, matches(text, /}
  tail/), text, label])
}''',
            [3, true, '}\n  tail', 'é🦀'],
          ),
        ];
        for (final (name, profileSource, expected) in profiles) {
          final spec = parseSpec(profileSource, sourceId: '$name-braces.spec');
          assertConsumers(spec, expected);
          File('${scratch.path}/$name.dart').writeAsStringSync(
            emitDartSourceV2(compileSpec(spec), '$name-braces.spec'),
          );
        }
        File('${scratch.path}/main.dart').writeAsStringSync(r"""
import 'dart:convert';
import 'generated.dart' as generated;
import 'division.dart' as division;
import 'comments.dart' as comments;
import 'compound.dart' as compound;
import 'compact.dart' as compact;
import 'condition.dart' as condition;
import 'multiline.dart' as multiline;
void main() {
  print(jsonEncode([
    generated.execute('x'), generated.execute('x'),
    division.execute('x'), division.execute('x'),
    comments.execute('x'), comments.execute('x'),
    compound.execute('x'), compound.execute('x'),
    compact.execute('x'), compact.execute('x'),
    condition.execute('x'), condition.execute('x'),
    multiline.execute('x'), multiline.execute('x'),
  ]));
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
          [true, 4, 'é🦀}'],
          [true, 4, 'é🦀}'],
          4,
          4,
          for (final (_, _, expected) in profiles)
            for (var repeat = 0; repeat < 2; repeat += 1) expected,
        ]);
      } finally {
        scratch.deleteSync(recursive: true);
      }
    },
  );
}
