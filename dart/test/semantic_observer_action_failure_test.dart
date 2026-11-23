import 'dart:convert';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

import 'fixtures/semantic_observer_action_cases.dart';

typedef _Invoke =
    RuntimeParseResult Function(
      RuntimeSemanticObservationSink sink,
      LinkedSpecTraceEmitter? trace,
    );

void main() {
  test('pure functions keep parser-state denial before observation', () {
    const source =
        'fn selected() { return(call(Child)) }\n'
        'Top:: I { return(selected()) }\n'
        'Child: /x/ E { return("ok") }\n';
    for (final route in _routes(source, 'forbidden_function').entries) {
      final trace = _trace();
      for (var attempt = 0; attempt < 2; attempt += 1) {
        final events = <RuntimeSemanticObservationEvent>[];
        Object? caught;
        try {
          route.value(events.add, trace);
        } on Object catch (error) {
          caught = error;
        }
        expect(
          caught,
          isA<RuntimeInterpreterException>()
              .having(
                (error) => error.message,
                'message',
                contains('parser-state helper'),
              )
              .having((error) => error.message, 'helper', contains('call'))
              .having((error) => error.diagnostic, 'diagnostic', isNotNull),
          reason: route.key,
        );
        expect(events, isEmpty, reason: route.key);
        _expectBalanced(trace);
      }
    }
  });
  for (final fixture in observerActionCases) {
    final routes = _routes(fixture.source, fixture.id);
    test('${fixture.id} success keeps exact ordered observations', () {
      for (final route in routes.entries) {
        final events = <RuntimeSemanticObservationEvent>[];
        final trace = _trace();
        final result = route.value(events.add, trace);
        expect(result.value, 'ok', reason: route.key);
        expect(result.cursorCharOffset, 1, reason: route.key);
        expect(events, _expected(fixture), reason: route.key);
        _expectBalanced(trace);
      }
    });

    for (final route in routes.entries) {
      for (final traced in [false, true]) {
        for (final failFinal in [false, true]) {
          test('${fixture.id}/${route.key}/trace=$traced/final=$failFinal '
              'preserves observer identity and cleanup', () {
            for (final failure in <Object>[
              StateError('caller-state-error'),
              RuntimeInterpreterException('caller-runtime-error'),
              Object(),
            ]) {
              final originalStack = StackTrace.fromString(
                'caller-observer-stack:${fixture.id}:${route.key}',
              );
              final trace = traced ? _trace() : null;
              final events = <RuntimeSemanticObservationEvent>[];
              Object? caught;
              StackTrace? caughtStack;
              try {
                route.value((event) {
                  events.add(event);
                  final isTarget = failFinal
                      ? event.eventKind ==
                            RuntimeSemanticObservationEventKind.ruleResult
                      : event.eventKind ==
                                RuntimeSemanticObservationEventKind
                                    .regexSlotSelected &&
                            event.targetRule == fixture.slots.last.$1;
                  if (isTarget) {
                    Error.throwWithStackTrace(failure, originalStack);
                  }
                }, trace);
              } on Object catch (error, stack) {
                caught = error;
                caughtStack = stack;
              }
              expect(identical(caught, failure), isTrue);
              expect(identical(caughtStack, originalStack), isTrue);
              expect(events, _expected(fixture, includeFinal: failFinal));
              if (trace != null) {
                _expectBalanced(trace);
                expect(
                  trace.events.last.details,
                  'semantic_observation_sink_error',
                );
              }

              // Reuse both engine and emitter after failure. A fresh call
              // must have no leaked frames, bindings, events or indentation.
              final later = <RuntimeSemanticObservationEvent>[];
              final result = route.value(later.add, trace);
              expect(result.value, 'ok');
              expect(result.cursorCharOffset, 1);
              expect(later, _expected(fixture));
              if (trace != null) {
                _expectBalanced(trace);
                expect(
                  trace.lines.last,
                  matches(r'^\[[A-Z]+\]\[exit\] <- dart_runtime:parse '),
                );
              }
            }
          });
        }
      }
    }
  }
}

CompiledSpec _compile(String source) {
  final parsed = parseSpecWithStagedUserFunctionDefinitions(source);
  validateSpec(parsed);
  return compileSpec(parsed);
}

List<RuntimeSemanticObservationEvent> _expected(
  ObserverActionCase fixture, {
  bool includeFinal = true,
}) => [
  for (final (label, position) in fixture.slots)
    RuntimeSemanticObservationEvent.regexSlotSelected(
      ruleLabel: label,
      targetRule: label,
      regexIndex: 0,
      position: position,
    ),
  if (includeFinal)
    RuntimeSemanticObservationEvent.ruleResult(
      ruleLabel: 'Top',
      position: 1,
      input: 'x',
    ),
];

LinkedSpecTraceEmitter _trace() => LinkedSpecTraceEmitter(
  LinkedSpecTraceConfig.enabled(LinkedSpecTraceLevel.debug),
  stdoutWriter: (_) {},
);

void _expectBalanced(LinkedSpecTraceEmitter trace) {
  final scopes = <String>[];
  var entered = 0;
  for (final event in trace.events) {
    if (event.kind == LinkedSpecTraceEventKind.enter) {
      scopes.add(event.topic);
      entered += 1;
    } else if (event.kind == LinkedSpecTraceEventKind.exit) {
      expect(scopes, isNotEmpty);
      expect(event.topic, scopes.removeLast());
    }
  }
  expect(entered, greaterThan(0));
  expect(scopes, isEmpty);
}

Map<String, _Invoke> _routes(String source, String id) {
  final compiled = _compile(source);
  final restored = compileSpec(
    SpecFile.fromJson(
      (jsonDecode(
                jsonEncode(
                  parseSpecWithStagedUserFunctionDefinitions(source).toJson(),
                ),
              )
              as Map)
          .cast<String, Object?>(),
    ),
  );
  final engine = LinkedSpecRuntimeEngine(compiled);
  final restoredEngine = LinkedSpecRuntimeEngine(restored);
  final plan = {
    for (final row in buildGeneratedRulePlan(compiled))
      row.label: GeneratedRuleFamily.values.singleWhere(
        (family) => family.wireName == row.family,
      ),
  };
  return <String, _Invoke>{
    'native': (sink, trace) =>
        engine.parse('x', semanticObservationSink: sink, trace: trace),
    'reconstructed': (sink, trace) =>
        restoredEngine.parse('x', semanticObservationSink: sink, trace: trace),
    'generated_plan': (sink, trace) => engine.executeGeneratedWithPlan(
      'x',
      plan,
      'observer-actions/$id.spec',
      semanticObservationSink: sink,
      trace: trace,
    ),
  };
}
