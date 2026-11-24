import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

final _cases = _loadCases();

Map<String, Object?> _loadCases() {
  final fixture = File('../tests/fixtures/input_slice_arity_cases.json');
  final decoded = jsonDecode(fixture.readAsStringSync()) as Map;
  return decoded.cast<String, Object?>();
}

Iterable<Map<String, Object?>> _rows(String kind) =>
    (_cases[kind] as List).map((row) => (row as Map).cast<String, Object?>());

Iterable<SpecFile> _specs(String expression) sync* {
  final parsed = parseSpec(
    'Top::\n -> Done { return($expression) }\n\nDone:\n /x/\n${_cases['rules']}',
  );
  yield parsed;
  yield SpecFile.fromJson(
    (jsonDecode(jsonEncode(parsed.toJson())) as Map).cast<String, Object?>(),
  );
}

void main() {
  for (final row in _rows('valid')) {
    test('valid ${row['id']} preserves values and once-only effects', () {
      for (final spec in _specs(row['expression'] as String)) {
        final events = <String>[];
        final result = LinkedSpecRuntimeEngine(compileSpec(spec)).parse(
          row['input'] as String? ?? 'xabc',
          diagnosticOutputSink: (event) => events.add(event.message),
        );
        expect(result.value, row['expected']);
        expect(result.matched, isTrue);
        expect(result.cursorCodeUnit, 1);
        expect(events.join(), row['output'] ?? '');
      }
    });
  }
  for (final row in _rows('invalid')) {
    test('invalid ${row['id']} rejects before operand effects', () {
      for (final spec in _specs(row['expression'] as String)) {
        final events = <String>[];
        try {
          LinkedSpecRuntimeEngine(compileSpec(spec)).parse(
            'xabc',
            diagnosticOutputSink: (event) => events.add(event.message),
          );
          fail('accepted unsupported input_slice call: ${row['expression']}');
        } on RuntimeInterpreterException catch (error) {
          final diagnostic = error.diagnostic?.toJson();
          expect(diagnostic, isNotNull);
          expect(diagnostic!['stage'], 'helper_arity_mismatch');
          expect(diagnostic['code'], 'helper_arity_mismatch');
          expect(diagnostic['helper_name'], 'input_slice');
          expect(diagnostic['actual_arity'], row['actual_arity']);
          expect(
            diagnostic['expected_arity'],
            'exactly 2 positional arguments',
          );
          expect(diagnostic['rule_label'], 'Top');
          expect(
            diagnostic['handler_source_label'],
            'dart_runtime:helper:input_slice',
          );
        }
        expect(events, isEmpty);
      }
    });
  }
  test('input_slice does not acquire a receiver overload', () {
    for (final spec in _specs('"x".input_slice(1, 2)')) {
      expect(
        () => LinkedSpecRuntimeEngine(compileSpec(spec)).parse('xabc'),
        throwsA(
          isA<RuntimeInterpreterException>().having(
            (error) => error.message,
            'message',
            contains("unsupported runtime fluent method '.input_slice'"),
          ),
        ),
      );
    }
  });
}
