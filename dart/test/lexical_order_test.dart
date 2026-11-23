import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

void _expectValue(Object? actual, Object? expected, String route) {
  final kind = switch (expected) {
    null => isNull,
    bool() => isA<bool>(),
    int() => isA<int>(),
    double() => isA<double>(),
    String() => isA<String>(),
    List<Object?>() => isA<List<Object?>>(),
    Map<String, Object?>() => isA<Map<String, Object?>>(),
    _ => throw StateError('unexpected authored lexical value $expected'),
  };
  expect(actual, kind, reason: route);
  expect(actual, expected, reason: route);
  if (expected is List<Object?>) {
    final items = actual as List<Object?>;
    for (var index = 0; index < expected.length; index++) {
      _expectValue(items[index], expected[index], '$route/$index');
    }
  } else if (expected is Map<String, Object?>) {
    final fields = actual as Map<String, Object?>;
    for (final entry in expected.entries) {
      _expectValue(fields[entry.key], entry.value, '$route/${entry.key}');
    }
  }
}

void main() {
  final fixture =
      jsonDecode(
            File(
              'test/fixtures/lexical_order_contract.json',
            ).readAsStringSync(),
          )
          as Map<String, Object?>;
  final cases = (fixture['cases'] as List<Object?>)
      .cast<Map<String, Object?>>();
  final carrier = fixture['carrier'] as Map<String, Object?>;

  test('retains the frozen lexical population and source qualification', () {
    expect(fixture['schema'], 'authored-dart-lexical-order-contract-v1');
    expect(cases, hasLength(53));
    expect(cases.map((row) => row['id']).toSet(), hasLength(53));
    expect(
      cases
          .where((row) => row['origin'] == 'original8')
          .map((row) => row['id']),
      [
        'ascii_sorted',
        'bmp_sorted',
        'cross_sorted',
        'cross_sorted_keys',
        'cross_sorted_values',
        'cross_less',
        'cross_greater',
        'same_scalar_equal',
      ],
    );
    expect(cases.where((row) => row['peer'] == true), hasLength(43));
    expect(
      cases.where((row) => row['peer_warning'] == true).map((row) => row['id']),
      ['maximum_scalar_sort'],
    );
    expect(carrier, {
      'prefix': 'Top::\n -> Done { return(',
      'suffix': ') }\n\nDone:\n /x/\n',
      'input': 'x',
      'matched': true,
      'cursor': 1,
    });
  });

  for (final entry in cases) {
    test('lexical order ${entry['id']}', () {
      final expression = entry['expression'] as String;
      final contracts = resolveActionExpressionContracts(
        parseActionExpression(expression),
      );
      expect(contracts.ok, isTrue);
      expect(contracts.diagnostics, isEmpty);
      final spec = parseSpec(
        '${carrier['prefix']}$expression${carrier['suffix']}',
      );
      final restored = SpecFile.fromJson(
        jsonDecode(jsonEncode(spec.toJson())) as Map<String, Object?>,
      );
      for (final (route, candidate) in [
        ('native', spec),
        ('spec_json', restored),
      ]) {
        final result = LinkedSpecRuntimeEngine(
          compileSpec(candidate),
        ).parse(carrier['input'] as String);
        expect(result.matched, carrier['matched'], reason: route);
        expect(result.cursorCodeUnit, carrier['cursor'], reason: route);
        _expectValue(result.value, entry['expected'], route);
      }
    });
  }
}
