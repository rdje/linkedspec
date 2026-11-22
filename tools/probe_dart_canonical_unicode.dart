// DART-STARTUP-READING.2.5.1: observe production routes; the neutral Python
// canonical_bytes owner independently judges the emitted values and bytes.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../dart/lib/linkedspec_dart.dart';
import '../dart/lib/src/cli/primary_cli.dart';
import '../dart/lib/src/mcp/mcp_server.dart' show McpServerTestHarness;

final cases = <String, Map<String, Object?>>{
  'ascii': {'z': 1, 'a': 2},
  'bmp': {'\uE000': 1, '\uD7FF': 2},
  'supplementary': {'\u{10001}': 2, '\u{10000}': 1},
  'cross': {'\uE000': 1, '\u{10000}': 2},
  'nested': {
    'outer': [
      {'\u{10000}': 2, '\uE000': 1},
      {'z': 3, 'a': 4},
    ],
  },
  'normalization': {'é': 'composed', 'e\u0301': 'decomposed'},
};

void emit(Map<String, Object?> row) => stdout.writeln(jsonEncode(row));

Map<String, Object?> frame() =>
    McpServerTestHarness.frame('query_call_request')!;

Map<String, Object?> withHandle(String handle, int id) {
  final request = frame()..['id'] = id;
  ((request['params'] as Map)['arguments'] as Map)['handle'] = handle;
  return request;
}

Map<String, Object?> injectedPayload(Map<String, Object?> value) {
  final payload =
      ((McpServerTestHarness.frame('semantic_ok_false_response')!['result']
                  as Map)['structuredContent']
              as Map)
          .cast<String, Object?>();
  ((payload['diagnostics'] as List).first as Map)['fields'] = {
    'reason': 'operation_combination',
    ...value,
  };
  if (!McpServerTestHarness.validateNamed('semanticQueryResponse', payload)) {
    throw StateError('probe injection is not a valid semantic response');
  }
  return payload;
}

Future<void> observeServer(
  SemanticIndex index,
  String name, {
  Map<String, Object?>? injection,
}) async {
  const authorization = [99, 97, 110, 111, 110, 105, 99, 97, 108];
  final route = injection == null ? 'native' : 'injected';
  McpServer create() => injection == null
      ? McpServer()
      : McpServerTestHarness.create(
          entropy: () => List<int>.filled(32, 7),
          nowMs: () => 0,
          queryIndex: (_, _) => injection,
        );

  final decodedServer = create();
  try {
    final handle = decodedServer.registerIndex(index, authorization);
    emit({
      'route': route + '_dispatch',
      'case': name,
      'response': decodedServer.dispatch(withHandle(handle, 71), authorization),
    });
  } finally {
    decodedServer.shutdown();
  }

  final wireServer = create();
  final output = _MemorySink();
  final log = _MemorySink();
  try {
    final handle = wireServer.registerIndex(index, authorization);
    final requests = [withHandle(handle, 71), withHandle(handle, 72)];
    final input = requests.map((request) => jsonEncode(request) + '\n').join();
    await wireServer.serveStdio(
      Stream<List<int>>.value(utf8.encode(input)),
      output.sink,
      authorization,
      log: log.sink,
    );
    emit({
      'route': route + '_wire',
      'case': name,
      'bytes': output.bytes,
      'log_bytes': log.bytes,
      'output_closed': output.closed,
      'log_closed': log.closed,
      'handles_after_eof': McpServerTestHarness.registeredHandles(wireServer),
    });
  } finally {
    wireServer.shutdown();
    await output.sink.close();
    await log.sink.close();
  }
}

Future<void> main(List<String> arguments) async {
  if (arguments.length != 1) {
    throw ArgumentError(
      'pass the ignored corpus fixture directory from repo root',
    );
  }
  final sourceBytes = File(
    'capability_conformance/semantic_introspection/graph.spec',
  ).readAsBytesSync();
  final index = SemanticIndex.fromUtf8(
    sourceBytes,
    options: const SemanticIndexOptions(
      logicalName: 'graph-é-e\u0301-\uE000-\u{10000}.spec',
      sourceDetailCeiling: SemanticSourceDetail.text,
    ),
  );
  for (final entry in cases.entries) {
    emit({
      'route': 'helper',
      'case': entry.key,
      'value': entry.value,
      'text': McpServerTestHarness.canonicalJson(entry.value),
    });
    final source = 'Top:: I { return(' + jsonEncode(entry.value) + ') }';
    final cli = runLinkedSpecDartPrimaryCli([
      '--inline-spec',
      source,
      '--input',
      'x',
    ]);
    emit({
      'route': 'primary_cli',
      'case': entry.key,
      'source': source,
      'exit_code': cli.exitCode,
      'stdout_bytes': cli.stdoutBytes,
      'stderr_bytes': cli.stderrBytes,
    });
    await observeServer(
      index,
      entry.key,
      injection: injectedPayload(entry.value),
    );
  }

  final request = ((frame()['params'] as Map)['arguments'] as Map)['request'];
  emit({
    'route': 'native_payload',
    'case': 'unicode_values',
    'source_utf8': sourceBytes,
    'logical_name': 'graph-é-e\u0301-\uE000-\u{10000}.spec',
    'payload': index.queryNeutral(request).toJson(),
  });
  await observeServer(index, 'unicode_values');

  // The deliberately different expected value reaches the normal diagnostic
  // formatter. Its mismatch is a probe setup, not product RED evidence.
  final corpus = executeCorpusFixtures(arguments.single);
  for (final result in corpus.results) {
    emit({
      'route': 'corpus_diagnostic',
      'case': result.name,
      'actual_value': result.actualValue,
      'actual_output': result.actualOutput,
      'failure': result.failure,
    });
  }
}

final class _MemorySink implements StreamConsumer<List<int>> {
  _MemorySink() {
    sink = IOSink(this);
  }

  late final IOSink sink;
  final _bytes = BytesBuilder(copy: false);
  bool closed = false;

  List<int> get bytes => _bytes.toBytes();

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      _bytes.add(chunk);
    }
  }

  @override
  Future<void> close() async {
    closed = true;
  }
}
