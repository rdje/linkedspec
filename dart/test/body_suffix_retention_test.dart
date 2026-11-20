import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

SpecFile restore(SpecFile spec) => SpecFile.fromJson(
  (jsonDecode(jsonEncode(spec.toJson())) as Map).cast<String, Object?>(),
);

void assertRejected(String source, String fragment, int line) {
  final parsed = parseSpec(source, sourceId: 'body-suffix.spec');
  final raw = parsed.rules.first.body
      .where((element) => element.kind is RawBodyElementKind)
      .toList();
  expect(raw, isNotEmpty, reason: 'unsupported source must survive parsing');
  final element = raw.first;
  final text = (element.kind as RawBodyElementKind).text;
  expect(text, contains(fragment));
  expect(element.source, text);
  expect(element.line, line);
  expect(const LineSplitter().convert(source)[line - 1], contains(text));
  final error = isA<SpecValidationException>().having(
    (value) => value.message,
    'source diagnostic',
    contains('unrecognized body syntax at line $line: $text'),
  );
  for (final spec in [parsed, restore(parsed)]) {
    expect(() => validateSpec(spec), throwsA(error));
    expect(() => compileSpec(spec), throwsA(error));
  }
}

void assertConsumers(String source, Object? expected) {
  final parsed = parseSpec(source, sourceId: 'suffix-control.spec');
  final compiled = compileSpec(parsed);
  expect(LinkedSpecRuntimeEngine(compiled).execute('x').value, expected);
  expect(
    LinkedSpecRuntimeEngine(compileSpec(restore(parsed))).execute('x').value,
    expected,
  );
  expect(
    executeGeneratedParserV2(
      compiled,
      buildGeneratedRulePlan(compiled),
      'x',
      parsed.sourceId,
    ),
    expected,
  );
}

void main() {
  final malformed = <(String, String, String, int)>[
    ('regex header', 'Top:: /x/ @unexpected', '@unexpected', 1),
    ('regex body', 'Top::\n /x/ @unexpected', '@unexpected', 2),
    ('regex own line', 'Top::\n /x/\n @unexpected', '@unexpected', 3),
    (
      'explicit I header',
      'Top:: I { return("ok") } @unexpected\n /x/',
      '@unexpected',
      1,
    ),
    (
      'explicit I body',
      'Top::\n I { return("ok") } @unexpected\n /x/',
      '@unexpected',
      2,
    ),
    (
      'shorthand I body',
      'Top::\n { return("ok") } @unexpected\n /x/',
      '@unexpected',
      2,
    ),
    (
      'E header',
      'Top:: E { return("ok") } @unexpected\n /x/',
      '@unexpected',
      1,
    ),
    (
      'E body',
      'Top::\n E { return("ok") } @unexpected\n /x/',
      '@unexpected',
      2,
    ),
    (
      'action header',
      'Top:: -> Child @unexpected\nChild: /x/',
      '@unexpected',
      1,
    ),
    (
      'action body',
      'Top::\n -> Child @unexpected\nChild: /x/',
      '@unexpected',
      2,
    ),
    ('fluent Unicode suffix', 'Top::\n .Töp()\n /x/', 'öp()', 2),
    ('fluent hyphen suffix', 'Top::\n .Top-Rule()\n /x/', '-Rule()', 2),
    (
      'fluent unexpected suffix',
      'Top::\n .Top() @unexpected\n /x/',
      '@unexpected',
      2,
    ),
    ('fluent own line', 'Top::\n .Top()\n @unexpected\n /x/', '@unexpected', 3),
    ('fluent no ASCII prefix', 'Top::\n .öp()\n /x/', '.öp()', 2),
  ];
  for (final (name, source, fragment, line) in malformed) {
    test(
      'retains and rejects $name',
      () => assertRejected(source, fragment, line),
    );
  }
  final controls = <(String, String, Object?)>[
    ('regex header', 'Top:: /x/', null),
    ('regex body', 'Top::\n /x/', null),
    ('regex comment', 'Top::\n /x/ # comment @unexpected', null),
    ('E header', 'Top:: E { return("ok") }\n /x/', 'ok'),
    ('ASCII fluent', 'Top::\n .Top()\n /x/', null),
    ('fluent comment', 'Top::\n .Top() # comment @unexpected\n /x/', null),
  ];
  for (final (name, source, expected) in controls) {
    test('keeps valid $name', () => assertConsumers(source, expected));
  }

  test('multiline suffixes retain their actual closing-line origin', () {
    for (final (source, line) in [
      ('Top:: E {\n return("é🦀")\n } @unexpected\n /x/', 3),
      ('Top::\n E {\n return("é🦀")\n } @unexpected\n /x/', 4),
      ('Top:: E.return(\n "é🦀") @unexpected\n /x/', 2),
      ('Top::\n E.return(\n "é🦀") @unexpected\n /x/', 3),
      ('Top::\n .Top(\n "()") @unexpected\n /x/', 3),
      ('Top:: -> Child.return(\n "ok") @unexpected\nChild: /x/', 2),
      ('Top::\n => Child.return(\n "ok") @unexpected\nChild: /x/', 3),
      ('Top::\n -> Child\n .return(\n "ok") @unexpected\nChild: /x/', 4),
    ]) {
      for (final newline in ['\n', '\r\n']) {
        assertRejected(source.replaceAll('\n', newline), '@unexpected', line);
      }
    }
  });

  test(
    'recognized same-line successors and actual next headers remain parsed',
    () {
      const source =
          'Top:: I { set(out, "ok") } /x/ E { return(out) }\nOther: /y/';
      final parsed = parseSpec(source);
      expect(parsed.rules.map((rule) => rule.header.label), ['Top', 'Other']);
      expect(parsed.rules.first.body.length, 3);
      expect(
        parsed.rules.first.body.any(
          (element) => element.kind is RawBodyElementKind,
        ),
        isFalse,
      );
      assertConsumers(source, 'ok');
      assertConsumers(
        'Top::\n I { set(out, "ok") } E.return(out) /x/ # tail\nOther: /y/',
        'ok',
      );
    },
  );

  test(
    'header-shaped lifecycle compatibility preserves the typed action diagnostic',
    () {
      const code =
          r'value = observe_recognition(observation["nested"], call(Child))';
      FormatException? expected;
      try {
        parseActionBlock(code);
      } on FormatException catch (error) {
        expected = error;
      }
      expect(expected, isNotNull);
      for (final prefix in ['I ', '']) {
        for (final separator in [' ', '\n ']) {
          final parsed = parseSpec(
            'Top::$separator$prefix{ $code } Child::AND /x/',
          );
          expect(
            parsed.rules.single.body.any(
              (element) => element.kind is RawBodyElementKind,
            ),
            isFalse,
          );
          for (final spec in [parsed, restore(parsed)]) {
            expect(
              () => compileSpec(spec),
              throwsA(
                isA<FormatException>()
                    .having(
                      (error) => error.message,
                      'typed message',
                      expected!.message,
                    )
                    .having(
                      (error) => error.source,
                      'typed source',
                      expected.source,
                    )
                    .having(
                      (error) => error.offset,
                      'typed offset',
                      expected.offset,
                    ),
              ),
            );
          }
        }
      }
    },
  );

  test('unsupported-looking literal text is still data', () {
    assertConsumers('Top:: E { return("@unexpected") } /x/', '@unexpected');
    assertConsumers(
      r'Top:: I { return(matches("@unexpected", /@unexpected/)) } /x/',
      true,
    );
  });

  test(
    'programmatic Raw compatibility still validates rather than disappearing',
    () {
      final spec = parseSpec('Top:: /x/');
      final withRaw = SpecFile(
        sourceId: spec.sourceId,
        rules: [
          Rule(
            header: spec.rules.single.header,
            body: [
              ...spec.rules.single.body,
              const BodyElement(
                kind: RawBodyElementKind(text: '@unexpected'),
                source: '@unexpected',
                line: 7,
              ),
            ],
          ),
        ],
      );
      expect(
        () => compileSpec(restore(withRaw)),
        throwsA(
          isA<SpecValidationException>().having(
            (error) => error.message,
            'programmatic line',
            contains('line 7: @unexpected'),
          ),
        ),
      );
    },
  );

  test(
    'ordinary CLI rejects malformed source and keeps the valid route',
    () async {
      for (final source in [
        'Top:: /x/ @unexpected',
        'Top:: E { return("ok") } @unexpected /x/',
        'Top:: .Top() @unexpected /x/',
      ]) {
        final result = await Process.run(Platform.resolvedExecutable, [
          '--packages=${Directory.current.path}/.dart_tool/package_config.json',
          'bin/linkedspec_dart.dart',
          '--inline-spec',
          source,
          '--input',
          'x',
        ]);
        expect(
          result.exitCode,
          1,
          reason: '${result.stdout}\n${result.stderr}',
        );
        expect(result.stdout, '');
        expect(result.stderr, contains('parser compilation failed'));
      }
      final valid = await Process.run(Platform.resolvedExecutable, [
        '--packages=${Directory.current.path}/.dart_tool/package_config.json',
        'bin/linkedspec_dart.dart',
        '--inline-spec',
        'Top:: /x/ E { return("ok") } # comment',
        '--input',
        'x',
      ]);
      expect(valid.exitCode, 0, reason: '${valid.stdout}\n${valid.stderr}');
      expect(jsonDecode((valid.stdout as String).trim()), 'ok');
    },
  );

  test(
    'valid compiled source emits independent reusable modules after rejection',
    () async {
      final parent = Directory(
        '${Directory.current.parent.path}/.linkedspec-data/scratch',
      )..createSync(recursive: true);
      final scratch = parent.createTempSync('dart-suffix-controls-');
      try {
        for (final (name, value) in [
          ('first', 'ok'),
          ('second', 'tail-safe'),
        ]) {
          final source =
              'Top:: I { set(out, "$value") } /x/ E { return(out) } # comment';
          final compiled = compileSpec(parseSpec(source));
          File(
            '${scratch.path}/$name.dart',
          ).writeAsStringSync(emitDartSourceV2(compiled, 'suffix-$name.spec'));
        }
        File('${scratch.path}/main.dart').writeAsStringSync(r"""
import 'dart:convert';
import 'first.dart' as first;
import 'second.dart' as second;
void main() { print(jsonEncode([first.execute('x'), second.execute('x'), first.execute('x'), second.execute('x')])); }
""");
        final run = await Process.run(Platform.resolvedExecutable, [
          '--packages=${Directory.current.path}/.dart_tool/package_config.json',
          '${scratch.path}/main.dart',
        ]);
        expect(run.exitCode, 0, reason: '${run.stdout}\n${run.stderr}');
        expect(jsonDecode((run.stdout as String).trim()), [
          'ok',
          'tail-safe',
          'ok',
          'tail-safe',
        ]);
      } finally {
        scratch.deleteSync(recursive: true);
      }
    },
  );
}
