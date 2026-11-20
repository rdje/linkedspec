import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_dart/src/action/recognition_effects.dart';
import 'package:linkedspec_dart/src/runtime/recognition_transaction.dart';
import 'package:test/test.dart';

import '../tool/recognition_effect_oracle.dart';

const _identity = 'recognition-effects/carriers.spec';

String _program(String body, {String? top}) =>
    '''
Top:: I { ${top ?? 'seen=0; items=[" A "]; tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); payload=recognition_commit(tx); return(payload)'} }
Child:AND
 /x/
 E { $body }
''';

String _retvProgram(bool commit) =>
    '''
Top:: I { call(Seed); tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); ${commit ? 'payload=recognition_commit(tx); return([payload,retv])' : 'recognition_rollback(tx); return(retv)'} }
Seed: I { return("prior") }
Child:AND
 /x/
 E { return(call(Payload)) }
Payload: I { return("child") }
''';

SpecFile _reconstruct(String source) => SpecFile.fromJson(
  effectObject(
    jsonDecode(
      jsonEncode(parseSpecWithStagedUserFunctionDefinitions(source).toJson()),
    ),
  ),
);

CompiledSpec _withRules(CompiledSpec old, Map<String, CompiledRule> rules) =>
    CompiledSpec(
      definitionOrder: old.definitionOrder,
      compiledRuleOrder: old.compiledRuleOrder,
      rulesByLabel: rules,
      redefinedRuleLabels: old.redefinedRuleLabels,
      functionRegistry: old.functionRegistry,
      dependencyRegexState: old.dependencyRegexState,
    );

// Keep all descriptive fields unless the particular carrier's authored input is
// replaced. This distinguishes execution AST admission from source reloading.
CompiledRule _replace(
  CompiledRule old, {
  ActionBlock? action,
  List<BodyElement>? sourceBody,
}) => CompiledRule(
  label: old.label,
  header: old.header,
  modeMetadata: old.modeMetadata,
  regexPatterns: old.regexPatterns,
  regexSlots: old.regexSlots,
  captureGaps: old.captureGaps,
  dependencyRefs: old.dependencyRefs,
  actionEdges: old.actionEdges,
  blindEdges: old.blindEdges,
  lifecycleActionPayloads: action == null
      ? old.lifecycleActionPayloads
      : [
          for (final payload in old.lifecycleActionPayloads)
            CompiledActionPayload(
              role: payload.role,
              line: payload.line,
              source: payload.source,
              code: payload.code,
              lifecycle: payload.lifecycle,
              contracts: payload.contracts,
              actionAst: action,
            ),
        ],
  plainActionPayloads: old.plainActionPayloads,
  bodyElements: sourceBody ?? old.bodyElements,
);

Object? _generated(
  CompiledSpec compiled, {
  List<GeneratedPlanRow>? plan,
  RuntimeDiagnosticOutputSink? output,
  RuntimeSemanticObservationSink? observations,
}) => executeGeneratedParserV2(
  compiled,
  plan ?? buildGeneratedRulePlan(compiled),
  'x',
  _identity,
  diagnosticOutputSink: output,
  semanticObservationSink: observations,
);

Matcher _compileRejection(String effect) => throwsA(
  isA<CompiledSpecException>().having(
    (error) => error.message,
    'effect diagnostic',
    contains(
      '${effect == 'unknown_or_raw' ? 'recognition_unknown_effect' : 'recognition_effect_forbidden'}:$effect',
    ),
  ),
);

Matcher _generatedRejection() => throwsA(
  isA<GeneratedSourceException>()
      .having(
        (error) => error.code,
        'wrapper code',
        GeneratedSourceCode.generatedExecutionFailed,
      )
      .having((error) => error.sourceIdentity, 'source identity', _identity)
      .having(
        (error) => error.detail,
        'recognition diagnostic',
        contains('recognition_effect_forbidden'),
      ),
);

void main() {
  final contract = loadEffectExpectations(Directory.current.parent.absolute);
  final sourceNegatives = effectCases(contract).where(
    (row) => const {
      'ordinary_call',
      'action_edge',
      'blind_edge',
      'structural_cycle_forbidden',
      'function_call',
      'active_owner_write',
      'owner_write_before_attempt',
      'unknown_call',
    }.contains(row['id']),
  );
  for (final row in sourceNegatives) {
    test('reconstructed ${row['id']} rejects its executable effect', () {
      final source = effectProgram(row, contract);
      expect(
        () => compileSpec(_reconstruct(source)),
        _compileRejection(row['effect']! as String),
      );
    });
  }

  final positives = <String, ({String source, Object? expected})>{
    'false_payload': (source: _program('return(false)'), expected: false),
    'detached_value': (
      source: _program('return({ trim_each(items) })'),
      expected: ['A'],
    ),
    'inert_body': (
      source: _program('return(is_defined({|| print("NEVER"); missing() }))'),
      expected: true,
    ),
    'rollback_retv': (source: _retvProgram(false), expected: 'prior'),
    'commit_retv': (source: _retvProgram(true), expected: ['child', 'prior']),
    'post_terminal_write': (
      source: _program(
        'return(false)',
        top:
            'seen=0; tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx); set(seen,7); return([matched,seen])',
      ),
      expected: [true, 7],
    ),
  };
  for (final entry in positives.entries) {
    test('native reconstructed and generated ${entry.key} agree', () {
      final native = compileEffectProgram(entry.value.source);
      final restored = compileSpec(_reconstruct(entry.value.source));
      for (final compiled in [native, restored]) {
        final output = <String>[];
        expect(
          LinkedSpecRuntimeEngine(compiled)
              .execute(
                'x',
                diagnosticOutputSink: (event) => output.add(event.message),
              )
              .value,
          entry.value.expected,
        );
        expect(
          _generated(compiled, output: (event) => output.add(event.message)),
          entry.value.expected,
        );
        expect(output, isEmpty);
      }
    });
  }

  test(
    'reconstructed statement mutation rejects while final value stays pure',
    () {
      expect(
        () => compileSpec(
          _reconstruct(_program('trim_each(items); return(false)')),
        ),
        _compileRejection('aggregate_write'),
      );
      expect(
        () => compileSpec(
          _reconstruct(_program('return({ trim_each(items); 0 })')),
        ),
        _compileRejection('aggregate_write'),
      );
    },
  );

  test('actual structural graph drives native and saved-plan admission', () {
    for (final edge in ['->', '=>']) {
      final pure = compileEffectProgram('''
Top:: I { tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx); return(matched) }
Child:AND
 /x/ $edge Leaf { return(false) }
Leaf:AND
 /x/
 E { return(false) }
''');
      final rules = Map<String, CompiledRule>.of(pure.rulesByLabel);
      final compiled = _withRules(pure, rules);
      final plan = buildGeneratedRulePlan(compiled);
      expect(_generated(compiled, plan: plan), true);
      rules['Leaf'] = _replace(
        rules['Leaf']!,
        action: parseActionBlock('set(seen,1); return(false)'),
      );
      final graph = <String, Object?>{};
      for (final rule in rules.values) {
        final effects = RecognitionActionEffects();
        for (final payload in rule.actionPayloads) {
          effects.visitBlock(payload.actionAst, compiled.functionRegistry);
        }
        effects.calls.addAll([
          for (final action in rule.actionEdges)
            for (final target in action.targets) target.label,
          for (final blind in rule.blindEdges) blind.target.label,
        ]);
        graph[rule.label] = effects.toGraphRow();
      }
      final child = effectObject(graph['Child']);
      expect(child['calls'], contains('Leaf'));
      final disconnected = <String, Object?>{
        ...graph,
        'Child': {...child, 'calls': <String>[]},
      };
      expect(
        () => validateRecognitionEffectGraph({
          'entry': 'Child',
          'rules': disconnected,
        }),
        returnsNormally,
        reason: 'dropping the real structural edge hides the forbidden leaf',
      );
      expect(
        () =>
            validateRecognitionEffectGraph({'entry': 'Child', 'rules': graph}),
        throwsA(
          isA<RecognitionTransactionException>().having(
            (error) => error.toJson()['effect'],
            'transitive effect',
            'binding_write',
          ),
        ),
      );
      final events = <Object?>[];
      expect(
        () => LinkedSpecRuntimeEngine(compiled).execute(
          'x',
          diagnosticOutputSink: events.add,
          semanticObservationSink: events.add,
        ),
        throwsA(isA<RecognitionTransactionException>()),
      );
      expect(
        () => _generated(
          compiled,
          plan: plan,
          output: events.add,
          observations: events.add,
        ),
        _generatedRejection(),
      );
      expect(
        events,
        isEmpty,
        reason: 'admission precedes matcher and output work',
      );
    }
  });

  test('generated live guard checks a graph changed after admission', () {
    final pure = compileEffectProgram(
      _program(
        'return(false)',
        top:
            'print("prepare"); seen=0; tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx); return(matched)',
      ),
    );
    final rules = Map<String, CompiledRule>.of(pure.rulesByLabel);
    final compiled = _withRules(pure, rules);
    final plan = buildGeneratedRulePlan(compiled);
    final output = <String>[];
    expect(
      () => _generated(
        compiled,
        plan: plan,
        output: (event) {
          output.add(event.message);
          rules['Child'] = _replace(
            rules['Child']!,
            action: parseActionBlock('print("NEVER"); return(false)'),
          );
        },
      ),
      _generatedRejection(),
    );
    expect(output, ['prepare']);
  });

  test(
    'fresh emitted modules preserve values and reject reloaded forbidden source',
    () async {
      final repository = Directory.current.parent.absolute;
      final scratchRoot = Directory(
        '${repository.path}/.linkedspec-data/recognition-effect-carriers',
      )..createSync(recursive: true);
      final scratch = scratchRoot.createTempSync('probe-');
      try {
        Directory('${scratch.path}/lib').createSync();
        Directory('${scratch.path}/bin').createSync();
        File('${scratch.path}/pubspec.yaml').writeAsStringSync('''
name: linkedspec_effect_carrier_probe
publish_to: none
environment:
  sdk: ">=3.9.0 <4.0.0"
dependencies:
  linkedspec_dart:
    path: ${jsonEncode(Directory.current.absolute.path)}
''');
        final imports = StringBuffer();
        final checks = StringBuffer();
        void module(String name, CompiledSpec compiled, String check) {
          imports.writeln(
            "import 'package:linkedspec_effect_carrier_probe/$name.dart' as $name;",
          );
          File('${scratch.path}/lib/$name.dart').writeAsStringSync(
            emitDartSourceV2(compiled, 'recognition-effects/$name.spec'),
          );
          checks.writeln(check);
        }

        for (final entry in positives.entries) {
          module(
            entry.key,
            compileSpec(_reconstruct(entry.value.source)),
            "check('${entry.key}', () => ${entry.key}.execute('x', diagnosticOutputSink: output), ${jsonEncode(jsonEncode(entry.value.expected))});",
          );
        }
        for (final (name, body, effect) in [
          ('binding', 'set(seen,1); return(false)', 'binding_write'),
          ('statement', 'trim_each(items); return(false)', 'aggregate_write'),
          ('output', 'print("NEVER"); return(false)', 'output'),
        ]) {
          final pure = compileEffectProgram(_program('return(false)'));
          final rules = Map<String, CompiledRule>.of(pure.rulesByLabel);
          rules['Child'] = _replace(
            rules['Child']!,
            sourceBody: _reconstruct(_program(body)).findRule('Child')!.body,
          );
          module(
            'reject_$name',
            _withRules(pure, rules),
            "reject('$effect', () => reject_$name.execute('x', diagnosticOutputSink: output));",
          );
        }
        final pure = compileEffectProgram(_program('return(false)'));
        final rules = Map<String, CompiledRule>.of(pure.rulesByLabel);
        rules['Child'] = _replace(
          rules['Child']!,
          action: parseActionBlock('print("NEVER"); return(false)'),
        );
        // This emitter serializes source elements, not the replaced executable AST.
        // A detached pure result is valid; borrowed authorization is not.
        module(
          'detached',
          _withRules(pure, rules),
          "check('detached', () => detached.execute('x', diagnosticOutputSink: output), 'false');",
        );
        File('${scratch.path}/bin/main.dart').writeAsStringSync('''
import 'dart:convert';
import 'package:linkedspec_dart/linkedspec_dart.dart';
$imports
void output(RuntimeDiagnosticOutputEvent event) => throw StateError('unexpected output: \${event.message}');
void check(String name, Object? Function() run, String expected) {
  final actual = jsonEncode(run());
  if (actual != expected) throw StateError('\$name: \$actual != \$expected');
  print('PASS \$name');
}
void reject(String effect, Object? Function() run) {
  try { run(); } on GeneratedSourceException catch (error) {
    if (error.code != GeneratedSourceCode.generatedSourceCompileFailed ||
        error.stage != GeneratedSourceStage.compileOrLoadGeneratedSource ||
        !(error.detail ?? '').contains('recognition_effect_forbidden:\$effect')) {
      rethrow;
    }
    print('PASS reject_\$effect');
    return;
  }
  throw StateError('forbidden source accepted: \$effect');
}
void main() {
$checks
}
''');
        final environment = <String, String>{
          ...Platform.environment,
          'PUB_CACHE': '${scratch.path}/pub-cache',
        };
        for (final args in [
          ['pub', 'get', '--offline'],
          ['analyze', '--fatal-infos', '--fatal-warnings'],
        ]) {
          await _process(scratch, environment, args);
        }
        final result = await _process(scratch, environment, [
          'run',
          'bin/main.dart',
        ]);
        expect((result.stdout as String).trim().split('\n'), [
          for (final name in positives.keys) 'PASS $name',
          'PASS reject_binding_write',
          'PASS reject_aggregate_write',
          'PASS reject_output',
          'PASS detached',
        ]);
        expect(result.stderr, isEmpty);
      } finally {
        scratch.deleteSync(recursive: true);
      }
    },
  );
}

Future<ProcessResult> _process(
  Directory root,
  Map<String, String> environment,
  List<String> arguments,
) async {
  final result = await Process.run(
    Platform.resolvedExecutable,
    arguments,
    workingDirectory: root.path,
    environment: environment,
  );
  expect(
    result.exitCode,
    0,
    reason: 'dart $arguments\n${result.stdout}\n${result.stderr}',
  );
  return result;
}
