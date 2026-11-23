import 'dart:convert';
import 'dart:io';

import '../dart/lib/linkedspec_dart.dart';

bool _sameValue(Object? actual, Object? expected) {
  if (actual is Map && expected is Map) {
    return actual.length == expected.length &&
        expected.keys.every(
          (key) =>
              actual.containsKey(key) && _sameValue(actual[key], expected[key]),
        );
  }
  if (actual is List && expected is List) {
    return actual.length == expected.length &&
        List.generate(
          actual.length,
          (index) => _sameValue(actual[index], expected[index]),
        ).every((matches) => matches);
  }
  if (actual is num && expected is num) return actual == expected;
  return actual.runtimeType == expected.runtimeType && actual == expected;
}

void main(List<String> args) {
  final check = args.contains('--check');
  final paths = args.where((arg) => arg != '--check').toList();
  if (paths.length != 1 || paths.single.startsWith('--')) {
    stderr.writeln('usage: probe_dart_hash_splice.dart [--check] <fixture>');
    exitCode = 2;
    return;
  }
  final fixture = jsonDecode(File(paths.single).readAsStringSync()) as Map;
  final carrier = fixture['carrier'] as Map;
  final rows = <Map<String, Object?>>[];
  var failed = false;
  for (final raw in [
    ...fixture['cases'] as List,
    ...fixture['boundary_probes'] as List,
  ]) {
    final entry = raw as Map;
    final body = entry['body'] as String;
    final source = '${carrier['prefix']}$body${carrier['suffix']}';
    final row = <String, Object?>{'id': entry['id']};
    var phase = 'parse_action';
    try {
      final contracts = resolveActionBlockContracts(parseActionBlock(body));
      row['diagnostics'] = [for (final d in contracts.diagnostics) d.code];
      phase = 'parse_spec';
      final spec = parseSpec(source);
      for (final (name, candidate) in [
        ('native', spec),
        ('spec_json', SpecFile.fromJson(spec.toJson())),
      ]) {
        phase = 'compile_$name';
        final engine = LinkedSpecRuntimeEngine(compileSpec(candidate));
        phase = 'execute_$name';
        final result = engine.parse(carrier['input'] as String);
        row[name] = {
          'value': result.value,
          'matched': result.matched,
          'cursor': result.cursorCodeUnit,
        };
      }
      if (entry.containsKey('value')) {
        final expected = entry['value'];
        row['matches_contract'] =
            contracts.ok &&
            ['native', 'spec_json'].every((name) {
              final result = row[name] as Map;
              return result['matched'] == true &&
                  result['cursor'] == 1 &&
                  _sameValue(result['value'], expected);
            });
        failed |= row['matches_contract'] != true;
      }
      if (entry['scope'] == 'must_reject_before_execution') failed = true;
    } catch (error) {
      row['error'] = error.toString();
      row['error_phase'] = phase;
      if (entry['scope'] == 'must_reject_before_execution' &&
          phase.startsWith('execute_')) {
        failed = true;
      }
      if (entry.containsKey('value')) {
        row['matches_contract'] = false;
        failed = true;
      }
    }
    rows.add(row);
  }
  stdout.writeln(jsonEncode(rows));
  if (check && failed) exitCode = 1;
}
