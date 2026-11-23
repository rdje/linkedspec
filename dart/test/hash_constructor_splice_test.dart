import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

const _caseIds = [
  'plain_pairs',
  'trailing_map',
  'leading_map',
  'middle_map',
  'leading_duplicate',
  'trailing_duplicate',
  'sole_map',
  'leading_flat_array',
  'nested_map_value',
  'flat_hash_leading',
  'flat_hash_receiver',
  'flat_receiver_map',
  'flat_array_receiver',
  'flat_generic_array',
  'flat_receiver_array',
  'multiple_map_splices',
  'multiple_token_splices',
  'empty_map_leading',
  'empty_map_only',
  'empty_array_leading',
  'empty_array_only',
  'ordinary_nested_array',
  'ordered_evaluation',
  'copy_isolation',
  'earlier_source_snapshot',
  'zero_arguments',
  'primitive_tokens',
  'token_key_boundary',
  'token_value_boundary',
];
const _boundaryIds = [
  'removed_selector',
  'direct_odd',
  'expanded_odd',
  'harray_name',
];
const _fixturePath = 'test/fixtures/hash_constructor_splice_contract.json';

Map<String, dynamic> _fixture() =>
    jsonDecode(File(_fixturePath).readAsStringSync()) as Map<String, dynamic>;

List<Map<String, dynamic>> _cases(Map<String, dynamic> fixture) =>
    (fixture['cases'] as List).cast<Map<String, dynamic>>();

String _source(Map<String, dynamic> fixture, String body) {
  final carrier = fixture['carrier'] as Map;
  return '${carrier['prefix']}$body${carrier['suffix']}';
}

List<Map<String, dynamic>> _decodeRows(String source) =>
    (jsonDecode(source) as List).cast<Map<String, dynamic>>();

void _checkProbeRows(
  Map<String, dynamic> fixture,
  List<Map<String, dynamic>> rows,
) {
  expect(rows.map((row) => row['id']), [..._caseIds, ..._boundaryIds]);
  for (final (index, entry) in _cases(fixture).indexed) {
    final row = rows[index];
    expect(row['diagnostics'], isEmpty, reason: entry['id'] as String);
    expect(row.containsKey('error'), isFalse);
    expect(row['matches_contract'], isTrue);
    for (final route in ['native', 'spec_json']) {
      expect(row[route], {
        'value': entry['value'],
        'matched': true,
        'cursor': 1,
      }, reason: '${entry['id']}/$route');
    }
  }
  final removed = rows.singleWhere((row) => row['id'] == 'removed_selector');
  expect(removed['error_phase'], 'compile_native');
  expect(removed['error'], contains('aggregate_selector_removed'));
  final name = rows.singleWhere((row) => row['id'] == 'harray_name');
  expect(name['error_phase'], 'execute_native');
  expect(name['error'], contains('unknown_helper'));
  // The two odd-token rows are observations, not a portable value contract.
}

Directory _scratch() {
  final parent = Directory('../.linkedspec-data/dart-hash-splice-admission')
    ..createSync(recursive: true);
  return parent.createTempSync('run-');
}

Future<ProcessResult> _dart(Directory cwd, List<String> arguments) {
  final wrapper = Directory.current.parent.uri
      .resolve('tools/run_dart_project_data.sh')
      .toFilePath();
  return Process.run('bash', [
    wrapper,
    ...arguments,
  ], workingDirectory: cwd.path);
}

Future<ProcessResult> _probe(String path) => _dart(Directory.current, [
  'run',
  '../tools/probe_dart_hash_splice.dart',
  '--check',
  path,
]);

void _success(ProcessResult result, String operation) {
  expect(
    result.exitCode,
    0,
    reason: '$operation\n${result.stdout}\n${result.stderr}',
  );
}

void _checkFreshRows(
  Map<String, dynamic> fixture,
  List<Map<String, dynamic>> rows,
) {
  expect(rows.map((row) => row['id']), _caseIds);
  for (final (index, entry) in _cases(fixture).indexed) {
    final row = rows[index];
    final metadata = row['metadata'] as Map;
    expect(metadata['contract_id'], 'linkedspec-generated-source-v2');
    expect(metadata['format_version'], 2);
    expect(metadata['source_identity'], 'hash-splice/${entry['id']}.spec');
    expect(row['values'], [entry['value'], entry['value']]);
  }
}

void main() {
  final fixture = _fixture();
  test('hash splice fixture retains its authored population and carrier', () {
    expect(fixture['schema'], 'authored-dart-hash-splice-contract-v1');
    expect(fixture['carrier'], {
      'prefix': 'Top::\n -> Done { ',
      'suffix': ' }\n\nDone:\n /x/\n',
      'input': 'x',
    });
    expect(_cases(fixture).map((entry) => entry['id']), _caseIds);
    expect(
      _cases(fixture)
          .where((entry) => entry['origin'] == 'original9')
          .map((entry) => entry['id']),
      _caseIds.take(9),
    );
    final boundaries = (fixture['boundary_probes'] as List)
        .cast<Map<String, dynamic>>();
    expect(boundaries.map((entry) => entry['id']), _boundaryIds);
    expect(boundaries.every((entry) => !entry.containsKey('value')), isTrue);
  });

  test(
    'real probe checks exact values and rejects corrupt result rows',
    () async {
      final result = await _probe(_fixturePath);
      _success(result, 'authored --check probe');
      expect(result.stderr, isEmpty);
      final rows = _decodeRows(result.stdout as String);
      _checkProbeRows(fixture, rows);
      final mutations = <void Function(List<Map<String, dynamic>>)>[
        (copy) => copy.removeLast(),
        (copy) => copy[1]['id'] = copy[0]['id'],
        (copy) => (copy[0]['native'] as Map)['value'] = {'wrong': 901},
        (copy) => (copy[0]['spec_json'] as Map)['matched'] = false,
        (copy) => (copy[0]['native'] as Map)['cursor'] = 0,
        (copy) => copy[29]['error_phase'] = 'parse_action',
        (copy) => copy[29]['error'] = 'different failure',
        (copy) => ((copy[26]['native'] as Map)['value'] as Map)['false'] = 0,
      ];
      for (final mutate in mutations) {
        final copy = _decodeRows(jsonEncode(rows));
        mutate(copy);
        expect(
          () => _checkProbeRows(fixture, copy),
          throwsA(isA<TestFailure>()),
        );
      }
    },
  );

  test(
    'probe executes changed source and compares independent values',
    () async {
      final scratch = _scratch();
      try {
        for (final kind in ['source', 'expectation']) {
          final changed = _fixture();
          final first = _cases(changed).first;
          if (kind == 'source') {
            first['body'] = 'return(hash("WRONG_SOURCE",9001))';
          } else {
            first['value'] = {'WRONG_EXPECTATION': 9002};
          }
          final file = File('${scratch.path}/$kind.json')
            ..writeAsStringSync(jsonEncode(changed));
          final result = await _probe(file.absolute.path);
          expect(result.exitCode, 1);
          expect(result.stderr, isEmpty);
          final rows = _decodeRows(result.stdout as String);
          expect(rows.map((row) => row['id']), [..._caseIds, ..._boundaryIds]);
          expect(rows.first['matches_contract'], isFalse);
          final actual = kind == 'source'
              ? {'WRONG_SOURCE': 9001}
              : {'a': 1, 'b': 2};
          expect((rows.first['native'] as Map)['value'], actual);
          expect((rows.first['spec_json'] as Map)['value'], actual);
        }
      } finally {
        scratch.deleteSync(recursive: true);
      }
    },
  );

  test('all hash splice cases execute validated native and restored plans', () {
    for (final entry in _cases(fixture)) {
      final source = _source(fixture, entry['body'] as String);
      final parsed = parseSpec(source);
      final restored = SpecFile.fromJson(
        (jsonDecode(jsonEncode(parsed.toJson())) as Map)
            .cast<String, Object?>(),
      );
      for (final spec in [parsed, restored]) {
        final compiled = compileSpec(spec);
        final identity = 'hash-splice/${entry['id']}.spec';
        final rows = buildGeneratedRulePlan(compiled);
        validateGeneratedRulePlanV2(compiled, rows, identity);
        final plan = {
          for (final row in rows)
            row.label: GeneratedRuleFamily.values.singleWhere(
              (family) => family.wireName == row.family,
            ),
        };
        final engine = LinkedSpecRuntimeEngine(compiled);
        for (var invocation = 0; invocation < 2; invocation++) {
          final result = engine.executeGeneratedWithPlan('x', plan, identity);
          expect(result.matched, isTrue);
          expect(result.cursorCodeUnit, 1);
          expect(result.value, entry['value'], reason: entry['id'] as String);
        }
      }
    }
  });

  test(
    'fresh emitted modules retain values and actual source authority',
    () async {
      final scratch = _scratch();
      try {
        Directory('${scratch.path}/lib').createSync();
        Directory('${scratch.path}/bin').createSync();
        File('${scratch.path}/pubspec.yaml').writeAsStringSync('''
name: linkedspec_hash_splice_probe
publish_to: none
environment:
  sdk: ">=3.9.0 <4.0.0"
dependencies:
  linkedspec_dart:
    path: "../../../dart"
''');
        final runner = StringBuffer("import 'dart:convert';\n");
        for (final (index, entry) in _cases(fixture).indexed) {
          final id = entry['id'] as String;
          final compiled = compileSpec(
            parseSpec(_source(fixture, entry['body'] as String)),
          );
          File('${scratch.path}/lib/$id.dart').writeAsStringSync(
            emitDartSourceV2(compiled, 'hash-splice/$id.spec'),
          );
          runner.writeln(
            "import 'package:linkedspec_hash_splice_probe/$id.dart' as c$index;",
          );
        }
        runner.writeln('void main() { final rows = <Object?>[');
        for (final (index, entry) in _cases(fixture).indexed) {
          runner.writeln(
            "{'id': ${jsonEncode(entry['id'])}, "
            "'metadata': c$index.metadata().toJson(), "
            "'values': [c$index.execute('x'), c$index.execute('x')]},",
          );
        }
        runner.writeln(']; print(jsonEncode(rows)); }');
        File(
          '${scratch.path}/bin/main.dart',
        ).writeAsStringSync(runner.toString());
        _success(
          await _dart(scratch, ['pub', 'get', '--offline']),
          'offline caller',
        );
        _success(
          await _dart(scratch, [
            'analyze',
            '--fatal-infos',
            '--fatal-warnings',
          ]),
          'fresh module analysis',
        );
        final baseline = await _dart(scratch, ['run', 'bin/main.dart']);
        _success(baseline, 'fresh module execution');
        _checkFreshRows(fixture, _decodeRows(baseline.stdout as String));

        final firstModule = File('${scratch.path}/lib/plain_pairs.dart');
        final original = firstModule.readAsStringSync();
        firstModule.writeAsStringSync(
          emitDartSourceV2(
            compileSpec(
              parseSpec(
                _source(fixture, 'return(hash("WRONG_EMITTED_SOURCE",9003))'),
              ),
            ),
            'hash-splice/plain_pairs.spec',
          ),
        );
        final changed = await _dart(scratch, ['run', 'bin/main.dart']);
        _success(changed, 'changed emitted source execution');
        final changedRows = _decodeRows(changed.stdout as String);
        expect(changedRows.first['values'], [
          {'WRONG_EMITTED_SOURCE': 9003},
          {'WRONG_EMITTED_SOURCE': 9003},
        ]);
        expect(
          () => _checkFreshRows(fixture, changedRows),
          throwsA(isA<TestFailure>()),
        );
        firstModule.writeAsStringSync(original);
        final restored = await _dart(scratch, ['run', 'bin/main.dart']);
        _success(restored, 'restored fresh source execution');
        _checkFreshRows(fixture, _decodeRows(restored.stdout as String));
      } finally {
        scratch.deleteSync(recursive: true);
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
