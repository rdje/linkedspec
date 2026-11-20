import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_dart/src/action/callable_contract.dart';
import 'package:linkedspec_dart/src/action/recognition_effects.dart';
import 'package:linkedspec_dart/src/runtime/recognition_transaction.dart';
import 'package:test/test.dart';

import '../tool/recognition_effect_oracle.dart';

CompiledSpec _compile(String source) => compileEffectProgram(source);

String _program(String body) =>
    '''
Top:: I { $body }
Child:AND
 /x/
 E { return(false) }
''';

String _interval(String middle) => _program('''
seen=0;
tx=recognition_checkpoint();
matched=recognize_once(tx,call(Child));
$middle
''');

CompiledSpec _withRules(CompiledSpec old, Map<String, CompiledRule> rules) =>
    CompiledSpec(
      definitionOrder: old.definitionOrder,
      compiledRuleOrder: old.compiledRuleOrder,
      rulesByLabel: rules,
      redefinedRuleLabels: old.redefinedRuleLabels,
      functionRegistry: old.functionRegistry,
      dependencyRegexState: old.dependencyRegexState,
    );

CompiledRule _withBody(CompiledRule old, ActionBlock body) {
  final payload = old.lifecycleActionPayloads.single;
  return CompiledRule(
    label: old.label,
    header: old.header,
    modeMetadata: old.modeMetadata,
    regexPatterns: old.regexPatterns,
    regexSlots: old.regexSlots,
    captureGaps: old.captureGaps,
    dependencyRefs: old.dependencyRefs,
    actionEdges: old.actionEdges,
    blindEdges: old.blindEdges,
    plainActionPayloads: old.plainActionPayloads,
    bodyElements: old.bodyElements,
    lifecycleActionPayloads: [
      CompiledActionPayload(
        role: payload.role,
        line: payload.line,
        source: payload.source,
        code: payload.code,
        contracts: payload.contracts,
        lifecycle: payload.lifecycle,
        actionAst: body,
      ),
    ],
  );
}

Matcher _transactionError(String code, {String? effect}) =>
    isA<RecognitionTransactionException>()
        .having((e) => e.toJson()['code'], 'code', code)
        .having((e) => e.toJson()['effect'], 'effect', effect);

void main() {
  test(
    'every current helper retains its neutral effect and unknowns fail closed',
    () {
      final neutral = effectObject(
        jsonDecode(
          File(
            '../capability_conformance/recognition_transaction_contract.json',
          ).readAsStringSync(),
        ),
      );
      final groups = effectObject(neutral['canonical_call_effect_rows']);
      final names = <String>{};
      for (final group in groups.entries) {
        for (final name in (group.value! as List).cast<String>()) {
          expect(recognitionHelperEffect(name), group.key, reason: name);
          names.add(name);
        }
      }
      const retired = {
        'capture_from_rule_start',
        'capture_len_from_rule_start',
        'capture_rest_length',
        'capture_slice_here',
        'capture_slice_length',
        'entry_named_map',
        'match_named_map',
      };
      expect(names, knownActionIrCallNames.difference(retired));
      for (final name in retired) {
        expect(recognitionHelperEffect(name), 'unknown_or_raw');
      }
      expect(recognitionHelperEffect('future_helper'), 'unknown_or_raw');
    },
  );

  final repository = Directory.current.parent.absolute;
  final contract = loadEffectExpectations(repository);
  for (final row in effectCases(contract)) {
    test('executable effect expectation ${row['id']}', () {
      final observed = observeEffectCase(row, contract);
      expect(
        effectObservationConforms(row, observed),
        isTrue,
        reason: '$observed',
      );
    });
  }

  test('attached and marker branches preserve the active state of each path', () {
    for (final middle in [
      'if(matched) { recognition_rollback(tx) } else { recognition_rollback(tx) }; set(seen,1); return(seen)',
      'if(matched); recognition_rollback(tx); else; recognition_rollback(tx); endif; set(seen,1); return(seen)',
      'switch(matched) { case(true) { recognition_rollback(tx) }; default { recognition_rollback(tx) } }; set(seen,1); return(seen)',
      'switch(matched) { case(true) { recognition_rollback(tx) }; default { recognition_rollback(tx) }; set(seen,1) }; return(seen)',
      'switch(matched); case(true); recognition_rollback(tx); endcase; default; recognition_rollback(tx); endcase; endswitch; set(seen,1); return(seen)',
    ]) {
      expect(
        LinkedSpecRuntimeEngine(_compile(_interval(middle))).execute('x').value,
        1,
        reason: middle,
      );
    }
    for (final middle in [
      'if(matched) { recognition_rollback(tx) } else { set(seen,1); recognition_rollback(tx) }; return(seen)',
      'if(matched); recognition_rollback(tx); else; set(seen,1); recognition_rollback(tx); endif; return(seen)',
      'switch(matched) { case(true) { recognition_rollback(tx) }; default { set(seen,1); recognition_rollback(tx) } }; return(seen)',
      'switch(matched); case(true); recognition_rollback(tx); endcase; default; set(seen,1); recognition_rollback(tx); endcase; endswitch; return(seen)',
    ]) {
      expect(
        () => _compile(_interval(middle)),
        throwsA(
          predicate(
            (error) =>
                '$error'.contains('recognition_effect_forbidden:binding_write'),
          ),
        ),
        reason: middle,
      );
    }
  });

  test(
    'a terminal in a later lifecycle permits its following ordinary work',
    () {
      final compiled = _compile('''
Top::AND
 /x/
 I { seen=0; tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)) }
 E { recognition_rollback(tx); set(seen,1); return(seen) }
Child:AND
 /x/
 E { return(false) }
''');
      expect(LinkedSpecRuntimeEngine(compiled).execute('x').value, 1);
      expect(
        () => _compile('''
Top::AND
 /x/
 I { seen=0; tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)) }
 E { set(seen,1); recognition_rollback(tx); return(seen) }
Child:AND
 /x/
 E { return(false) }
'''),
        throwsA(
          predicate(
            (error) =>
                '$error'.contains('recognition_effect_forbidden:binding_write'),
          ),
        ),
      );
    },
  );

  test('an operand must finish its transaction before an enclosing write', () {
    final complete = _program('''
seen={ tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx); 7 };
return(seen)
''');
    expect(LinkedSpecRuntimeEngine(_compile(complete)).execute('x').value, 7);
    for (final body in [
      '''
seen={ tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); 7 };
recognition_rollback(tx); return(seen)
''',
      '''
seen={ tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); return(7); recognition_rollback(tx) };
return(seen)
''',
      '''
seen=coalesce({ tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); 7 }, { recognition_rollback(tx); 0 });
return(seen)
''',
    ]) {
      expect(
        () => _compile(_program(body)),
        throwsA(
          predicate(
            (error) =>
                '$error'.contains('recognition_effect_forbidden:binding_write'),
          ),
        ),
      );
    }
  });

  test('static quoted rule calls close the same graph as bare calls', () {
    final row = <String, Object?>{
      'body': 'return(call("Leaf"))',
      'expect': 'accept',
    };
    final compiled = compileEffectProgram(effectProgram(row, contract));
    expect(LinkedSpecRuntimeEngine(compiled).execute('x').value, [true, 0]);
    final forbidden = effectProgram({
      'body': 'return(call("Writer"))',
      'extras': 'Writer:\n I { set(seen,1) }\n',
    }, contract);
    expect(
      () => _compile(forbidden),
      throwsA(
        predicate(
          (error) =>
              '$error'.contains('recognition_effect_forbidden:binding_write'),
        ),
      ),
    );
  });

  test(
    'statement transforms cannot hide array mutation behind a pure helper',
    () {
      String source(bool transaction) =>
          '''
Top:: I {
 items=[" A "];
 ${transaction ? 'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx)' : 'matched=call(Child)'};
 return(items)
}
Child:AND
 /x/
 E { trim_each(items); return(false) }
''';
      expect(
        LinkedSpecRuntimeEngine(_compile(source(false))).execute('x').value,
        ['A'],
      );
      expect(
        () => _compile(source(true)),
        throwsA(
          predicate(
            (error) => '$error'.contains(
              'recognition_effect_forbidden:aggregate_write',
            ),
          ),
        ),
      );
    },
  );

  test(
    'pure transformed values stay detached and scalar statement writes reject',
    () {
      final pure = _compile('''
Top:: I { items=[" A "]; text="aba"; tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); payload=recognition_commit(tx); return([payload,items,text]) }
Child:AND
 /x/
 E { return([trim_each(items),substr(text,1,1)]) }
''');
      expect(LinkedSpecRuntimeEngine(pure).execute('x').value, [
        [
          ['A'],
          'b',
        ],
        [' A '],
        'aba',
      ]);
      final blockValue = compileEffectProgram(
        effectProgram({
          'setup': 'items=[" A "];',
          'body': 'return({ trim_each(items) })',
          'terminal': 'commit',
        }, contract),
      );
      expect(LinkedSpecRuntimeEngine(blockValue).execute('x').value, ['A']);
      expect(
        () => compileEffectProgram(
          effectProgram({
            'setup': 'items=[" A "];',
            'body': 'return({ trim_each(items); 0 })',
            'terminal': 'commit',
          }, contract),
        ),
        throwsA(
          predicate(
            (error) => '$error'.contains(
              'recognition_effect_forbidden:aggregate_write',
            ),
          ),
        ),
      );
      final sourceBlock = parseActionBlock('trim_each(items); 0');
      final first = sourceBlock.statements.first;
      final forgedBlock = ActionBlock(
        source: sourceBlock.source,
        sourceSpan: sourceBlock.sourceSpan,
        statements: [
          ActionStatement(
            source: first.source,
            sourceSpan: first.sourceSpan,
            expr: first.expr,
            dropsValue: false,
          ),
          sourceBlock.statements.last,
        ],
      );
      final forgedValue = ActionBlockValueExpr(
        source: sourceBlock.source,
        sourceSpan: sourceBlock.sourceSpan,
        block: forgedBlock,
      );
      final rules = Map<String, CompiledRule>.of(pure.rulesByLabel);
      rules['Child'] = _withBody(
        rules['Child']!,
        ActionBlock(
          source: sourceBlock.source,
          sourceSpan: sourceBlock.sourceSpan,
          statements: [
            ActionStatement(
              source: sourceBlock.source,
              sourceSpan: sourceBlock.sourceSpan,
              expr: forgedValue,
              dropsValue: false,
            ),
          ],
        ),
      );
      expect(
        () => LinkedSpecRuntimeEngine(_withRules(pure, rules)).execute('x'),
        throwsA(
          _transactionError(
            'recognition_effect_forbidden',
            effect: 'aggregate_write',
          ),
        ),
      );
      String scalar(bool transaction) =>
          '''
Top:: I { text="aba"; ${transaction ? 'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx)' : 'call(Child)'}; return(text) }
Child:AND
 /x/
 E { substr(text,/a/,"x","g"); return(false) }
''';
      expect(
        LinkedSpecRuntimeEngine(_compile(scalar(false))).execute('x').value,
        'xbx',
      );
      expect(
        () => _compile(scalar(true)),
        throwsA(
          predicate(
            (error) =>
                '$error'.contains('recognition_effect_forbidden:binding_write'),
          ),
        ),
      );
    },
  );

  test(
    'recognized return values stay staged without publishing caller retv',
    () {
      for (final commit in [false, true]) {
        final compiled = _compile('''
Top:: I { call(Seed); tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); ${commit ? 'payload=recognition_commit(tx); return([payload,retv])' : 'recognition_rollback(tx); return(retv)'} }
Seed: I { return("prior") }
Child:AND
 /x/
 E { return(call(Payload)) }
Payload: I { return("child") }
''');
        expect(
          LinkedSpecRuntimeEngine(compiled).execute('x').value,
          commit ? ['child', 'prior'] : 'prior',
        );
      }
    },
  );

  test('intrinsic result bindings remain local in every payload phase', () {
    for (final phase in ['I', 'E']) {
      final compiled = _compile('''
Top:: I { token="token-before"; matched="matched-before"; payload="payload-before"; call(Child); return([token,matched,payload]) }
Child:AND
 /x/
 $phase { token=recognition_checkpoint(); matched=recognize_once(token,call(Leaf)); payload=recognition_commit(token); return(false) }
Leaf: I { return("payload-after") }
''');
      expect(LinkedSpecRuntimeEngine(compiled).execute('x').value, [
        'token-before',
        'matched-before',
        'payload-before',
      ], reason: phase);
    }
  });

  test('missing, repeated and post-terminal attempts never enter the child', () {
    for (final (body, code) in [
      (
        'matched=recognize_once(missing,call(Probe)); return(matched)',
        'recognition_token_expected',
      ),
      (
        'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); matched=recognize_once(tx,call(Probe)); recognition_rollback(tx); return(matched)',
        'recognition_attempt_count',
      ),
      (
        'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx); matched=recognize_once(tx,call(Probe)); return(matched)',
        'recognition_token_expected',
      ),
    ]) {
      final compiled = _compile(
        '${_program(body)}\nProbe: I { return(false) }\n',
      );
      final trace = LinkedSpecTraceEmitter(
        LinkedSpecTraceConfig.enabled(LinkedSpecTraceLevel.high),
        stdoutWriter: (_) {},
      );
      expect(
        () => LinkedSpecRuntimeEngine(compiled).execute('x', trace: trace),
        throwsA(_transactionError(code)),
      );
      expect(
        trace.events.where(
          (event) =>
              event.kind == LinkedSpecTraceEventKind.enter &&
              event.topic == 'dart_runtime:rule' &&
              event.details.startsWith('label=Probe '),
        ),
        isEmpty,
        reason: body,
      );
    }
    final trace = LinkedSpecTraceEmitter(
      LinkedSpecTraceConfig.enabled(LinkedSpecTraceLevel.high),
      stdoutWriter: (_) {},
    );
    LinkedSpecRuntimeEngine(
      _compile(
        '${_program('return(call(Probe))')}\nProbe: I { return(false) }\n',
      ),
    ).execute('x', trace: trace);
    expect(
      trace.events.where(
        (event) =>
            event.kind == LinkedSpecTraceEventKind.enter &&
            event.topic == 'dart_runtime:rule' &&
            event.details.startsWith('label=Probe '),
      ),
      hasLength(1),
      reason: 'the same observation sees ordinary child entry',
    );
  });

  test(
    'a mid-parse rewrite cannot authorize forbidden attempted child effects',
    () {
      final original = _compile(
        _program(
          'print("prepare"); tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); recognition_rollback(tx); return(matched)',
        ),
      );
      final rules = Map<String, CompiledRule>.of(original.rulesByLabel);
      final compiled = _withRules(original, rules);
      final outputs = <String>[];
      expect(
        () => LinkedSpecRuntimeEngine(compiled).execute(
          'x',
          diagnosticOutputSink: (event) {
            outputs.add(event.message);
            if (event.message == 'prepare') {
              rules['Child'] = _withBody(
                rules['Child']!,
                parseActionBlock('print("SHOULD_NOT_RUN"); return(false)'),
              );
            }
          },
        ),
        throwsA(
          _transactionError('recognition_effect_forbidden', effect: 'output'),
        ),
      );
      expect(outputs, ['prepare']);
    },
  );

  test(
    'a transaction opened by a changed operand cannot reach its pending write',
    () {
      final original = _compile(
        _program('print("prepare"); seen=0; return(seen)'),
      );
      final top = original.rule('Top')!;
      final old = top.lifecycleActionPayloads.single.actionAst;
      final statements = List<ActionStatement>.of(old.statements);
      final rules = Map<String, CompiledRule>.of(original.rulesByLabel);
      rules['Top'] = _withBody(
        top,
        ActionBlock(
          source: old.source,
          sourceSpan: old.sourceSpan,
          statements: statements,
        ),
      );
      final outputs = <String>[];
      expect(
        () => LinkedSpecRuntimeEngine(_withRules(original, rules)).execute(
          'x',
          diagnosticOutputSink: (event) {
            outputs.add(event.message);
            statements[2] = parseActionBlock(
              'seen={ tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); 7 }',
            ).statements.single;
          },
        ),
        throwsA(
          _transactionError(
            'recognition_effect_forbidden',
            effect: 'binding_write',
          ),
        ),
      );
      expect(outputs, ['prepare']);
    },
  );

  for (final (body, effect) in [
    ('set(seen,print("SHOULD_NOT_RUN"))', 'binding_write'),
    ('trim_each(items)', 'aggregate_write'),
    ('while(false) { return(false) }', 'exit_or_unbounded_control'),
    ('return("x".with() { return(value) })', 'dynamic_callable'),
  ]) {
    test('live owner backstop rejects $effect before its operation', () {
      final forms = effect == 'exit_or_unbounded_control'
          ? [body, 'return({ while(false) { return(false) }; 0 })']
          : [body];
      for (final form in forms) {
        final original = _compile(
          _interval('recognition_rollback(tx); return(seen)'),
        );
        final top = original.rule('Top')!;
        final old = top.lifecycleActionPayloads.single.actionAst;
        final statements = List<ActionStatement>.of(old.statements);
        final rules = Map<String, CompiledRule>.of(original.rulesByLabel);
        rules['Top'] = _withBody(
          top,
          ActionBlock(
            source: old.source,
            sourceSpan: old.sourceSpan,
            statements: statements,
          ),
        );
        final outputs = <String>[];
        var inserted = false;
        expect(
          () => LinkedSpecRuntimeEngine(_withRules(original, rules)).execute(
            'x',
            diagnosticOutputSink: (event) => outputs.add(event.message),
            semanticObservationSink: (event) {
              if (!inserted &&
                  event.eventKind ==
                      RuntimeSemanticObservationEventKind.regexSlotSelected &&
                  event.ruleLabel == 'Child') {
                inserted = true;
                final replacement = parseActionBlock(form);
                normalizeActionBlockFinalCodeblocks(
                  replacement,
                  original.functionRegistry,
                );
                statements.insert(3, replacement.statements.single);
              }
            },
          ),
          throwsA(
            _transactionError('recognition_effect_forbidden', effect: effect),
          ),
        );
        expect(
          inserted,
          isTrue,
          reason: 'the actual input graph was changed after admission',
        );
        expect(outputs, isEmpty);
      }
    });
  }
}
