import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/src/runtime/staged_ast_enrichment.dart';
import 'package:test/test.dart';

typedef JsonObject = Map<String, Object?>;
const maximum = 0x7fffffffffffffff;
JsonObject object(Object? value) => (value! as Map).cast<String, Object?>();
JsonObject copy(Object? value) => object(jsonDecode(jsonEncode(value)));

final fixture = object(
  jsonDecode(
    File(
      '../tests/fixtures/staged_diagnostic_byte_cases.json',
    ).readAsStringSync(),
  ),
);
final contract = object(
  jsonDecode(
    File(
      '../capability_conformance/staged_ast_enrichment_contract.json',
    ).readAsStringSync(),
  ),
);

JsonObject marker(String text, int start, String policy) {
  final value = copy(fixture['marker']);
  final sidecar = object(value['staged_parse_job_v2']);
  sidecar['text'] = text;
  sidecar['failure_policy'] = policy;
  object(sidecar['provenance'])
    ..['start'] = start
    ..['end'] = start + text.length;
  return value;
}

StagedRecursiveOutcome run({
  required int initial,
  required int limit,
  required List<int> observedDepths,
  int siblings = 1,
  bool lineage = false,
  String policy = 'fail',
  int remainingSteps = 100,
  int requiredSteps = 1,
  int stepCeiling = 1000,
  int safePointCost = 0,
  bool cancelled = false,
  int now = 0,
}) {
  final snapshot = copy(contract['resolution_snapshot']);
  for (final value in snapshot['entries']! as List) {
    final entry = object(value);
    object(entry['ceilings'])['max_steps'] = stepCeiling;
  }
  StagedChildExecution callback(
    JsonObject request,
    StagedRuntimeContext context,
  ) {
    final depth = request['stage_depth']! as int;
    observedDepths.add(depth);
    context.safePoint(safePointCost);
    return StagedChildExecution.success(
      lineage && depth == 1 ? marker('x', 1, policy) : 'parsed',
    );
  }

  final registry = FrozenStagedRegistry.fromSnapshot(
    snapshot: snapshot,
    compiledAuthorities: {
      for (final value in snapshot['entries']! as List)
        object(value)['compiled_authority']! as String: callback,
    },
  );
  final options = copy(fixture['options']);
  object(options['caller_ceilings'])['max_steps'] = stepCeiling;
  return enrichStagedRecursively(
    registry: registry,
    ast: {
      'nodes': [
        for (var index = 0; index < siblings; index += 1)
          marker(lineage ? 'xxx' : 'x', index, policy),
      ],
    },
    options: options,
    authority: StagedRecursiveAuthority(
      cancellationToken: Object(),
      cancelled: (_) => cancelled,
      clock: () => now,
      deadline: 100,
      remainingSteps: remainingSteps,
      requiredSteps: requiredSteps,
      maxDepth: 8,
      maxCalls: limit,
      totalCalls: initial,
    ),
  );
}

void main() {
  // Exact four original seeded-call controls, plus an already-exceeded seed
  // and an exhausted native-maximum seed under a smaller caller limit.
  for (final (name, initial, limit, admitted, errorCalls) in [
    ('ordinary available', 31, 32, true, 0),
    ('ordinary exhausted', 32, 32, false, 33),
    ('maximum minus one', maximum - 1, maximum, true, 0),
    ('maximum exhausted', maximum, maximum, false, maximum),
    ('already exceeded', 33, 32, false, 34),
    ('maximum exceeds smaller limit', maximum, 1, false, maximum),
  ]) {
    test(name, () {
      final depths = <int>[];
      StagedRecursiveOutcome? result;
      StagedAstEnrichmentException? failure;
      try {
        result = run(initial: initial, limit: limit, observedDepths: depths);
      } on StagedAstEnrichmentException catch (error) {
        failure = error;
      }
      expect(depths, admitted ? [1] : isEmpty);
      if (admitted) {
        expect(failure, isNull);
        expect(result!.ast, {
          'nodes': ['parsed'],
        });
        expect(result.resources.totalCalls, initial + 1);
        expect(result.resources.remainingSteps, 99);
        expect(result.diagnostics, isEmpty);
      } else {
        expect(result, isNull);
        expect(failure, isNotNull);
        expect(failure!.toJson(), {
          'code': 'staged_call_limit_exceeded',
          'phase': 'execute',
          'stage_chain': <Object?>[],
          'job_id': isA<String>().having(
            (value) => value.startsWith('parse_job:v2:sha256:'),
            'v2 identity',
            isTrue,
          ),
          'calls': errorCalls,
          'maximum': limit,
        });
      }
    });
  }

  for (final (name, initial, limit, siblings, expectedCalls) in [
    ('ordinary siblings', 31, 32, 2, 32),
    ('maximum siblings', maximum - 1, maximum, 2, maximum),
    ('two final calls', maximum - 2, maximum, 3, maximum),
    ('already exhausted siblings', maximum, maximum, 2, maximum),
  ]) {
    test(name, () {
      final depths = <int>[];
      final result = run(
        initial: initial,
        limit: limit,
        siblings: siblings,
        policy: 'keep_text',
        observedDepths: depths,
      );
      final admitted = expectedCalls - initial;
      expect(depths, List.filled(admitted, 1));
      expect(result.ast, {
        'nodes': [
          ...List.filled(admitted, 'parsed'),
          ...List.filled(siblings - admitted, 'x'),
        ],
      });
      expect(result.resources.totalCalls, expectedCalls);
      expect(result.resources.remainingSteps, 100 - admitted);
      expect(result.diagnostics, hasLength(siblings - admitted));
      for (final diagnostic in result.diagnostics) {
        expect(diagnostic['code'], 'staged_call_limit_exceeded');
        expect(diagnostic['calls'], limit == maximum ? maximum : limit + 1);
        expect(diagnostic['maximum'], limit);
      }
    });
  }

  test('last available call cannot reset at the next depth', () {
    final depths = <int>[];
    final result = run(
      initial: maximum - 1,
      limit: maximum,
      observedDepths: depths,
      lineage: true,
      policy: 'keep_text',
    );
    expect(depths, [1]);
    expect(result.ast, {
      'nodes': ['x'],
    });
    expect(result.resources.totalCalls, maximum);
    expect(result.resources.remainingSteps, 99);
    expect(result.diagnostics, hasLength(1));
    expect(result.diagnostics.single['code'], 'staged_call_limit_exceeded');
    expect(result.diagnostics.single['calls'], maximum);
    expect(result.diagnostics.single['stage_chain'], hasLength(1));
  });

  for (final (name, remaining, required, safeCost, ceiling, expected) in [
    ('zero work', 0, 0, 0, 1000, 0),
    ('exact dispatch work', 1, 1, 0, 1000, 0),
    ('exact callback work', 2, 1, 1, 1000, 0),
    ('maximum dispatch subtraction', maximum, maximum, 0, maximum, 0),
    ('maximum callback subtraction', maximum, 0, maximum, maximum, 0),
  ]) {
    test(name, () {
      final depths = <int>[];
      final result = run(
        initial: maximum - 1,
        limit: maximum,
        observedDepths: depths,
        remainingSteps: remaining,
        requiredSteps: required,
        safePointCost: safeCost,
        stepCeiling: ceiling,
      );
      expect(depths, [1]);
      expect(result.ast, {
        'nodes': ['parsed'],
      });
      expect(result.resources.totalCalls, maximum);
      expect(result.resources.remainingSteps, expected);
    });
  }

  for (final (name, cancelled, now, steps, code) in [
    ('cancellation precedes calls', true, 101, 0, 'staged_cancelled'),
    ('deadline precedes calls', false, 101, 0, 'staged_deadline_exceeded'),
    ('work precedes calls', false, 0, 0, 'staged_budget_exhausted'),
  ]) {
    test(name, () {
      final depths = <int>[];
      expect(
        () => run(
          initial: maximum,
          limit: maximum,
          observedDepths: depths,
          cancelled: cancelled,
          now: now,
          remainingSteps: steps,
        ),
        throwsA(
          isA<StagedAstEnrichmentException>().having(
            (error) => error.code,
            'code',
            code,
          ),
        ),
      );
      expect(depths, isEmpty);
    });
  }
}
