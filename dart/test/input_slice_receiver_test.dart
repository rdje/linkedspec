import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

final _cases =
    (jsonDecode(
              File(
                '../tests/fixtures/input_slice_receiver_cases.json',
              ).readAsStringSync(),
            )
            as Map)
        .cast<String, Object?>();

Iterable<Map<String, Object?>> _rows(String kind) =>
    (_cases[kind] as List).map((row) => (row as Map).cast<String, Object?>());

Iterable<SpecFile> _specs(String expression, {bool isAction = false}) sync* {
  final action = isAction ? expression : 'return($expression)';
  final spec = parseSpec(
    'Top::\n -> Done { $action }\n\nDone:\n /x/\n${_cases['rules']}',
  );
  yield spec;
  yield SpecFile.fromJson(
    (jsonDecode(jsonEncode(spec.toJson())) as Map).cast<String, Object?>(),
  );
}

void main() {
  for (final row in _rows('valid')) {
    test('valid ${row['id']} preserves value, cursor and effects', () {
      for (final spec in _specs(row['expression'] as String)) {
        final events = <String>[];
        final result = LinkedSpecRuntimeEngine(compileSpec(spec)).parse(
          'xabc',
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
    test('unsupported receiver ${row['id']} rejects before chain effects', () {
      for (final spec in _specs(row['expression'] as String)) {
        final events = <String>[];
        try {
          LinkedSpecRuntimeEngine(compileSpec(spec)).parse(
            'xabc',
            diagnosticOutputSink: (event) => events.add(event.message),
          );
          fail('accepted unsupported receiver: ${row['expression']}');
        } on RuntimeInterpreterException catch (error) {
          expect(
            error.message,
            "unsupported runtime fluent method '.input_slice' in rule Top",
          );
          final diagnostic = error.diagnostic?.toJson();
          expect(diagnostic, isNotNull);
          expect(diagnostic!['stage'], 'runtime_execution');
          expect(diagnostic['type'], 'runtime_parser');
          expect(diagnostic['rule_label'], 'Top');
          expect(diagnostic['handler_source_label'], 'dart_runtime:rule:Top');
        }
        expect(events, isEmpty);
      }
    });
  }
  test('unreached receiver preserves lazy control evaluation', () {
    final row = (_cases['unreached'] as Map).cast<String, Object?>();
    for (final spec in _specs(row['action'] as String, isAction: true)) {
      final events = <String>[];
      final result = LinkedSpecRuntimeEngine(compileSpec(spec)).parse(
        'xabc',
        diagnosticOutputSink: (event) => events.add(event.message),
      );
      expect(result.value, row['expected']);
      expect(result.matched, isTrue);
      expect(events, isEmpty);
    }
  });
}
