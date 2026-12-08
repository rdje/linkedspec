import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';

void main(List<String> arguments) {
  final cases = jsonDecode(File(arguments.single).readAsStringSync()) as List<dynamic>;
  for (final entry in cases.cast<Map<String, dynamic>>()) {
    final parsed = parseSpec(entry['source'] as String);
    validateSpec(parsed);
    final compiled = compileSpec(parsed);
    final outcomes = <Map<String, Object?>>[];
    for (final input in (entry['inputs'] as List<dynamic>).cast<String>()) {
      final events = <RuntimeSemanticObservationEvent>[];
      final result = LinkedSpecRuntimeEngine(compiled).parse(input, semanticObservationSink: events.add);
      outcomes.add({
        'input': input,
        'value': result.value,
        'position': result.cursorCharOffset,
        'events': events.map((event) => event.toJson()).toList(),
      });
    }
    stdout.writeln(jsonEncode({'id': entry['id'], 'outcomes': outcomes}));
  }
}
