import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

final _fixture = _loadFixture();

Map<String, Object?> _loadFixture() {
  final source = File('../tests/fixtures/dart_quantifier_literal_cases.json');
  return (jsonDecode(source.readAsStringSync()) as Map).cast<String, Object?>();
}

Iterable<Map<String, Object?>> _rows(String section) =>
    (_fixture[section] as List).map(
      (row) => (row as Map).cast<String, Object?>(),
    );

SpecFile _spec(String pattern, {required bool restored}) {
  final parsed = parseSpec(
    'Top::\n -> Done { return("hit") }\n\nDone:\n /$pattern/\n',
  );
  return restored
      ? SpecFile.fromJson(
          (jsonDecode(jsonEncode(parsed.toJson())) as Map)
              .cast<String, Object?>(),
        )
      : parsed;
}

FormatException _formatError(void Function() compile) {
  try {
    compile();
  } on FormatException catch (error) {
    return error;
  }
  fail('Expected the existing regex FormatException boundary');
}

void main() {
  for (final row in [..._rows('intake'), ..._rows('contexts')]) {
    final pattern = row['pattern'] as String;
    final input = row['input'] as String;
    final normalized = row['normalized'] as String;
    final expected = row['matches'] as bool;

    test('${row['id']} public pattern, match and capture identity', () {
      // Literal expected text and matches are authored independently of the
      // adapter. The SDK executes that explicit target as a second oracle.
      final oracle = RegExp(
        normalized,
        unicode: pattern.runes.any((scalar) => scalar > 0xffff),
      );
      expect(
        oracle.hasMatch(input),
        expected,
        reason: 'authored target oracle',
      );
      if (row.containsKey('raw_host_matches')) {
        expect(RegExp(pattern).hasMatch(input), row['raw_host_matches']);
      }
      final alternation = RuntimeRegexAlternation.compile([pattern]);
      final alternative = alternation.alternatives.single;
      expect(alternative.pattern, pattern, reason: 'authored identity');
      expect(alternative.index, 0);
      expect(
        alternative.regex.pattern,
        normalized,
        reason: 'only token rewrite',
      );
      final match = alternation.consumeMatch(input, 0);
      expect(match != null, expected);
      if (match != null) {
        expect(match.pattern, pattern);
        expect(match.alternativeIndex, 0);
        expect(match.text, input);
        expect(match.captures, row['captures'] ?? <String>[]);
        expect(match.named, row['named'] ?? <String, String>{});
      }
    });

    for (final restored in [false, true]) {
      test('${row['id']} ${restored ? 'spec_json' : 'native'} parser', () {
        final spec = _spec(pattern, restored: restored);
        final before = jsonDecode(jsonEncode(spec.toJson()));
        final element = spec.findRule('Done')!.body.single;
        expect((element.kind as RegexBodyElementKind).pattern, pattern);
        expect(element.source, '/$pattern/');
        final result = LinkedSpecRuntimeEngine(compileSpec(spec)).parse(input);
        expect(result.value, expected ? 'hit' : null);
        expect(result.matched, expected);
        expect(result.cursorCodeUnit, expected ? input.length : 0);
        expect(
          spec.toJson(),
          before,
          reason: 'compilation retains source data',
        );
      });
    }
  }

  for (final row in _rows('invalid')) {
    test('${row['id']} keeps the host regex diagnostic boundary', () {
      final expected = _formatError(() => RegExp(row['source'] as String));
      final actual = _formatError(
        () => RuntimeRegexAlternation.compile([row['pattern'] as String]),
      );
      expect(actual.source, expected.source);
      expect(actual.message, expected.message);
      expect(actual.offset, expected.offset);
    });
  }

  test('literal match retains authored tie order and scalar offsets', () {
    final alternation = RuntimeRegexAlternation.compile([r'\{,2}', r'[{,2}]+']);
    final match = alternation.seekMatch('🙂{,2}', 0)!;
    expect(match.alternativeIndex, 0);
    expect(match.pattern, r'\{,2}');
    expect(match.text, '{,2}');
    expect(match.codeUnitStart, 2);
    expect(match.charStart, 1);
  });

  test('explicit regex options and captures survive normalization', () {
    const pattern = r'^([A-Z]{,2})(.)$';
    final alternation = RuntimeRegexAlternation.compile(
      [pattern],
      caseSensitive: false,
      multiLine: true,
      unicode: true,
      dotAll: true,
    );
    final alternative = alternation.alternatives.single;
    expect(alternative.pattern, pattern);
    expect(alternative.regex.pattern, r'^([A-Z]{0,2})(.)$');
    expect(alternative.regex.isCaseSensitive, isFalse);
    expect(alternative.regex.isMultiLine, isTrue);
    expect(alternative.regex.isUnicode, isTrue);
    expect(alternative.regex.isDotAll, isTrue);
    expect(alternation.consumeMatch('aa\n', 0)!.captures, ['aa', '\n']);
  });

  test('inline flags retain literal braces and capture numbering', () {
    const pattern = r'(?im)^(\{,2})$';
    final alternation = RuntimeRegexAlternation.compile([pattern]);
    final alternative = alternation.alternatives.single;
    expect(alternative.pattern, pattern);
    expect(alternative.regex.pattern, r'^(\{,2})$');
    expect(alternative.regex.isCaseSensitive, isFalse);
    expect(alternative.regex.isMultiLine, isTrue);
    expect(alternation.consumeMatch('{,2}', 0)!.captures, ['{,2}']);
  });

  test('existing scoped-flag lifting policy remains unchanged', () {
    final alternation = RuntimeRegexAlternation.compile([r'(?s:a{,2}.)']);
    expect(alternation.alternatives.single.regex.pattern, r'(?:a{0,2}.)');
    expect(alternation.alternatives.single.regex.isDotAll, isTrue);
    expect(alternation.consumeMatch('a\n', 0)!.text, 'a\n');
  });
}
