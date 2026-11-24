import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:linkedspec_dart/src/runtime/staged_ast_enrichment.dart';
import 'package:test/test.dart';

typedef JsonObject = Map<String, Object?>;
typedef Callback =
    StagedChildExecution Function(JsonObject, StagedRuntimeContext);

enum _Api { currentDepth, recursive }

JsonObject _object(Object? value) => (value! as Map).cast<String, Object?>();
JsonObject _copy(Object? value) => _object(jsonDecode(jsonEncode(value)));
int _bytes(Object? value) => utf8.encode(jsonEncode(value)).length;
final _fixture = _object(
  jsonDecode(
    File(
      '../tests/fixtures/staged_diagnostic_byte_cases.json',
    ).readAsStringSync(),
  ),
);
final _contract = _object(
  jsonDecode(
    File(
      '../capability_conformance/staged_ast_enrichment_contract.json',
    ).readAsStringSync(),
  ),
);
const _terminal = {
  'code': 'staged_diagnostic_limit_exceeded',
  'phase': 'execute',
};

JsonObject _row(int maximum, {int markers = 1, int? entryMaximum}) => {
  'caller_bytes': maximum,
  'markers': markers,
  'failure_policy': 'keep_text',
  'mode': 'flat',
  if (entryMaximum != null) 'entry_bytes': entryMaximum,
};

final class _Harness {
  _Harness(this.api, this.row, {Callback? callback}) {
    final snapshot = _copy(_contract['resolution_snapshot']);
    for (final value in snapshot['entries']! as List) {
      final entry = _object(value);
      if (entry['resolved_spec_id'] == 'registry:expr-v2') {
        if (row.containsKey('entry_bytes')) {
          _object(entry['ceilings'])['max_diagnostic_bytes'] =
              row['entry_bytes'];
        }
        entryMaximum =
            _object(entry['ceilings'])['max_diagnostic_bytes']! as int;
      }
    }
    registry = FrozenStagedRegistry.fromSnapshot(
      snapshot: snapshot,
      compiledAuthorities: {
        for (final value in snapshot['entries']! as List)
          _object(value)['compiled_authority']! as String: (request, context) {
            calls += 1;
            if (callback != null) return callback(request, context);
            if (row['mode'] == 'lineage' && request['stage_depth'] == 1) {
              return StagedChildExecution.success(marker('x', 1));
            }
            return failure();
          },
      },
    );
  }
  final _Api api;
  final JsonObject row;
  late final FrozenStagedRegistry registry;
  late final int entryMaximum;
  int calls = 0;

  StagedChildExecution failure() {
    final data = _object(_fixture['failure']);
    return StagedChildExecution.failure({
      'code': data['code'],
      'detail':
          (data['detail_character']! as String) *
          (data['detail_length']! as int),
    });
  }

  JsonObject marker(
    String text,
    int start, {
    String? policy,
    String? resultPolicy,
    String? into,
  }) {
    final result = _copy(_fixture['marker']);
    final sidecar = _object(result['staged_parse_job_v2']);
    sidecar['text'] = text;
    sidecar['failure_policy'] = policy ?? row['failure_policy'];
    if (resultPolicy != null) sidecar['result_policy'] = resultPolicy;
    if (into != null) sidecar['into'] = into;
    final provenance = _object(sidecar['provenance']);
    provenance['start'] = start;
    provenance['end'] = start + text.runes.length;
    return result;
  }

  JsonObject input() => {
    'nodes': [
      for (var i = 0; i < (row['markers']! as int); i++)
        marker(row['mode'] == 'lineage' ? 'xxx' : 'x', i),
    ],
  };

  JsonObject run(Object? ast) {
    final options = _copy(_fixture['options']);
    _object(options['caller_ceilings'])['max_diagnostic_bytes'] =
        row['caller_bytes'];
    if (api == _Api.currentDepth) {
      return enrichStagedCurrentDepth(
        registry: registry,
        ast: ast,
        options: options,
      ).toJson();
    }
    final recursive = _object(_fixture['recursive']);
    return enrichStagedRecursively(
      registry: registry,
      ast: ast,
      options: options,
      authority: StagedRecursiveAuthority(
        cancellationToken: recursive['cancellation_token']!,
        cancelled: (_) => false,
        clock: () => 0,
        deadline: recursive['deadline']! as int,
        remainingSteps: recursive['remaining_steps']! as int,
        requiredSteps: recursive['required_steps']! as int,
        maxDepth: recursive['max_depth']! as int,
        maxCalls: recursive['max_calls']! as int,
      ),
    ).toJson();
  }
}

void _expectTerminal(_Harness h, {Object? ast, int calls = 1}) {
  final input = ast ?? h.input();
  final before = jsonEncode(input);
  expect(
    () => h.run(input),
    throwsA(
      isA<StagedAstEnrichmentException>().having(
        (error) => error.toJson(),
        'exact terminal record',
        _terminal,
      ),
    ),
  );
  expect(h.calls, calls);
  expect(
    jsonEncode(input),
    before,
    reason: 'abort must not publish changes to caller AST',
  );
  expect(_bytes(_terminal), lessThanOrEqualTo(128));
}

void _expectBudget(
  _Harness h,
  JsonObject result, {
  required int count,
  required String code,
}) {
  final diagnostics = (result['diagnostics']! as List).map(_object).toList();
  expect(diagnostics, hasLength(count));
  var remaining = h.row['caller_bytes']! as int;
  for (final diagnostic in diagnostics) {
    expect(diagnostic['code'], code);
    final size = _bytes(diagnostic);
    expect(size, lessThanOrEqualTo(math.min(h.entryMaximum, remaining)));
    remaining -= size;
    if (code == 'staged_diagnostic_truncated') {
      expect(diagnostic.keys.toSet(), {
        'code',
        'phase',
        'stage_chain',
        'job_id',
        'maximum_bytes',
      });
    }
  }
  if (h.api == _Api.recursive) {
    expect(
      _object(result['resources'])['remaining_diagnostic_bytes'],
      remaining,
    );
  }
}

void main() {
  for (final api in _Api.values) {
    for (final value in _fixture['cases']! as List) {
      final row = _copy(value);
      test('${api.name} original ${row['id']}', () {
        final h = _Harness(api, row);
        final maximum = row['caller_bytes']! as int;
        if (maximum == 0) {
          expect(
            () => h.run(h.input()),
            throwsA(
              isA<StagedAstEnrichmentException>().having(
                (e) => e.code,
                'validation code',
                'staged_registry_snapshot_invalid',
              ),
            ),
          );
          expect(h.calls, 0);
        } else if (api == _Api.currentDepth && row['mode'] == 'lineage') {
          final result = h.run(h.input());
          expect(result['diagnostics'], isEmpty);
          expect(
            _object((_object(result['ast'])['nodes']! as List).single)['kind'],
            'STAGED_PARSE_JOB_MARKER',
          );
          expect(h.calls, 1);
        } else if (maximum >= 256 && !row.containsKey('entry_bytes')) {
          final result = h.run(h.input());
          _expectBudget(
            h,
            result,
            count: row['markers']! as int,
            code: maximum == 256
                ? 'staged_diagnostic_truncated'
                : 'staged_child_failed',
          );
          expect(h.calls, row['markers']);
        } else {
          _expectTerminal(h, calls: row['mode'] == 'lineage' ? 2 : 1);
        }
      });
    }

    test('${api.name} exact fallback fits189', () {
      final h = _Harness(api, _row(189));
      final result = h.run(h.input());
      _expectBudget(h, result, count: 1, code: 'staged_diagnostic_truncated');
      expect(_bytes((result['diagnostics']! as List).single), 189);
    });
    test('${api.name} fallback one byte short terminates188', () {
      _expectTerminal(_Harness(api, _row(188)));
    });
    test('${api.name} success may follow exhausted diagnostic allowance', () {
      late final _Harness h;
      h = _Harness(
        api,
        _row(189, markers: 2),
        callback: (_, _) =>
            h.calls == 1 ? h.failure() : StagedChildExecution.success('ok'),
      );
      final result = h.run(h.input());
      _expectBudget(h, result, count: 1, code: 'staged_diagnostic_truncated');
      expect(_object(result['ast'])['nodes'], ['x', 'ok']);
      expect(h.calls, 2);
    });
    test(
      '${api.name} another failure at zero aborts after second callback',
      () {
        _expectTerminal(_Harness(api, _row(189, markers: 2)), calls: 2);
      },
    );
    test(
      '${api.name} entry narrowing debits caller remainder rather than local cap',
      () {
        final h = _Harness(api, _row(4096, markers: 2, entryMaximum: 256));
        final result = h.run(h.input());
        _expectBudget(h, result, count: 2, code: 'staged_diagnostic_truncated');
        expect(h.calls, 2);
        expect(
          (result['diagnostics']! as List).map(
            (d) => _object(d)['maximum_bytes'],
          ),
          [256, 256],
        );
      },
    );

    for (final maximum in [64, 4096]) {
      test('${api.name} prepared stitch collision at grant$maximum', () {
        final h = _Harness(api, _row(maximum));
        final into = 'field' * 200;
        final input = {
          'payload': h.marker(
            'x',
            0,
            resultPolicy: 'sibling_field',
            into: into,
          ),
          into: 'existing',
        };
        if (maximum == 64) {
          _expectTerminal(h, ast: input, calls: 0);
        } else {
          expect(
            () => h.run(input),
            throwsA(
              isA<StagedAstEnrichmentException>()
                  .having(
                    (e) => e.code,
                    'original collision',
                    'staged_stitch_target_collision',
                  )
                  .having(
                    (e) => _bytes(e.toJson()),
                    'fitting record',
                    lessThanOrEqualTo(maximum),
                  ),
            ),
          );
          expect(h.calls, 0);
        }
      });
    }
  }

  for (final maximum in [64, 4096]) {
    test('recursive static cycle preflight at grant$maximum', () {
      late final _Harness h;
      h = _Harness(
        _Api.recursive,
        _row(maximum),
        callback: (_, _) =>
            StagedChildExecution.success(h.marker('x', 0, policy: 'fail')),
      );
      final input = {
        'nodes': [h.marker('x', 0, policy: 'fail')],
      };
      if (maximum == 64) {
        _expectTerminal(h, ast: input);
      } else {
        expect(
          () => h.run(input),
          throwsA(
            isA<StagedAstEnrichmentException>()
                .having((e) => e.code, 'original cycle', 'staged_cycle')
                .having(
                  (e) => _bytes(e.toJson()),
                  'fitting record',
                  lessThanOrEqualTo(maximum),
                ),
          ),
        );
        expect(h.calls, 1);
      }
    });
  }
  test('recursive preflight uses allowance already spent at earlier depth', () {
    late final _Harness h;
    h = _Harness(
      _Api.recursive,
      _row(512, markers: 2),
      callback: (request, _) => request['text'] == 'a'
          ? h.failure()
          : StagedChildExecution.success(h.marker('b', 1, policy: 'fail')),
    );
    final input = {
      'nodes': [h.marker('a', 0), h.marker('b', 1, policy: 'fail')],
    };
    _expectTerminal(h, ast: input, calls: 2);
  });
}
