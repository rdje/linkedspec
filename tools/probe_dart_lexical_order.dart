import 'dart:convert';
import 'dart:io';

import '../dart/lib/linkedspec_dart.dart';

Object? _typed(Object? value) => switch (value) {
  List<Object?>() => [
    'array',
    [for (final item in value) _typed(item)],
  ],
  Map<String, Object?>() => [
    'harray',
    {for (final entry in value.entries) entry.key: _typed(entry.value)},
  ],
  null => ['null', null],
  bool() => ['boolean', value],
  int() => ['integer', value],
  num() => ['number', value],
  String() => ['string', value],
  _ => throw StateError('unexpected lexical result ${value.runtimeType}'),
};

bool _equal(Object? left, Object? right) {
  if (left is Map<String, Object?> && right is Map<String, Object?>) {
    return left.length == right.length &&
        left.keys.every(
          (key) => right.containsKey(key) && _equal(left[key], right[key]),
        );
  }
  if (left is List<Object?> && right is List<Object?>) {
    if (left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (!_equal(left[index], right[index])) return false;
    }
    return true;
  }
  return left == right;
}

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final paths = args.where((arg) => arg != '--check').toList();
  if (paths.length != 1 || paths.single.startsWith('--')) {
    stderr.writeln(
      'usage: probe_dart_lexical_order.dart [--check] <fixture|->',
    );
    exitCode = 2;
    return;
  }
  final raw = paths.single == '-'
      ? await stdin.transform(utf8.decoder).join()
      : File(paths.single).readAsStringSync();
  final fixture = jsonDecode(raw) as Map<String, Object?>;
  if (fixture['schema'] != 'authored-dart-lexical-order-contract-v1') {
    throw const FormatException('unsupported lexical fixture schema');
  }
  final carrier = fixture['carrier'] as Map<String, Object?>;
  final rows = <Map<String, Object?>>[];
  var failed = false;
  for (final entry
      in (fixture['cases'] as List<Object?>).cast<Map<String, Object?>>()) {
    final expression = entry['expression'] as String;
    final row = <String, Object?>{'id': entry['id'], 'expression': expression};
    try {
      final contracts = resolveActionExpressionContracts(
        parseActionExpression(expression),
      );
      row['diagnostics'] = [for (final d in contracts.diagnostics) d.code];
      final spec = parseSpec(
        '${carrier['prefix']}$expression${carrier['suffix']}',
      );
      final candidates = {
        'native': spec,
        'spec_json': SpecFile.fromJson(
          jsonDecode(jsonEncode(spec.toJson())) as Map<String, Object?>,
        ),
      };
      var matches = contracts.ok;
      for (final route in candidates.entries) {
        try {
          final result = LinkedSpecRuntimeEngine(compileSpec(route.value))
              .parse(carrier['input'] as String);
          row[route.key] = {
            'value': result.value,
            'typed': _typed(result.value),
            'matched': result.matched,
            'cursor': result.cursorCodeUnit,
          };
          matches &=
              result.matched == carrier['matched'] &&
              result.cursorCodeUnit == carrier['cursor'] &&
              _equal(_typed(result.value), _typed(entry['expected']));
        } catch (error) {
          row[route.key] = {'error': error.toString()};
          matches = false;
        }
      }
      row['matches_contract'] = matches;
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
