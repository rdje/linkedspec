// DART-STARTUP-READING.2.17.3: compile and independently load normal carriers.
import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';

import 'staged_diagnostic_carrier_dart_support.dart';

void main(List<String> args) {
  final fixture = object(jsonDecode(File(args[0]).readAsStringSync()));
  final carriers = <String, Map<String, Carrier>>{};
  final scratch = Directory(
    'dart/.dart_tool/diagnostic-carriers-$pid-${DateTime.now().microsecondsSinceEpoch}',
  )..createSync(recursive: true);
  try {
    for (final policy in ['keep_text', 'diagnostic_node', 'fail']) {
      final parsed = parseSpecWithStagedUserFunctionDefinitions(
        (fixture['spec_template']! as String).replaceAll(
          '@FAILURE_POLICY@',
          policy,
        ),
      );
      validateSpec(parsed);
      final compiled = compileSpec(parsed);
      final reconstructed = SpecFile.fromJson(copy(parsed.toJson()));
      validateSpec(reconstructed);
      final reconstructedCompiled = compileSpec(reconstructed);
      final plan = buildGeneratedRulePlan(compiled);
      final identity = 'staged-diagnostic-carriers/dart-$policy.spec';
      carriers[policy] = {
        'native': (input, seed) => LinkedSpecRuntimeEngine(
          compiled,
          stagedAstEnrichmentSeed: seed,
        ).parse(input).value,
        'normalized_reconstructed': (input, seed) => LinkedSpecRuntimeEngine(
          reconstructedCompiled,
          stagedAstEnrichmentSeed: seed,
        ).parse(input).value,
        'generated_plan': (input, seed) => executeGeneratedParserV2(
          compiled,
          plan,
          input,
          identity,
          stagedAstEnrichmentSeed: seed,
        ),
      };
      File('${scratch.path}/$policy.dart')
          .writeAsStringSync(emitDartSourceV2(compiled, identity));
    }
    final mainPath = '${scratch.path}/main.dart';
    File(mainPath).writeAsStringSync("""
import 'dart:convert';
import '../../../tools/staged_diagnostic_carrier_dart_support.dart';
import 'keep_text.dart' as keep;
import 'diagnostic_node.dart' as node;
import 'fail.dart' as fail;
void main(List<String> args) {
 final records = observeCarriers(args, {
  'keep_text': {'independently_loaded_emitted': (input, seed) => keep.execute(input, stagedAstEnrichmentSeed: seed)},
  'diagnostic_node': {'independently_loaded_emitted': (input, seed) => node.execute(input, stagedAstEnrichmentSeed: seed)},
  'fail': {'independently_loaded_emitted': (input, seed) => fail.execute(input, stagedAstEnrichmentSeed: seed)},
 });
 for (final record in records) { print(jsonEncode(record)); }
}
""");
    final analysis = Process.runSync(Platform.resolvedExecutable, [
      '--packages=dart/.dart_tool/package_config.json',
      'analyze',
      '--fatal-infos',
      '--fatal-warnings',
      scratch.path,
    ], environment: Platform.environment);
    if (analysis.exitCode != 0)
      throw StateError(
        'emitted analysis failed: ${analysis.stdout}\n${analysis.stderr}',
      );
    final records = observeCarriers(args, carriers);
    final child = Process.runSync(Platform.resolvedExecutable, [
      '--packages=dart/.dart_tool/package_config.json',
      mainPath,
      ...args,
    ], environment: Platform.environment);
    if (child.exitCode != 0)
      throw StateError('emitted execution failed: ${child.stderr}');
    records.addAll(
      (child.stdout as String)
          .trim()
          .split('\n')
          .map((line) => object(jsonDecode(line))),
    );
    const routes = [
      'native',
      'normalized_reconstructed',
      'generated_plan',
      'independently_loaded_emitted',
    ];
    final ids = [
      for (final row in fixture['cases']! as List) object(row)['id'],
    ];
    records.sort((a, b) {
      var comparison = ids.indexOf(a['id']).compareTo(ids.indexOf(b['id']));
      if (comparison == 0)
        comparison = routes
            .indexOf(a['carrier']! as String)
            .compareTo(routes.indexOf(b['carrier']! as String));
      if (comparison == 0)
        comparison = (a['run']! as int).compareTo(b['run']! as int);
      return comparison;
    });
    for (final record in records) {
      stdout.writeln(jsonEncode(record));
    }
  } finally {
    scratch.deleteSync(recursive: true);
  }
}
