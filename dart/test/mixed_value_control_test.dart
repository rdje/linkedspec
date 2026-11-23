import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

void main() {
  test('typed control operands retain eager block ownership', () {
    for (final (name, field) in [
      ('if', 'condition'),
      ('elseif', 'condition'),
      ('while', 'condition'),
      ('switch', 'source_expr'),
      ('case', 'match'),
    ]) {
      final source = '$name({ "😀"; true }) {}';
      final expression = parseActionExpression(source);
      final encoded = expression.toJson();
      expect((encoded[field] as Map)['kind'], 'block_value', reason: name);
      final arguments = switch (expression) {
        ActionControlIfExpr(:final args) ||
        ActionControlWhileExpr(:final args) ||
        ActionControlSwitchExpr(:final args) ||
        ActionControlCaseExpr(:final args) => args,
        _ => throw StateError('unexpected control $name'),
      };
      final argument = arguments.single.value.toJson();
      expect(argument, encoded[field]);
      expect(argument['source'], '{ "😀"; true }');
      final span = argument['source_span'] as Map;
      expect(span['start'], source.indexOf('{'));
      expect(span['end'], source.indexOf('}') + 1);
    }
  });
  final fixture =
      jsonDecode(
            File(
              'test/fixtures/mixed_value_control_contract.json',
            ).readAsStringSync(),
          )
          as Map;
  for (final raw in fixture['cases'] as List) {
    final row = raw as Map;
    test('${row['id']} preserves literal value and continuation', () {
      for (final route in _routes(row['source'] as String).entries) {
        for (final traced in [false, true]) {
          final trace = traced ? _trace() : null;
          for (var attempt = 0; attempt < 2; attempt++) {
            final result = route.value('x', trace: trace);
            expect(result.value, row['value'], reason: route.key);
            expect(result.matched, isTrue);
            expect(result.cursorCodeUnit, 1);
            if (trace != null) _expectBalanced(trace);
          }
        }
      }
    });
  }
  for (final raw in fixture['failures'] as List) {
    final row = raw as Map;
    test('${row['id']} preserves diagnostics guards and later reuse', () {
      final routes = _routes(row['source'] as String, maxIterations: 3);
      final controls = _routes(
        row['control_source'] as String,
        maxIterations: 3,
      );
      for (final route in routes.entries) {
        final trace = _trace();
        final control = _failure(controls[route.key]!);
        final error = _failure(route.value, trace: trace);
        expect(error.message, control.message, reason: route.key);
        expect(error.message, contains(row['message'] as String));
        expect(error.diagnostic, isNotNull);
        expect(error.diagnostic!.code, control.diagnostic!.code);
        _expectBalanced(trace);
        final later = route.value('y', trace: trace);
        expect(later.value, row['healthy_value']);
        expect(later.cursorCodeUnit, 1);
        _expectBalanced(trace);
      }
    });
  }
  test('observer failure in a selected value control preserves identity', () {
    const source =
        'Top:: I { result={ if(true); if(true) { '
        'return(call(Child)) }; endif(); "bad" }; '
        'return(["continued",result]) }\nChild: /x/ E {return("ok")}\n';
    for (final route in _routes(source).entries) {
      final original = StateError('mixed-control-observer');
      final stack = StackTrace.fromString('mixed-control-caller-stack');
      final trace = _trace();
      final failedEvents = <RuntimeSemanticObservationEvent>[];
      Object? caught;
      StackTrace? caughtStack;
      try {
        route.value(
          'x',
          trace: trace,
          sink: (event) {
            failedEvents.add(event);
            Error.throwWithStackTrace(original, stack);
          },
        );
      } on Object catch (error, actualStack) {
        caught = error;
        caughtStack = actualStack;
      }
      expect(identical(caught, original), isTrue, reason: route.key);
      expect(identical(caughtStack, stack), isTrue);
      expect(failedEvents.length, 1);
      expect(
        failedEvents.single.eventKind,
        RuntimeSemanticObservationEventKind.regexSlotSelected,
      );
      _expectBalanced(trace);
      final laterEvents = <RuntimeSemanticObservationEvent>[];
      expect(route.value('x', trace: trace, sink: laterEvents.add).value, [
        'continued',
        'ok',
      ]);
      expect(laterEvents.map((event) => event.eventKind), [
        RuntimeSemanticObservationEventKind.regexSlotSelected,
        RuntimeSemanticObservationEventKind.ruleResult,
      ]);
      _expectBalanced(trace);
    }
  });
}

typedef _Invoke =
    RuntimeParseResult Function(
      String input, {
      LinkedSpecTraceEmitter? trace,
      RuntimeSemanticObservationSink? sink,
    });

Map<String, _Invoke> _routes(String source, {int maxIterations = 10000}) {
  final parsed = parseSpecWithStagedUserFunctionDefinitions(source);
  validateSpec(parsed);
  final restored = SpecFile.fromJson(
    (jsonDecode(jsonEncode(parsed.toJson())) as Map).cast<String, Object?>(),
  );
  final result = <String, _Invoke>{};
  for (final (name, spec) in [('native', parsed), ('restored', restored)]) {
    final compiled = compileSpec(spec);
    final engine = LinkedSpecRuntimeEngine(
      compiled,
      maxIterations: maxIterations,
    );
    final rows = buildGeneratedRulePlan(compiled);
    validateGeneratedRulePlanV2(compiled, rows, 'mixed-controls.spec');
    final plan = {
      for (final row in rows)
        row.label: GeneratedRuleFamily.values.singleWhere(
          (family) => family.wireName == row.family,
        ),
    };
    result[name] = (input, {trace, sink}) =>
        engine.parse(input, trace: trace, semanticObservationSink: sink);
    result['$name/plan'] = (input, {trace, sink}) =>
        engine.executeGeneratedWithPlan(
          input,
          plan,
          'mixed-controls.spec',
          trace: trace,
          semanticObservationSink: sink,
        );
  }
  return result;
}

RuntimeInterpreterException _failure(
  _Invoke invoke, {
  LinkedSpecTraceEmitter? trace,
}) {
  try {
    invoke('x', trace: trace);
    fail('expected the authored runtime failure');
  } on RuntimeInterpreterException catch (error) {
    return error;
  }
}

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
      entered++;
    } else if (event.kind == LinkedSpecTraceEventKind.exit) {
      expect(scopes, isNotEmpty);
      expect(event.topic, scopes.removeLast());
    }
  }
  expect(entered, greaterThan(0));
  expect(scopes, isEmpty);
}
