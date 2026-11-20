import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_dart/src/runtime/recognition_transaction.dart';
import 'package:test/test.dart';

import '../tool/recognition_effect_oracle.dart';

void main() {
  final repository = Directory.current.parent.absolute;
  final contract = loadEffectExpectations(repository);
  final rows = effectCases(contract);
  final neutral = effectObject(
    jsonDecode(
      File(
        '${repository.path}/capability_conformance/recognition_transaction_contract.json',
      ).readAsStringSync(),
    ),
  );
  final model = effectObject(neutral['effect_model']);
  final allowed = (model['allowed']! as List).cast<String>().toSet();
  final rejected = (model['rejected']! as List).cast<String>().toSet();
  final source = File(
    '${repository.path}/dart/lib/src/action/action_ast.dart',
  ).readAsStringSync();

  test(
    'authored cases retain original controls and every exposed rejected family',
    () {
      expect(contract['format'], 'dart-recognition-effect-expectations-v1');
      expect(rows.map((row) => row['id']).toSet(), hasLength(rows.length));
      expect(
        rows.map((row) => row['id']),
        containsAll([
          'ordinary_call',
          'action_edge',
          'blind_edge',
          'pure_action_control',
          'write_rollback',
          'pure_rollback',
          'write_ordinary',
          'authority_binding_write',
        ]),
      );
      final unexposed =
          (effectObject(contract['graph_boundaries'])['unexposed_effects']!
                  as List)
              .cast<String>()
              .toSet();
      expect(unexposed.difference(rejected), isEmpty);
      final exposed = rows
          .where((row) => row['expect'] == 'reject')
          .map((row) => row['effect'])
          .toSet();
      expect(exposed, rejected.difference(unexposed));
      for (final row in rows) {
        expect(row['expect'], isIn(['accept', 'reject']));
        expect(
          row['mode'] ?? 'source',
          isIn([
            'source',
            'authority',
            'compiled_payload',
            'post_engine_mutation',
          ]),
        );
      }
      for (final entry in effectObject(
        contract['expression_boundaries'],
      ).entries) {
        final effect = effectObject(entry.value)['effect'];
        expect(
          effect,
          isIn([...allowed, ...rejected, 'callee']),
          reason: entry.key,
        );
        if (effect == 'callee')
          expect(entry.key, isIn(['ActionCallExpr', 'ActionFluentChainExpr']));
      }
    },
  );

  test(
    'expression declarations and evaluated operands cover the current source',
    () {
      expect(expressionBoundaryIssues(source, contract), isEmpty);
      final missing = effectObject(jsonDecode(jsonEncode(contract)));
      effectObject(missing['expression_boundaries']).remove('ActionCallExpr');
      expect(
        expressionBoundaryIssues(source, missing),
        contains('undeclared expression ActionCallExpr'),
      );
      final future =
          '$source\nfinal class FutureExpression extends ActionExpr {\n}\n';
      expect(
        expressionBoundaryIssues(future, contract),
        contains('undeclared expression FutureExpression'),
      );
      final newOperand = source.replaceFirst(
        'final class ActionCallExpr extends ActionExpr {',
        'final class ActionCallExpr extends ActionExpr {\n  final ActionExpr newOperand;',
      );
      expect(
        expressionBoundaryIssues(newOperand, contract),
        contains('unvisited operand ActionCallExpr.newOperand'),
      );
      final inherited = source.replaceFirst(
        'abstract base class ActionExpr extends ActionNode {',
        'abstract base class ActionExpr extends ActionNode {\n  final ActionExpr inheritedOperand;',
      );
      expect(
        inherited != source,
        isTrue,
        reason: 'the base-class mutation must actually apply',
      );
      expect(
        expressionBoundaryIssues(inherited, contract),
        contains('unvisited operand ActionCallExpr.inheritedOperand'),
      );
    },
  );

  test(
    'every carrier has a normal compiled pure witness with the declared ownership',
    () {
      final carriers = effectObject(contract['carriers']);
      final lifecycle = <String>{};
      final roles = <String>{};
      for (final entry in carriers.entries) {
        final expected = effectObject(entry.value);
        final row = <String, Object?>{
          'carrier': entry.key,
          'body': 'return(false)',
          'expect': 'accept',
        };
        final child = compileEffectProgram(
          effectProgram(row, contract),
        ).rule('Child')!;
        final payload = child.actionPayloads.single;
        expect(payload.role, expected['role'], reason: entry.key);
        expect(payload.lifecycle, expected['lifecycle'], reason: entry.key);
        roles.add(payload.role);
        if (payload.lifecycle != null) lifecycle.add(payload.lifecycle!);
        if (expected['target'] != null) {
          final targets = [
            ...child.actionEdges.expand(
              (edge) => edge.targets.map((target) => target.label),
            ),
            ...child.blindEdges.map((edge) => edge.target.label),
          ];
          expect(targets, contains(expected['target']), reason: entry.key);
        }
      }
      expect(
        lifecycle,
        (effectObject(contract['graph_boundaries'])['lifecycle_tags']! as List)
            .cast<String>()
            .toSet(),
      );
      expect(roles, containsAll(['action_edge', 'blind_edge', 'lifecycle']));
    },
  );

  test(
    'all source rows parse and any existing compile rejection is an effect diagnostic',
    () {
      for (final row in rows.where((row) => row['mode'] == null)) {
        final source = effectProgram(row, contract);
        final parsed = parseSpecWithStagedUserFunctionDefinitions(source);
        expect(
          parsed.rules,
          isNotEmpty,
          reason: '${row['id']} has a real parsed source',
        );
        try {
          compileSpec(parsed);
        } on Object catch (error) {
          expect(
            effectError(error)['code'],
            isIn([
              'recognition_effect_forbidden',
              'recognition_unknown_effect',
            ]),
            reason: '${row['id']}: $error',
          );
        }
      }
    },
  );

  test(
    'neutral authority independently rejects every forbidden atom and unknown graphs',
    () {
      for (final effect in {...allowed, ...rejected}) {
        final graph = <String, Object?>{
          'entry': 'A',
          'rules': {
            'A': {
              'base': [effect],
              'calls': <String>[],
            },
          },
        };
        if (allowed.contains(effect)) {
          expect(
            () => effectAuthority().classifyEffects(graph),
            returnsNormally,
          );
        } else {
          try {
            effectAuthority().classifyEffects(graph);
            fail('$effect was accepted');
          } on RecognitionTransactionException catch (error) {
            final data = error.toJson();
            expect(
              data['code'],
              effect == 'unknown_or_raw'
                  ? 'recognition_unknown_effect'
                  : 'recognition_effect_forbidden',
            );
            expect(data['effect'], effect);
            expect(data['rule'], 'A');
            expect(data['origin'], 'A:recognize_once');
          }
        }
      }
      for (final effect in ['pure_value', 'output']) {
        final graph = <String, Object?>{
          'entry': 'A',
          'rules': {
            'A': {
              'base': ['source_read'],
              'calls': ['B'],
            },
            'B': {
              'base': [effect],
              'calls': ['A'],
            },
          },
        };
        if (effect == 'pure_value') {
          expect(
            () => effectAuthority().classifyEffects(graph),
            returnsNormally,
          );
        } else {
          expect(
            () => effectAuthority().classifyEffects(graph),
            throwsA(isA<RecognitionTransactionException>()),
          );
        }
      }
      for (final graph in <EffectObject>[
        {
          'entry': 'A',
          'rules': {
            'A': {
              'base': ['future_effect'],
              'calls': <String>[],
            },
          },
        },
        {
          'entry': 'A',
          'rules': {
            'A': {
              'base': ['pure_value'],
              'calls': ['Missing'],
            },
          },
        },
      ]) {
        expect(
          () => effectAuthority().classifyEffects(graph),
          throwsA(isA<RecognitionTransactionException>()),
        );
      }
    },
  );

  test(
    'the oracle rejects output even when a detached engine retains the pure result',
    () {
      final row = rows.singleWhere(
        (row) => row['id'] == 'post_engine_mutation',
      );
      final pure = <String, Object?>{
        'phase': 'execute_admission',
        'accepted': true,
        'value': [true, 0],
        'result_output': [
          [true, 0],
        ],
        'output': <Object?>[],
      };
      expect(effectObservationConforms(row, pure), isTrue);
      expect(
        effectObservationConforms(row, {
          ...pure,
          'output': ['printed'],
        }),
        isFalse,
      );
      expect(
        effectObservationConforms(row, {
          ...pure,
          'result_output': ['extra'],
        }),
        isFalse,
      );
    },
  );

  test(
    'ordinary and pure controls remain healthy without asserting acceptance of any gap',
    () {
      // The strict standalone oracle owns ALL normative rows, including currently
      // missing rejections and the inert-observation false rejection. This focused
      // control selection is not recognition-effect admission.
      for (final id in [
        'pure_rollback',
        'pure_action_control',
        'write_ordinary',
        'function_call_ordinary',
        'pure_control',
        'pure_marks_boundary',
        'pure_falsey_commit',
        'inert_unknown_body',
        'unreachable_rule',
      ]) {
        final row = rows.singleWhere((row) => row['id'] == id);
        final observation = observeEffectCase(row, contract);
        expect(
          effectObservationConforms(row, observation),
          isTrue,
          reason: '$id: $observation',
        );
      }
    },
  );
}
