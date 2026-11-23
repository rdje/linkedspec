// Authored caller-side probe, also copied unchanged into the isolated caller.
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';

typedef ObserverActionInvoke =
    Object? Function(RuntimeSemanticObservationSink sink);

List<Map<String, Object?>> runObserverActionProbe(
  String route,
  String target,
  ObserverActionInvoke invoke, {
  String? tracePath,
}) {
  List<Map<String, Object?>> eventJson(
    List<RuntimeSemanticObservationEvent> events,
  ) => [for (final event in events) event.toJson()];
  bool? traceBalanced() => tracePath == null
      ? null
      : observerTraceBalanced(File(tracePath).readAsStringSync());

  final successEvents = <RuntimeSemanticObservationEvent>[];
  final value = invoke(successEvents.add);
  final rows = <Map<String, Object?>>[
    {
      'name': '$route/success',
      'route': route,
      'scenario': 'success',
      'value': value,
      'events': eventJson(successEvents),
      'trace_balanced': traceBalanced(),
    },
  ];
  for (final finalResult in [false, true]) {
    final scenario = finalResult ? 'final' : 'slot';
    for (final (kind, failure) in <(String, Object)>[
      ('state_error', StateError('caller-state-error')),
      ('runtime_error', RuntimeInterpreterException('caller-runtime-error')),
      ('opaque_object', Object()),
    ]) {
      final name = '$route/$scenario/$kind';
      final originalStack = StackTrace.fromString('caller-stack:$name');
      final events = <RuntimeSemanticObservationEvent>[];
      Object? caught;
      StackTrace? caughtStack;
      try {
        invoke((event) {
          events.add(event);
          final selected = finalResult
              ? event.eventKind ==
                    RuntimeSemanticObservationEventKind.ruleResult
              : event.eventKind ==
                        RuntimeSemanticObservationEventKind.regexSlotSelected &&
                    event.targetRule == target;
          if (selected) {
            Error.throwWithStackTrace(failure, originalStack);
          }
        });
      } on Object catch (error, stack) {
        caught = error;
        caughtStack = stack;
      }
      final failureTraceBalanced = traceBalanced();
      final laterEvents = <RuntimeSemanticObservationEvent>[];
      final laterValue = invoke(laterEvents.add);
      rows.add({
        'name': name,
        'route': route,
        'scenario': scenario,
        'same_error': identical(caught, failure),
        'same_stack': identical(caughtStack, originalStack),
        'error_type': caught?.runtimeType.toString(),
        'events': eventJson(events),
        'trace_balanced': failureTraceBalanced,
        'later_value': laterValue,
        'later_events': eventJson(laterEvents),
        'later_trace_balanced': traceBalanced(),
      });
    }
  }
  return rows;
}

bool observerTraceBalanced(String text) {
  final scopes = <String>[];
  var entered = 0;
  final scopeLine = RegExp(r'^\[[A-Z]+\]\[(enter|exit)\] ( *)(->|<-) (\S+)');
  for (final line in text.split('\n')) {
    final match = scopeLine.firstMatch(line);
    if (match == null) {
      continue;
    }
    final indent = match[2]!.length;
    final topic = match[4]!;
    if (match[1] == 'enter') {
      if (match[3] != '->' || indent != scopes.length * 2) {
        return false;
      }
      scopes.add(topic);
      entered += 1;
    } else {
      if (scopes.isEmpty ||
          scopes.removeLast() != topic ||
          match[3] != '<-' ||
          indent != scopes.length * 2) {
        return false;
      }
    }
  }
  return entered > 0 && scopes.isEmpty;
}
