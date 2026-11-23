import 'dart:convert';
import 'dart:io';

import '../dart/lib/linkedspec_dart.dart';

String _kind(Object? value) => switch (value) {
  null => 'null',
  bool() => 'boolean',
  int() => 'integer',
  num() when !value.isFinite => 'nonfinite',
  num() => 'number',
  String() => 'string',
  List() => 'array',
  Map() => 'harray',
  _ => value.runtimeType.toString(),
};

bool _negativeZero(Object? value) =>
    value is num && value == 0 && value.isNegative;

Map<String, Object?> _observation(RuntimeParseResult result) => {
  'value': result.value is num && !(result.value as num).isFinite
      ? {'nonfinite': result.value.toString()}
      : result.value,
  'kind': _kind(result.value),
  'negative_zero': _negativeZero(result.value),
  'matched': result.matched,
  'cursor': result.cursorCodeUnit,
};

bool _matches(Map<String, Object?> observed, Map expected, Map carrier) =>
    !observed.containsKey('error') &&
    observed['kind'] == expected['kind'] &&
    observed['value'] == expected['value'] &&
    observed['negative_zero'] == (expected['negative_zero'] ?? false) &&
    // The matched child owns acceptance even when its action returns null.
    observed['matched'] == carrier['matched'] &&
    observed['cursor'] == carrier['cursor'];

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final paths = args.where((arg) => arg != '--check').toList();
  if (paths.length != 1 || paths.single.startsWith('--')) {
    stderr.writeln(
      'usage: probe_dart_numeric_boundaries.dart [--check] <fixture|->',
    );
    exitCode = 2;
    return;
  }
  final rawFixture = paths.single == '-'
      ? await stdin.transform(utf8.decoder).join()
      : File(paths.single).readAsStringSync();
  final fixture = jsonDecode(rawFixture) as Map;
  if (fixture['schema'] != 'authored-dart-finite-numeric-contract-v1') {
    throw const FormatException('unsupported numeric fixture schema');
  }
  final carrier = fixture['carrier'] as Map;
  final rows = <Map<String, Object?>>[];
  var failed = false;
  for (final raw in fixture['cases'] as List) {
    final entry = raw as Map;
    final expression = entry['expression'] as String;
    final source = '${carrier['prefix']}$expression${carrier['suffix']}';
    final row = <String, Object?>{'id': entry['id'], 'expression': expression};
    try {
      final contracts = resolveActionExpressionContracts(
        parseActionExpression(expression),
      );
      row['diagnostics'] = [for (final d in contracts.diagnostics) d.code];
      final spec = parseSpec(source);
      for (final name in ['native', 'spec_json']) {
        try {
          final candidate = name == 'native'
              ? spec
              : SpecFile.fromJson(
                  (jsonDecode(jsonEncode(spec.toJson())) as Map)
                      .cast<String, Object?>(),
                );
          final result = LinkedSpecRuntimeEngine(compileSpec(candidate))
              .parse(carrier['input'] as String);
          row[name] = _observation(result);
        } catch (error) {
          row[name] = <String, Object?>{'error': error.toString()};
        }
      }
      row['matches_contract'] =
          contracts.ok &&
          ['native', 'spec_json'].every(
            (name) => _matches(
              row[name] as Map<String, Object?>,
              entry['expected'] as Map,
              carrier,
            ),
          );
    } catch (error) {
      row['error'] = error.toString();
      row['matches_contract'] = false;
    }
    failed |= row['matches_contract'] != true;
    rows.add(row);
  }
  stdout.writeln(jsonEncode(rows));
  if (check && failed) exitCode = 1;
}
