// FUTURE-PARITY-BACKLOG.10.5.5.2 — immutable observed-index derivation.

import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_dart/src/semantic/sha256.dart';
import 'package:test/test.dart';

const _input = 'ab\n';
const _inputIdentity =
    'input:sha256:a63d8014dba891345b30174df2b2a57efbb65b4f9f09b98f245d1b3192277ece';
const _responseDigest =
    '36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887';

void main() {
  late String source;
  late CompiledSpec compiled;
  late SemanticIndex base;

  setUpAll(() {
    source = File(
      '../capability_conformance/semantic_introspection/runtime.spec',
    ).readAsStringSync();
    final parsed = parseSpec(source);
    validateSpec(parsed);
    compiled = compileSpec(parsed);
    base = SemanticIndex.fromSource(
      source,
      options: const SemanticIndexOptions(
        logicalName: 'runtime.spec',
        sourceDetailCeiling: SemanticSourceDetail.text,
      ),
    );
  });

  test('derives an immutable snapshot matching the twentieth digest', () {
    final events = _capture(compiled);
    final request = SemanticQuery(
      operation: SemanticQueryOperation.list,
      recordKinds: const ['execution', 'event'],
      source: const SemanticQuerySource(detail: SemanticSourceDetail.identity),
    );
    final neutralRequest = request.toJson();

    expect(base.snapshot.hasExecution, isFalse);
    expect(base.query(request).records, isEmpty);
    final derived = base.withExecutionObservation(events);
    expect(derived.snapshot.hasExecution, isTrue);
    final typed = derived.query(request);
    final neutral = derived.queryNeutral(neutralRequest);

    expect(typed, neutral);
    expect(typed.records.map((record) => record.id), [
      'execution:0',
      'event:execution:0:0',
      'event:execution:0:1',
      'event:execution:0:2',
    ]);
    expect(_canonicalDigest(typed.toJson()), _responseDigest);

    final relations = derived.query(
      SemanticQuery(
        operation: SemanticQueryOperation.relations,
        subjects: const ['execution:0'],
        relationKinds: const ['observed_as'],
        source: const SemanticQuerySource(
          detail: SemanticSourceDetail.identity,
        ),
      ),
    );
    expect(relations.relations.map((relation) => relation.id), [
      'relation:observed_as:execution:0:event:execution:0:0:0',
      'relation:observed_as:execution:0:event:execution:0:1:1',
      'relation:observed_as:execution:0:event:execution:0:2:2',
    ]);
    expect(relations.relations.map((relation) => relation.evidenceIds), [
      ['regex:rule:Top:0'],
      ['regex:rule:Top:1'],
      ['rule:Top'],
    ]);

    events[0] = _slot(position: 999);
    final detached = typed.toJson();
    final records = detached['records']! as List<Object?>;
    final execution = records.first as Map<String, Object?>;
    (execution['facts']! as Map<String, Object?>)['status'] = 'mutated';
    expect(_canonicalDigest(derived.query(request).toJson()), _responseDigest);
    expect(base.snapshot.hasExecution, isFalse);
    expect(base.query(request).records, isEmpty);
  });

  test('observed Dart shapes reflect compatible returns and matches', () {
    final graph = File(
      '../capability_conformance/semantic_introspection/graph.spec',
    ).readAsStringSync();
    const action = 'Top::|\n /x/ -> Top[0] { return(7) }\n';
    const repeat = 'Top::OR{2}\n /x/ -> Top[0] { return(7) }\n';
    const exit = ' E { return(["done"]) }\n';
    const shared =
        'Top::|\n -> Child[0] { return("one") }\n'
        ' -> Child[0] { return(7) }\nChild:OR /a/\n';
    final request = SemanticQuery(
      operation: SemanticQueryOperation.list,
      recordKinds: const ['execution', 'event'],
    );
    final actual = <List<String>>[];
    final expected = <List<String>>[];
    for (final (source, input, value, slots, shape)
        in <(String, String, Object?, List<String>, String)>[
          (graph, 'a', 'first', ['string'], 'unknown'),
          (action, 'x', 7, ['number'], 'number'),
          (action, 'z', null, [], 'unknown'),
          ('$action$exit', 'z', ['done'], [], 'array/string'),
          ('$action$exit', 'x', 7, ['number'], 'unknown'),
          (repeat, 'x', null, ['number'], 'unknown'),
          (repeat, 'xx', [7, 7], ['number', 'number'], 'array/number'),
          ('$repeat$exit', 'x', null, ['number'], 'unknown'),
          (
            '$repeat$exit',
            'xx',
            ['done'],
            ['number', 'number'],
            'array/string',
          ),
          (
            'Top::|\n I { return(true) }\n /x/ -> Top[0] { return(7) }\n$exit',
            'x',
            true,
            [],
            'unknown',
          ),
          (
            '$repeat LE { return(true) }\n$exit',
            'xx',
            true,
            ['number'],
            'unknown',
          ),
          (shared, 'a', 'one', ['unknown'], 'unknown'),
          (shared.replaceFirst('"one"', '1'), 'a', 1, ['number'], 'number'),
          (
            'Top::AND\n => Child { return(7) }\n${exit}Child:\n I { return("sub") }\n',
            'x',
            7,
            [],
            'unknown',
          ),
        ]) {
      final parsed = parseSpec(source);
      validateSpec(parsed);
      final events = <RuntimeSemanticObservationEvent>[];
      final result = LinkedSpecRuntimeEngine(
        compileSpec(parsed),
      ).parse(input, semanticObservationSink: events.add);
      expect(
        result.value,
        value,
        reason: 'native result on $input for $source',
      );
      final index = SemanticIndex.fromSource(
        source,
        options: const SemanticIndexOptions(
          logicalName: 'observed-shapes.spec',
          sourceDetailCeiling: SemanticSourceDetail.none,
        ),
      );
      final response = index.withExecutionObservation(events).query(request);
      expect(response.ok, isTrue);
      expect(response.records, hasLength(slots.length + 2));
      actual.add([
        for (final record in response.records)
          _valueShapePath(
            record.facts[record.kind == 'execution'
                ? 'result_shape'
                : 'value_shape'],
          ),
      ]);
      expected.add([shape, ...slots, shape]);
    }
    expect(actual, expected);
  });

  test('rejects malformed foreign reordered and duplicate-final events', () {
    final valid = _expectedEvents();
    final cases = <(String, List<RuntimeSemanticObservationEvent>)>[
      ('empty', []),
      ('missing result', valid.take(2).toList()),
      ('duplicate final', [...valid, valid.last]),
      ('reordered final', [valid[0], valid[2], valid[1]]),
      (
        'foreign contract',
        [_slot(contractId: 'future-contract'), valid[1], valid[2]],
      ),
      ('missing rule label', [_slot(ruleLabel: ''), valid[1], valid[2]]),
      ('missing slot target', [_slot(targetRule: null), valid[1], valid[2]]),
      ('missing slot index', [_slot(regexIndex: null), valid[1], valid[2]]),
      ('negative slot index', [_slot(regexIndex: -1), valid[1], valid[2]]),
      ('negative slot position', [_slot(position: -1), valid[1], valid[2]]),
      (
        'slot carries result state',
        [_slot(status: 'succeeded'), valid[1], valid[2]],
      ),
      (
        'result carries slot state',
        [valid[0], valid[1], _result(targetRule: 'Top', regexIndex: 0)],
      ),
      ('foreign slot', [_slot(targetRule: 'Missing'), valid[1], valid[2]]),
      (
        'foreign result rule',
        [valid[0], valid[1], _result(ruleLabel: 'Missing')],
      ),
      ('failed result', [valid[0], valid[1], _result(status: 'failed')]),
      ('negative result position', [valid[0], valid[1], _result(position: -1)]),
      (
        'missing input identity',
        [valid[0], valid[1], _result(inputIdentity: null)],
      ),
      (
        'malformed input identity',
        [valid[0], valid[1], _result(inputIdentity: 'input:sha256:xyz')],
      ),
    ];

    for (final (label, observation) in cases) {
      expect(
        () => base.withExecutionObservation(observation),
        throwsA(
          isA<SemanticIndexError>()
              .having((error) => error.stage, 'stage', 'execution_observation')
              .having(
                (error) => error.code,
                'code',
                'semantic_index_invalid_observation',
              ),
        ),
        reason: label,
      );
    }
  });

  test('requires the selecting rule to own the selected slot relation', () {
    const unrelatedSource = '''
Top::
 /a/ -> Top[0] { return("top") }

Other::
 /b/ -> Other[0] { return("other") }
''';
    final unrelated = SemanticIndex.fromSource(
      unrelatedSource,
      options: const SemanticIndexOptions(
        logicalName: 'unrelated.spec',
        sourceDetailCeiling: SemanticSourceDetail.text,
      ),
    );
    final events = [
      _slot(ruleLabel: 'Top', targetRule: 'Other'),
      _result(ruleLabel: 'Top'),
    ];

    expect(
      () => unrelated.withExecutionObservation(events),
      throwsA(
        isA<SemanticIndexError>().having(
          (error) => error.message,
          'message',
          contains("does not select regex slot 'Other[0]'"),
        ),
      ),
    );
  });

  for (final (label, edges, input, value, slotShape) in [
    ('anchored', ' /x/ -> Child { return(7) }', 'x', 7, 'number'),
    ('edge only', ' -> Child { return(7) }', 'x', 7, 'number'),
    ('miss', ' -> Child { return(7) }', 'y', null, null),
    (
      'shared indexed slot',
      ' -> Child { return("first") }\n -> Child[0] { return(7) }',
      'x',
      'first',
      'unknown',
    ),
  ]) {
    test('Dart direct observations follow compiled target slots: $label', () {
      final source = 'Top::|\n$edges\nChild:OR\n /x/\n /y/\nOther:OR /a/\n';
      final parsed = parseSpec(source);
      validateSpec(parsed);
      final compiled = compileSpec(parsed);
      final directEdge = compiled.rulesByLabel['Top']!.actionEdges.first;
      expect(directEdge.selectorKind, 'unindexed');
      expect(directEdge.childRegexIndex, 0);
      final events = <RuntimeSemanticObservationEvent>[];
      final result = LinkedSpecRuntimeEngine(
        compiled,
      ).parse(input, semanticObservationSink: events.add);
      expect(result.value, value);
      expect(events, hasLength(slotShape == null ? 1 : 2));

      final index = SemanticIndex.fromSource(
        source,
        options: const SemanticIndexOptions(
          logicalName: 'direct-observation.spec',
          sourceDetailCeiling: SemanticSourceDetail.text,
        ),
      );
      const edgeIds = ['edge:rule:Top:0'];
      final edge = index
          .query(
            SemanticQuery(
              operation: SemanticQueryOperation.get,
              subjects: edgeIds,
            ),
          )
          .records
          .single;
      expect(edge.facts['source_form'], 'direct');
      final edgeRelations = index.query(
        SemanticQuery(
          operation: SemanticQueryOperation.relations,
          subjects: edgeIds,
          relationKinds: const ['dispatches_to', 'selects_regex'],
          budget: const SemanticQueryBudget(maxDepth: 1),
        ),
      );
      expect(edgeRelations.relations.single.kind, 'dispatches_to');
      expect(edgeRelations.relations.single.toId, 'rule:Child');

      final observed = index.withExecutionObservation(events);
      final observedEvents = observed
          .query(
            SemanticQuery(
              operation: SemanticQueryOperation.list,
              recordKinds: const ['event'],
              source: const SemanticQuerySource(
                detail: SemanticSourceDetail.text,
              ),
            ),
          )
          .records;
      expect(observedEvents.last.facts['event_kind'], 'rule_result');
      if (slotShape == null) {
        expect(observedEvents, hasLength(1));
        expect(
          _valueShapePath(observedEvents.single.facts['value_shape']),
          'unknown',
        );
        return;
      }
      expect(events.first.ruleLabel, 'Top');
      expect(events.first.targetRule, 'Child');
      expect(events.first.regexIndex, 0);
      expect(observedEvents.first.source!.excerpt, '/x/');
      expect(
        _valueShapePath(observedEvents.first.facts['value_shape']),
        slotShape,
      );
      final evidence = observed.query(
        SemanticQuery(
          operation: SemanticQueryOperation.relations,
          subjects: const ['execution:0'],
          relationKinds: const ['observed_as'],
        ),
      );
      expect(evidence.relations.first.evidenceIds, ['regex:rule:Child:0']);

      for (final (owner, target, slot) in [
        ('Top', 'Child', 1),
        ('Top', 'Other', 0),
        ('Other', 'Child', 0),
      ]) {
        final wrong = RuntimeSemanticObservationEvent.regexSlotSelected(
          ruleLabel: owner,
          targetRule: target,
          regexIndex: slot,
          position: events.first.position,
        );
        expect(
          () => index.withExecutionObservation([wrong, events.last]),
          throwsA(
            isA<SemanticIndexError>().having(
              (error) => error.code,
              'code',
              'semantic_index_invalid_observation',
            ),
          ),
        );
      }
    });
  }

  const ordered = 'Top::AND\n /a/\n /b/\n E { return("done") }\n';
  final repeated = ordered.replaceFirst('::AND', '::AND{2}');
  final choice = ordered.replaceFirst('::AND', '::|');
  final repeatedChoice = ordered.replaceFirst('::AND', '::OR{2}');
  const sharedMatcher = '''
Top::AND{1}
 /a/ -> One | Two[0] { set(state, 1) }
 /b/
 E { return("done") }
One:OR
 /x/
Two:OR
 /y/
''';
  const indexedEntry = '''
Top::|
 -> Child[1] { return(call(Child)) }
Child:|
 /a/
 /b/
 -> Child[0] { return("edge") }
 E { return("exit") }
''';
  const a = ('Top', 'Top', 0, '/a/', 'unknown');
  const b = ('Top', 'Top', 1, '/b/', 'unknown');
  const one = ('Top', 'One', 0, '/x/', 'unknown');
  const two = ('Top', 'Two', 0, '/y/', 'unknown');
  const noSlots = <(String, String, int, String, String)>[];
  for (final (label, grammar, input, value, slots, finalShape) in [
    ('ordered', ordered, 'ab', 'done', [a, b], 'string'),
    ('partial order', ordered, 'a', null, [a], 'unknown'),
    ('empty order', ordered, 'z', null, noSlots, 'unknown'),
    ('two ordered groups', repeated, 'abab', 'done', [a, b, a, b], 'string'),
    ('partial second group', repeated, 'aba', null, [a, b, a], 'unknown'),
    ('choice', choice, 'b', 'done', [b], 'string'),
    ('choice miss', choice, 'z', 'done', noSlots, 'string'),
    ('choice repetition', repeatedChoice, 'bb', 'done', [b, b], 'string'),
    ('partial repeated choice', repeatedChoice, 'b', null, [b], 'unknown'),
    (
      'sparse action',
      'Top::AND\n /a/\n /b/\n -> Top[1] { return(7) }\n',
      'ab',
      7,
      [a, ('Top', 'Top', 1, '/b/', 'number')],
      'number',
    ),
    ('shared matcher partial', sharedMatcher, 'a', null, [one, two], 'unknown'),
    (
      'shared matcher complete',
      sharedMatcher,
      'ab',
      'done',
      [one, two, b],
      'string',
    ),
    (
      'indexed choice entry',
      indexedEntry,
      'bb',
      'exit',
      [
        ('Top', 'Child', 1, '/b/', 'unknown'),
        ('Child', 'Child', 1, '/b/', 'unknown'),
      ],
      'unknown',
    ),
    (
      'indexed repeated choice entry',
      indexedEntry.replaceFirst('Child:|', 'Child:OR'),
      'bb',
      'exit',
      [
        ('Top', 'Child', 1, '/b/', 'unknown'),
        ('Child', 'Child', 1, '/b/', 'unknown'),
      ],
      'unknown',
    ),
  ]) {
    test(
      'Dart structural observations follow native matcher steps: $label',
      () {
        final parsed = parseSpec(grammar);
        validateSpec(parsed);
        final events = <RuntimeSemanticObservationEvent>[];
        final run = LinkedSpecRuntimeEngine(
          compileSpec(parsed),
        ).parse(input, semanticObservationSink: events.add);
        expect(run.value, value);
        expect(events, hasLength(slots.length + 1));
        expect(
          events
              .take(slots.length)
              .map(
                (event) =>
                    (event.ruleLabel, event.targetRule, event.regexIndex),
              ),
          slots.map((slot) => (slot.$1, slot.$2, slot.$3)),
        );
        final index = SemanticIndex.fromSource(
          grammar,
          options: const SemanticIndexOptions(
            logicalName: 'structural-observation.spec',
            sourceDetailCeiling: SemanticSourceDetail.text,
          ),
        );
        final observed = index
            .withExecutionObservation(events)
            .query(
              SemanticQuery(
                operation: SemanticQueryOperation.list,
                recordKinds: const ['execution', 'event'],
                source: const SemanticQuerySource(
                  detail: SemanticSourceDetail.text,
                ),
              ),
            );
        expect(observed.ok, isTrue);
        final execution = observed.records.first;
        expect(_valueShapePath(execution.facts['result_shape']), finalShape);
        expect(
          _valueShapePath(observed.records.last.facts['value_shape']),
          finalShape,
        );
        expect(
          observed.records
              .skip(1)
              .take(slots.length)
              .map(
                (event) => (
                  event.source!.excerpt,
                  _valueShapePath(event.facts['value_shape']),
                ),
              ),
          slots.map((slot) => (slot.$4, slot.$5)),
        );
      },
    );
  }

  final zeroChoice = indexedEntry.replaceFirst('Child:|', 'Child:OR{0,0}');
  for (final (label, grammar) in [
    ('with an action', zeroChoice),
    (
      'without an action',
      zeroChoice.replaceFirst(' -> Child[0] { return("edge") }\n', ''),
    ),
  ]) {
    test('Dart rejects a structural slot at zero choice maximum $label', () {
      final parsed = parseSpec(grammar);
      validateSpec(parsed);
      final events = <RuntimeSemanticObservationEvent>[];
      final run = LinkedSpecRuntimeEngine(
        compileSpec(parsed),
      ).parse('bb', semanticObservationSink: events.add);
      expect(run.value, 'exit');
      expect(events, hasLength(2));
      expect(events.first.ruleLabel, 'Top');
      final index = SemanticIndex.fromSource(
        grammar,
        options: const SemanticIndexOptions(
          logicalName: 'inactive-selection.spec',
          sourceDetailCeiling: SemanticSourceDetail.span,
        ),
      );
      expect(
        index.withExecutionObservation(events).snapshot.hasExecution,
        isTrue,
      );
      final invalid = RuntimeSemanticObservationEvent.regexSlotSelected(
        ruleLabel: 'Child',
        targetRule: 'Child',
        regexIndex: 1,
        position: 1,
      );
      expect(
        () => index.withExecutionObservation([
          events.first,
          invalid,
          events.last,
        ]),
        throwsA(
          isA<SemanticIndexError>().having(
            (error) => error.code,
            'code',
            'semantic_index_invalid_observation',
          ),
        ),
      );
    });
  }

  test('an already observed or failed index cannot derive again', () {
    final valid = _expectedEvents();
    final derived = base.withExecutionObservation(valid);
    expect(
      () => derived.withExecutionObservation(valid),
      throwsA(
        isA<SemanticIndexError>()
            .having((error) => error.stage, 'stage', 'execution_observation')
            .having(
              (error) => error.code,
              'code',
              'semantic_index_invalid_observation',
            ),
      ),
    );

    final failed = SemanticIndex.fromSource(
      'Top:: Missing\n',
      options: const SemanticIndexOptions(
        logicalName: 'failed.spec',
        sourceDetailCeiling: SemanticSourceDetail.span,
      ),
    );
    expect(failed.snapshot.state, SemanticSnapshotState.failedCompilation);
    expect(
      () => failed.withExecutionObservation(valid),
      throwsA(isA<SemanticIndexError>()),
    );
  });
}

String _valueShapePath(Object? shape) {
  final kinds = <String>[];
  while (shape is Map<String, Object?>) {
    kinds.add(shape['kind']! as String);
    shape = shape['element'];
  }
  return kinds.join('/');
}

List<RuntimeSemanticObservationEvent> _capture(CompiledSpec compiled) {
  final events = <RuntimeSemanticObservationEvent>[];
  final result = LinkedSpecRuntimeEngine(
    compiled,
  ).parse(_input, semanticObservationSink: events.add);
  expect(result.value, ['A', 'B']);
  return events;
}

List<RuntimeSemanticObservationEvent> _expectedEvents() => [
  _slot(),
  _slot(regexIndex: 1, position: 2),
  _result(),
];

RuntimeSemanticObservationEvent _slot({
  String contractId = linkedSpecSemanticExecutionObservationContract,
  String ruleLabel = 'Top',
  String? targetRule = 'Top',
  int? regexIndex = 0,
  int position = 1,
  String? inputIdentity,
  String? status,
}) => RuntimeSemanticObservationEvent(
  contractId: contractId,
  eventKind: RuntimeSemanticObservationEventKind.regexSlotSelected,
  ruleLabel: ruleLabel,
  targetRule: targetRule,
  regexIndex: regexIndex,
  position: position,
  inputIdentity: inputIdentity,
  status: status,
);

RuntimeSemanticObservationEvent _result({
  String contractId = linkedSpecSemanticExecutionObservationContract,
  String ruleLabel = 'Top',
  String? targetRule,
  int? regexIndex,
  int position = 2,
  String? inputIdentity = _inputIdentity,
  String? status = 'succeeded',
}) => RuntimeSemanticObservationEvent(
  contractId: contractId,
  eventKind: RuntimeSemanticObservationEventKind.ruleResult,
  ruleLabel: ruleLabel,
  targetRule: targetRule,
  regexIndex: regexIndex,
  position: position,
  inputIdentity: inputIdentity,
  status: status,
);

String _canonicalDigest(Map<String, Object?> value) =>
    sha256Hex(utf8.encode(jsonEncode(_canonicalValue(value))));

Object? _canonicalValue(Object? value) {
  if (value case Map<Object?, Object?>()) {
    final keys = value.keys.map((key) => key.toString()).toList()..sort();
    return <String, Object?>{
      for (final key in keys) key: _canonicalValue(value[key]),
    };
  }
  if (value case List<Object?>()) {
    return [for (final item in value) _canonicalValue(item)];
  }
  return value;
}
