import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';

// Authored intake oracle from DART-STARTUP-READING.2.1.1, repaired by2.1.2.
// Expectations are authored independently of Dart's extracted branch list.
void main() {
  final fixture =
      jsonDecode(
            File.fromUri(
              Platform.script.resolve(
                '../test/fixtures/attached_switch_contract.json',
              ),
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  var failures = 0;
  for (final raw in fixture['cases'] as List) {
    final row = raw as Map<String, dynamic>;
    final action = row['action'] as String;
    final problems = <String>[];
    try {
      final block = parseActionBlock(action);
      if (row.containsKey('reject')) {
        problems.add('accepted malformed structure; expected ${row['reject']}');
      } else {
        final actual = resolveActionBlockContracts(block).diagnostics.map((d) {
          return {
            'code': d.code,
            'span': [d.sourceSpan.start, d.sourceSpan.end],
            'span_unit': 'utf16',
          };
        }).toList();
        if (jsonEncode(actual) != jsonEncode(row['diagnostics'])) {
          problems.add('diagnostics $actual; expected ${row['diagnostics']}');
        }
        final source =
            'Top::\n /x/ -> Top { result = 0; $action; '
            'return(result) }\n';
        final compiled = compileSpec(parseSpec(source));
        Object? value;
        Map<String, Object?>? runtimeError;
        try {
          value = LinkedSpecRuntimeEngine(compiled).execute('x').value;
        } on RuntimeInterpreterException catch (error) {
          runtimeError = {
            'code': error.diagnostic?.code,
            'name': error.diagnostic?.name,
          };
        }
        if (jsonEncode(runtimeError) != jsonEncode(row['runtime_error'])) {
          problems.add(
            'runtime error $runtimeError; expected ${row['runtime_error']}',
          );
        }
        if (row.containsKey('value') && value != row['value']) {
          problems.add('value $value; expected ${row['value']}');
        }
      }
    } on ActionParseException catch (error) {
      final expected = row['reject'];
      final actual = {
        'code': error.code,
        'span': [error.sourceSpan.start, error.sourceSpan.end],
        'span_unit': error.toJson()['source_span'] is Map
            ? (error.toJson()['source_span'] as Map)['unit']
            : null,
      };
      if (jsonEncode(actual) != jsonEncode(expected)) {
        problems.add('parse error $actual; expected $expected');
      }
    } catch (error) {
      problems.add('$error');
    }
    if (problems.isNotEmpty) failures++;
    stdout.writeln(
      '${problems.isEmpty ? 'PASS' : 'GAP'} ${row['id']} '
      '${problems.join('; ')}',
    );
  }
  stdout.writeln('$failures gaps / ${(fixture['cases'] as List).length} cases');
  exitCode = failures == 0 ? 0 : 1;
}
