import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

Map<String, RuntimeParseResult> _results(
  String expression,
  Map<String, Object?> carrier,
) {
  final source = '${carrier['prefix']}$expression${carrier['suffix']}';
  final spec = parseSpec(source);
  final restored = SpecFile.fromJson(
    jsonDecode(jsonEncode(spec.toJson())) as Map<String, Object?>,
  );
  return {
    for (final (name, candidate) in [('native', spec), ('spec_json', restored)])
      name: LinkedSpecRuntimeEngine(
        compileSpec(candidate),
      ).parse(carrier['input'] as String),
  };
}

void _accepted(
  RuntimeParseResult result,
  Map<String, Object?> carrier,
  String route,
) {
  expect(result.matched, carrier['matched'], reason: route);
  expect(result.cursorCodeUnit, carrier['cursor'], reason: route);
}

void _scalar(Object? value, Map<String, Object?> expected, String route) {
  final matcher = switch (expected['kind']) {
    'integer' => isA<int>(),
    'number' => isA<double>(),
    'string' => isA<String>(),
    'null' => isNull,
    _ => throw StateError('unknown authored numeric kind ${expected['kind']}'),
  };
  expect(value, matcher, reason: route);
  expect(value, expected['value'], reason: route);
  expect(
    value is num && value == 0 && value.isNegative,
    expected['negative_zero'] ?? false,
    reason: '$route negative zero',
  );
}

void _numbers(
  String expression,
  List<num> expected,
  Map<String, Object?> carrier,
) {
  for (final row in _results(expression, carrier).entries) {
    _accepted(row.value, carrier, row.key);
    expect(row.value.value, isA<List<Object?>>(), reason: row.key);
    final values = row.value.value as List<Object?>;
    expect(values, hasLength(expected.length), reason: row.key);
    for (var index = 0; index < expected.length; index++) {
      _scalar(values[index], {
        'kind': expected[index] is int ? 'integer' : 'number',
        'value': expected[index],
      }, '${row.key}/$index');
    }
  }
}

void main() {
  final fixture =
      jsonDecode(
            File(
              'test/fixtures/finite_numeric_boundary_contract.json',
            ).readAsStringSync(),
          )
          as Map<String, Object?>;
  final cases = (fixture['cases'] as List<Object?>)
      .cast<Map<String, Object?>>();
  final carrier = fixture['carrier'] as Map<String, Object?>;

  test(
    'retains the frozen numeric population and qualified reference rows',
    () {
      expect(fixture['schema'], 'authored-dart-finite-numeric-contract-v1');
      expect(cases, hasLength(61));
      expect(cases.map((entry) => entry['id']).toSet(), hasLength(61));
      expect(
        cases.where((entry) => entry['origin'] == 'original11'),
        hasLength(11),
      );
      expect(
        cases
            .where((entry) => entry['origin'] == 'qualified_reference')
            .map((entry) => entry['id']),
        ['mixed_upper_equality_reference', 'mixed_upper_less_reference'],
      );
      expect(carrier, {
        'prefix': 'Top::\n -> Done { return(',
        'suffix': ') }\n\nDone:\n /x/\n',
        'input': 'x',
        'matched': true,
        'cursor': 1,
      });
    },
  );

  for (final entry in cases) {
    test('finite numeric ${entry['id']}', () {
      for (final row in _results(
        entry['expression'] as String,
        carrier,
      ).entries) {
        _accepted(row.value, carrier, row.key);
        _scalar(
          row.value.value,
          entry['expected'] as Map<String, Object?>,
          row.key,
        );
      }
    });
  }

  test('retains integer intermediates division and rounding identities', () {
    final factors = List.filled(20, '9223372036854775807').join(',');
    _numbers(
      '''[num_add(9223372036854775807,1,-1),
num_mul($factors,0),
num_div(9223372036854775807,1),num_div(9223372036854775807,-1),
num_div(-9223372036854775808,1),num_div(-9223372036854775808,-1),
num_floor(9223372036854775807),num_ceil(9223372036854775807),
num_round(9223372036854775807),num_mod(100000000000000000000,7),
num_sum([9223372036854775807,1,-1])]''',
      [
        9223372036854775807,
        0,
        9223372036854775807,
        -9223372036854775807,
        -9223372036854775808,
        9223372036854775808.0,
        9223372036854775807,
        9223372036854775807,
        9223372036854775807,
        2,
        9223372036854775807,
      ],
      carrier,
    );
  });

  test('finite equal extreme means and medians retain their input value', () {
    final huge = '1${List.filled(308, '0').join()}';
    _numbers(
      '[num_avg([$huge,$huge]),num_median([$huge,$huge]),'
      'num_avg([$huge,-$huge,0.5]),num_avg([$huge,$huge,0.5])]',
      [1e308, 1e308, 0.16666666666666666, 6.666666666666666e307],
      carrier,
    );
  });
}
