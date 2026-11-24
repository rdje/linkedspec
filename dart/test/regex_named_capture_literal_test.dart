import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

final _fixture = _loadFixture();

Map<String, Object?> _loadFixture() {
  final source = File(
    '../tests/fixtures/dart_named_capture_literal_cases.json',
  );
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
  for (final row in _rows('cases')) {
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

  test('literal class match retains authored tie order and scalar offsets', () {
    const pattern = r'[(?P<word>)]';
    final alternation = RuntimeRegexAlternation.compile([pattern, 'P']);
    final match = alternation.seekMatch('🙂P', 0)!;
    expect(match.alternativeIndex, 0);
    expect(match.pattern, pattern);
    expect(match.text, 'P');
    expect(match.captures, isEmpty);
    expect(match.named, isEmpty);
    expect(match.codeUnitStart, 2);
    expect(match.charStart, 1);
  });

  test('explicit regex options and named captures survive normalization', () {
    const pattern = r'^(?P<word>[A-Z]+)(.)$';
    final alternation = RuntimeRegexAlternation.compile(
      [pattern],
      caseSensitive: false,
      multiLine: true,
      unicode: true,
      dotAll: true,
    );
    final alternative = alternation.alternatives.single;
    expect(alternative.pattern, pattern);
    expect(alternative.regex.pattern, r'^(?<word>[A-Z]+)(.)$');
    expect(alternative.regex.isCaseSensitive, isFalse);
    expect(alternative.regex.isMultiLine, isTrue);
    expect(alternative.regex.isUnicode, isTrue);
    expect(alternative.regex.isDotAll, isTrue);
    final match = alternation.consumeMatch('aa\n', 0)!;
    expect(match.captures, ['aa', '\n']);
    expect(match.named, {'word': 'aa'});
  });

  test('inline flags retain class literals and capture numbering', () {
    const pattern = r'(?im)^(?P<word>[A-Z]+)[(?P<literal>)]$';
    final alternation = RuntimeRegexAlternation.compile([pattern]);
    final alternative = alternation.alternatives.single;
    expect(alternative.pattern, pattern);
    expect(alternative.regex.pattern, r'^(?<word>[A-Z]+)[(?P<literal>)]$');
    expect(alternative.regex.isCaseSensitive, isFalse);
    expect(alternative.regex.isMultiLine, isTrue);
    final match = alternation.consumeMatch('aaP', 0)!;
    expect(match.captures, ['aa']);
    expect(match.named, {'word': 'aa'});
  });

  test('existing scoped-flag lifting policy remains unchanged', () {
    final alternation = RuntimeRegexAlternation.compile([r'(?s:(?P<word>a.))']);
    expect(alternation.alternatives.single.regex.pattern, r'(?:(?<word>a.))');
    expect(alternation.alternatives.single.regex.isDotAll, isTrue);
    expect(alternation.consumeMatch('a\n', 0)!.named, {'word': 'a\n'});
  });
}
