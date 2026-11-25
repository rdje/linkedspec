// DART-STARTUP-READING.2.17.3: shared real-carrier observation adapter.
import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_dart/src/runtime/staged_ast_enrichment.dart';

typedef JsonObject = Map<String, Object?>;
typedef Carrier = Object? Function(String input, StagedAstEnrichmentSeed seed);
JsonObject object(Object? value) => (value! as Map).cast<String, Object?>();
JsonObject copy(Object? value) => object(jsonDecode(jsonEncode(value)));

List<JsonObject> observeCarriers(
  List<String> args,
  Map<String, Map<String, Carrier>> carriers,
) {
  final fixture = object(jsonDecode(File(args[0]).readAsStringSync()));
  final contract = object(jsonDecode(File(args[1]).readAsStringSync()));
  final nativeFixture = object(jsonDecode(File(args[2]).readAsStringSync()));
  final records = <JsonObject>[];
  for (final value in fixture['cases']! as List) {
    final row = object(value);
    for (final route in carriers[row['failure_policy']]!.entries) {
      final snapshot = copy(contract['resolution_snapshot']);
      (snapshot['aliases']! as List).add({
        'declaring_spec_id': fixture['declaring_spec_id'],
        'authored_id': fixture['parser_selector'],
        'resolved_spec_id': 'registry:expr-v2',
      });
      for (final entry in snapshot['entries']! as List) {
        if (row.containsKey('entry_bytes') &&
            object(entry)['resolved_spec_id'] == 'registry:expr-v2') {
          object(object(entry)['ceilings'])['max_diagnostic_bytes'] =
              row['entry_bytes'];
        }
      }
      final options = copy(nativeFixture['options']);
      options['declaring_spec_id'] = fixture['declaring_spec_id'];
      object(options['caller_ceilings']).addAll({
        'max_diagnostic_bytes': row['caller_bytes'],
        'max_steps': 200,
        'max_result_nodes': 128,
      });
      var calls = 0, starts = 0;
      final requests = <JsonObject>[];
      final outcomes = <JsonObject>[];
      StagedChildExecution callback(
        JsonObject request,
        StagedRuntimeContext context,
      ) {
        calls += 1;
        requests.add({
          'depth': request['stage_depth'],
          'path': jsonDecode(jsonEncode(request['parent_ast_path'])),
          'effective_bytes': object(
            request['effective'],
          )['max_diagnostic_bytes'],
          'text': request['text'],
        });
        final right = jsonEncode(request['parent_ast_path']) == '[1]';
        if (row['behavior'] == 'right_success' && right)
          return StagedChildExecution.success('ok');
        if (row['behavior'] == 'right_marker' &&
            right &&
            request['stage_depth'] == 1) {
          final marker = copy(nativeFixture['marker']);
          final sidecar = object(marker['staged_parse_job_v2']);
          sidecar.addAll({
            'parser_spec_id': fixture['parser_selector'],
            'text': 'x',
            'result_policy': 'replace_marker',
            'failure_policy': row['failure_policy'],
          });
          final provenance = copy(request['source_provenance']);
          final start = provenance['start']! as int;
          provenance.addAll({'start': start + 1, 'end': start + 2});
          sidecar['provenance'] = provenance;
          return StagedChildExecution.success(marker);
        }
        final failure = object(fixture['failure']);
        return StagedChildExecution.failure({
          'code': failure['code'],
          'detail':
              (failure['detail']! as String) * (failure['repeat']! as int),
        });
      }

      final seed = StagedAstEnrichmentSeed(
        registrySnapshot: snapshot,
        compiledAuthorities: {
          for (final entry in snapshot['entries']! as List)
            object(entry)['compiled_authority']! as String: callback,
        },
        options: options,
        recursiveAuthority: () {
          starts += 1;
          return StagedRecursiveAuthority(
            cancellationToken: 'carrier',
            cancelled: (_) => false,
            clock: () => 0,
            deadline: 100,
            remainingSteps: 100,
            requiredSteps: 1,
            maxDepth: 4,
            maxCalls: 10,
          );
        },
        outcomeSink: (outcome) => outcomes.add(copy(outcome)),
      );
      for (var run = 1; run <= (fixture['runs']! as int); run += 1) {
        final beforeCalls = calls,
            beforeStarts = starts,
            beforeRequests = requests.length,
            beforeOutcomes = outcomes.length;
        final record = <String, Object?>{
          'backend': 'dart',
          'carrier': route.key,
          'id': row['id'],
          'run': run,
        };
        final input = fixture['input']! as String;
        try {
          record['returned_ast'] = route.value(input, seed);
          if (outcomes.length != beforeOutcomes + 1)
            throw StateError('successful invocation must publish one outcome');
          record['result'] = outcomes.last;
        } on StagedAstEnrichmentException catch (error) {
          if (outcomes.length != beforeOutcomes)
            throw StateError('failed invocation published partial outcome');
          record['error_record'] = error.toJson();
        } on RuntimeInterpreterException catch (error) {
          if (outcomes.length != beforeOutcomes)
            throw StateError('failed invocation published partial outcome');
          record['error_envelope'] = error.toJson();
        } on GeneratedSourceException catch (error) {
          if (outcomes.length != beforeOutcomes)
            throw StateError('failed invocation published partial outcome');
          record['error_envelope'] = error.toJson();
        }
        record.addAll({
          'callbacks': calls - beforeCalls,
          'authority_starts': starts - beforeStarts,
          'requests': requests.sublist(beforeRequests),
          'input_unchanged': input == fixture['input'],
        });
        records.add(record);
      }
    }
  }
  return records;
}
