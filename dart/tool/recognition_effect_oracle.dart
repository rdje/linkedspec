// Authored recognition-effect intake. Default mode checks the normative result;
// --intake reports outstanding product gaps without calling unsafe source cases.
import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_dart/src/runtime/recognition_transaction.dart';
import 'package:linkedspec_dart/src/runtime/source_location.dart';

typedef EffectObject = Map<String, Object?>;

EffectObject effectObject(Object? value) =>
    (value! as Map).cast<String, Object?>();
List<EffectObject> effectRows(Object? value) =>
    (value! as List).map(effectObject).toList(growable: false);

EffectObject loadEffectExpectations(Directory repository) => effectObject(
  jsonDecode(
    File(
      '${repository.path}/dart/test/fixtures/recognition_effect_expectations.json',
    ).readAsStringSync(),
  ),
);

List<EffectObject> effectCases(EffectObject contract) => [
  ...effectRows(contract['cases']),
  for (final entry in effectObject(contract['carriers']).entries)
    <String, Object?>{
      'id': 'carrier_${entry.key}',
      'carrier': entry.key,
      'body':
          effectObject(entry.value)['negative'] ?? 'set(seen,1); return(false)',
      'effect': 'binding_write',
      'expect': 'reject',
    },
];

String effectProgram(
  EffectObject row,
  EffectObject contract, {
  bool pureChild = false,
}) {
  final entry = row['entry'] as String? ?? 'Child';
  final setup = row['setup'] as String? ?? '';
  final invoke = row['ordinary'] == true
      ? 'matched=call($entry); return([matched,seen])'
      : row['terminal'] == 'commit'
      ? 'tx=recognition_checkpoint(); matched=recognize_once(tx,call($entry)); payload=recognition_commit(tx); return(payload)'
      : 'tx=recognition_checkpoint(); matched=recognize_once(tx,call($entry)); recognition_rollback(tx); return([matched,seen])';
  final top =
      row['custom_top'] as String? ??
      'Top:: I { seen=0; items=[]; tree={"a":"A"}; $setup $invoke }\n';
  final carrier = effectObject(
    effectObject(contract['carriers'])[row['carrier'] ?? 'E'],
  );
  final body = pureChild
      ? 'return(false)'
      : row['body'] as String? ?? 'return(false)';
  final rules =
      row['rules'] as String? ??
      (carrier['template']! as String).replaceAll('{{body}}', body);
  return '${row['prefix'] ?? ''}$top$rules\nLeaf:AND\n /x/\n${row['extras'] ?? ''}';
}

CompiledSpec compileEffectProgram(String source) =>
    compileSpec(parseSpecWithStagedUserFunctionDefinitions(source));

/// Gate the authored traversal declaration against the actual concrete expression
/// family and its expression-bearing fields, not a generated source snapshot.
List<String> expressionBoundaryIssues(String source, EffectObject contract) {
  final classes = <String, ({String? parent, String body})>{};
  for (final match in RegExp(
    r'^(?:(?:final|sealed|abstract|base)\s+)*class\s+(\w+)(?:\s+extends\s+(\w+))?[^\{]*\{(.*?)^\}',
    multiLine: true,
    dotAll: true,
  ).allMatches(source)) {
    classes[match[1]!] = (parent: match[2], body: match[3]!);
  }
  bool derives(String name, String parent) {
    final seen = <String>{};
    String? current = name;
    while (current != null && seen.add(current)) {
      if (current == parent) return true;
      current = classes[current]?.parent;
    }
    return false;
  }

  final fields = <String, Map<String, Set<String>>>{};
  for (final entry in classes.entries) {
    fields[entry.key] = {
      for (final field in RegExp(
        r'final\s+([\w<>,?\s]+?)\s+(\w+)\s*;',
      ).allMatches(entry.value.body))
        field[2]!: RegExp(
          r'\w+',
        ).allMatches(field[1]!).map((m) => m[0]!).toSet(),
    };
  }
  // Inherited operands belong to each expression boundary too.
  final directFields = Map<String, Map<String, Set<String>>>.of(fields);
  for (final name in classes.keys) {
    final inherited = <String, Set<String>>{};
    final seen = <String>{};
    String? current = name;
    while (current != null && seen.add(current)) {
      for (final field in directFields[current]!.entries) {
        inherited.putIfAbsent(field.key, () => field.value);
      }
      current = classes[current]?.parent;
    }
    fields[name] = inherited;
  }
  final expressions = classes.keys
      .where((name) => name != 'ActionExpr' && derives(name, 'ActionExpr'))
      .toSet();
  final declared = effectObject(contract['expression_boundaries']);
  final containers = effectObject(contract['container_boundaries']);
  final issues = <String>[
    for (final name in expressions.difference(declared.keys.toSet()))
      'undeclared expression $name',
    for (final name in declared.keys.toSet().difference(expressions))
      'stale expression $name',
  ];
  final bearing = <String>{
    ...expressions,
    'ActionExpr',
    'ActionBlock',
    'ActionStatement',
    'ActionArgument',
    'ActionAccessSegment',
  };
  var changed = true;
  while (changed) {
    changed = false;
    for (final entry in fields.entries) {
      if (entry.value.values.any((types) => types.any(bearing.contains))) {
        changed = bearing.add(entry.key) || changed;
      }
    }
  }
  final all = <String, Object?>{...declared, ...containers};
  for (final entry in all.entries) {
    final row = effectObject(entry.value);
    final actual = fields[entry.key];
    if (actual == null) {
      issues.add('stale container ${entry.key}');
      continue;
    }
    final children = (row['children']! as List)
        .cast<String>()
        .map((path) => path.split('.').first)
        .toSet();
    final opaque = (row['opaque'] as List? ?? const []).cast<String>().toSet();
    final projections = (row['projections'] as List? ?? const [])
        .cast<String>()
        .toSet();
    final covered = {...children, ...opaque, ...projections};
    for (final field in actual.entries) {
      if (field.value.any(bearing.contains) && !covered.contains(field.key)) {
        issues.add('unvisited operand ${entry.key}.${field.key}');
      }
      if (children.contains(field.key)) {
        for (final type in field.value.where(bearing.contains)) {
          if (classes.containsKey(type) &&
              !all.containsKey(type) &&
              type != 'ActionExpr') {
            issues.add(
              'undeclared container $type via ${entry.key}.${field.key}',
            );
          }
        }
      }
    }
    for (final missing in covered.difference(actual.keys.toSet())) {
      issues.add('stale operand ${entry.key}.$missing');
    }
  }
  for (final base in ['ActionArgument', 'ActionAccessSegment']) {
    for (final name in classes.keys.where((name) => derives(name, base))) {
      if (!all.containsKey(name)) issues.add('undeclared $base subtype $name');
    }
  }
  return issues..sort();
}

EffectObject effectError(Object error) {
  if (error is RecognitionTransactionException) return error.toJson();
  final text = '$error';
  final match = RegExp(
    r'(recognition_effect_forbidden|recognition_unknown_effect)(?::([a-z_]+))?',
  ).firstMatch(text);
  return {'code': match?[1], 'effect': match?[2], 'message': text};
}

RecognitionTransactionAuthority effectAuthority() =>
    RecognitionTransactionAuthority(
      sourceAuthority: SourceAuthority(sources: {'input': 'x'}),
      sourceIdentity: 'input',
    );

EffectObject observeEffectCase(EffectObject row, EffectObject contract) {
  final mode = row['mode'] as String? ?? 'source';
  var phase = mode == 'authority' ? 'authority' : 'compile';
  final output = <Object?>[];
  try {
    if (mode == 'authority') {
      effectAuthority().classifyEffects({
        'entry': 'Child',
        'rules': {
          'Child': {
            'base': [row['effect']],
            'calls': <String>[],
          },
        },
      });
      return {'phase': phase, 'accepted': true};
    }
    var compiled = compileEffectProgram(
      effectProgram(row, contract, pureChild: mode != 'source'),
    );
    if (mode == 'source' && row['expect'] == 'reject') {
      // A missing compile rejection is a gap. Never execute output, exit, raw,
      // unbounded, registry or other unsafe source merely to demonstrate it.
      return {'phase': phase, 'accepted': true};
    }
    if (mode == 'source' && row['execute'] == false)
      return {'phase': phase, 'accepted': true};
    CompiledRule? replacement;
    Map<String, CompiledRule>? mutableRules;
    if (mode != 'source') {
      final old = compiled.rule('Child')!;
      final payload = old.lifecycleActionPayloads.single;
      replacement = CompiledRule(
        label: old.label,
        header: old.header,
        modeMetadata: old.modeMetadata,
        regexPatterns: old.regexPatterns,
        regexSlots: old.regexSlots,
        captureGaps: old.captureGaps,
        dependencyRefs: old.dependencyRefs,
        actionEdges: old.actionEdges,
        blindEdges: old.blindEdges,
        lifecycleActionPayloads: [
          CompiledActionPayload(
            role: payload.role,
            line: payload.line,
            source: payload.source,
            code: payload.code,
            lifecycle: payload.lifecycle,
            contracts: payload.contracts,
            actionAst: parseActionBlock(row['body']! as String),
          ),
        ],
        plainActionPayloads: old.plainActionPayloads,
        bodyElements: old.bodyElements,
      );
      mutableRules = Map<String, CompiledRule>.of(compiled.rulesByLabel);
      compiled = CompiledSpec(
        definitionOrder: compiled.definitionOrder,
        compiledRuleOrder: compiled.compiledRuleOrder,
        rulesByLabel: mutableRules,
        redefinedRuleLabels: compiled.redefinedRuleLabels,
        functionRegistry: compiled.functionRegistry,
        dependencyRegexState: compiled.dependencyRegexState,
      );
      if (mode != 'post_engine_mutation') mutableRules['Child'] = replacement;
    }
    phase = 'engine';
    final engine = LinkedSpecRuntimeEngine(compiled);
    if (mode == 'post_engine_mutation') mutableRules!['Child'] = replacement!;
    phase = mode == 'source' ? 'execute' : 'execute_admission';
    final result = engine.execute(
      'x',
      diagnosticOutputSink: (event) {
        output.add(event.toJson());
      },
    );
    return {
      'phase': phase,
      'accepted': true,
      'value': result.value,
      'result_output': result.output,
      'output': output,
    };
  } on Object catch (error) {
    return {
      'phase': phase,
      'accepted': false,
      'error': effectError(error),
      'output': output,
    };
  }
}

bool effectObservationConforms(EffectObject row, EffectObject observation) {
  final output = observation['output'] as List? ?? const [];
  if (output.isNotEmpty) return false;
  // RuntimeParseResult.output is the result projection, not the print/say sink.
  if (observation.containsKey('value') &&
      jsonEncode(observation['result_output']) !=
          jsonEncode([observation['value']]))
    return false;
  if (row['expect'] == 'accept') {
    if (observation['accepted'] != true) return false;
    return !row.containsKey('value') ||
        jsonEncode(observation['value']) == jsonEncode(row['value']);
  }
  if (observation['accepted'] == true) {
    // A defensive detached engine may retain its already admitted pure graph.
    // It must execute that exact pure control and emit no forbidden output.
    return row['mode'] == 'post_engine_mutation' &&
        jsonEncode(observation['value']) == '[true,0]';
  }
  final error = effectObject(observation['error']);
  final expectedCode = row['effect'] == 'unknown_or_raw'
      ? 'recognition_unknown_effect'
      : 'recognition_effect_forbidden';
  final phase = observation['phase'];
  final phaseMatches = row['mode'] == 'authority'
      ? phase == 'authority'
      : row['mode'] == 'compiled_payload' ||
            row['mode'] == 'post_engine_mutation'
      ? phase == 'engine' || phase == 'execute_admission'
      : phase == 'compile';
  return phaseMatches &&
      error['code'] == expectedCode &&
      error['effect'] == row['effect'];
}

void main(List<String> arguments) {
  final repository = Directory.fromUri(Platform.script.resolve('../../'));
  final contract = loadEffectExpectations(repository);
  final cases = effectCases(contract);
  if (arguments.length == 1 && arguments.single == '--programs') {
    print(
      jsonEncode([
        for (final row in cases.where((row) => row['mode'] == null))
          {...row, 'source': effectProgram(row, contract)},
      ]),
    );
    return;
  }
  if (arguments.any((argument) => argument != '--intake')) {
    stderr.writeln(
      'usage: recognition_effect_oracle.dart [--intake|--programs]',
    );
    exitCode = 2;
    return;
  }
  final source = File(
    '${repository.path}/dart/lib/src/action/action_ast.dart',
  ).readAsStringSync();
  final issues = expressionBoundaryIssues(source, contract);
  if (issues.isNotEmpty) {
    stderr.writeln(issues.join('\n'));
    exitCode = 1;
    return;
  }
  var gaps = 0;
  for (final row in cases) {
    final observation = observeEffectCase(row, contract);
    final conforms = effectObservationConforms(row, observation);
    if (!conforms) gaps++;
    print(jsonEncode({'id': row['id'], 'conforms': conforms, ...observation}));
  }
  print(
    'recognition-effect oracle: ${cases.length - gaps}/${cases.length} conform; $gaps gaps${arguments.contains('--intake') ? '; INTAKE ONLY' : ''}',
  );
  if (gaps != 0 && !arguments.contains('--intake')) exitCode = 1;
}
