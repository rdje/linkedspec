import 'dart:convert';
import 'dart:io';

import '../dart/lib/src/runtime/staged_ast_enrichment.dart';

typedef JsonObject = Map<String, Object?>;
JsonObject object(Object? value) => (value! as Map).cast<String, Object?>();
JsonObject copy(Object? value) => object(jsonDecode(jsonEncode(value)));

void main(List<String> args) {
  final fixture = object(jsonDecode(File(args[0]).readAsStringSync()));
  final contract = object(jsonDecode(File(args[1]).readAsStringSync()));
  for (final value in fixture['cases']! as List) {
    final row = object(value);
    final snapshot = copy(contract['resolution_snapshot']);
    if (row.containsKey('entry_bytes')) {
      for (final entry in snapshot['entries']! as List) {
        if (object(entry)['resolved_spec_id'] == 'registry:expr-v2') {
          object(object(entry)['ceilings'])['max_diagnostic_bytes'] =
              row['entry_bytes'];
        }
      }
    }
    JsonObject marker(String text, int start) {
      final result = copy(fixture['marker']);
      final sidecar = object(result['staged_parse_job_v2']);
      sidecar['text'] = text;
      sidecar['failure_policy'] = row['failure_policy'];
      final provenance = object(sidecar['provenance']);
      provenance['start'] = start;
      provenance['end'] = start + text.runes.length;
      return result;
    }

    var calls = 0;
    final requests = <Object?>[];
    StagedChildExecution callback(
      JsonObject request,
      StagedRuntimeContext context,
    ) {
      calls += 1;
      requests.add({
        'depth': request['stage_depth'],
        'text': request['text'],
        'stage_chain': copy({'value': request['stage_chain']})['value'],
      });
      if (row['mode'] == 'lineage' && request['stage_depth'] == 1) {
        return StagedChildExecution.success(marker('x', 1));
      }
      final failure = object(fixture['failure']);
      return StagedChildExecution.failure({
        'code': failure['code'],
        'detail':
            (failure['detail_character']! as String) *
            (failure['detail_length']! as int),
      });
    }

    final record = <String, Object?>{'backend': 'dart', 'id': row['id']};
    try {
      final registry = FrozenStagedRegistry.fromSnapshot(
        snapshot: snapshot,
        compiledAuthorities: {
          for (final entry in snapshot['entries']! as List)
            object(entry)['compiled_authority']! as String: callback,
        },
      );
      final options = copy(fixture['options']);
      object(options['caller_ceilings'])['max_diagnostic_bytes'] =
          row['caller_bytes'];
      final recursive = object(fixture['recursive']);
      final result = enrichStagedRecursively(
        registry: registry,
        ast: {
          'nodes': [
            for (var index = 0; index < (row['markers']! as int); index += 1)
              marker(row['mode'] == 'lineage' ? 'xxx' : 'x', index),
          ],
        },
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
      );
      record['result'] = result.toJson();
    } on StagedAstEnrichmentException catch (error) {
      record['error'] = error.toJson();
    }
    record['callbacks'] = calls;
    record['requests'] = requests;
    stdout.writeln(jsonEncode(record));
  }
}
