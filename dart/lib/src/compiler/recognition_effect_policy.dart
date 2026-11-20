import '../action/action_ast.dart';
import '../action/action_contracts.dart';
import '../action/action_parser.dart';
import '../action/callable_contract.dart';
import '../action/attached_switch_body.dart';
import '../action/recognition_effects.dart';
import '../runtime/recognition_transaction.dart';
import 'compiled_spec.dart';

/// Validates the actual AST and edges, including caller-constructed compiled state.
void validateCompiledRecognitionEffects(CompiledSpec compiled) {
  final graph = _RecognitionGraph(compiled);
  for (final entry in graph.rules.entries) {
    graph.validateRoots(entry.key, entry.value);
    final rule = compiled.rulesByLabel[entry.key]!;
    final intervals = _OwnerIntervals(graph, entry.key);
    var states = <bool>{false};
    for (final payload in rule.lifecycleActionPayloads.where(
      (p) => p.lifecycle == 'I',
    )) {
      states = intervals.block(payload.actionAst, states);
    }
    final rest = rule.actionPayloads
        .where((p) => p.role != 'lifecycle' || p.lifecycle != 'I')
        .toList(growable: false);
    // Non-initial payloads can repeat and branch. Propagate the finite active /
    // terminal state to a fixed point without pretending to know matcher input.
    final reachable = <bool>{...states};
    var changed = true;
    while (changed) {
      changed = false;
      for (final payload in rest) {
        final next = intervals.block(payload.actionAst, reachable);
        for (final state in next) {
          changed = reachable.add(state) || changed;
        }
      }
    }
  }
  for (final function in compiled.functions) {
    final effects = graph.functions[recognitionFunctionKey(function.name)]!;
    final body = graph.functionBodies[function.name]!;
    graph.validateRoots(function.name, effects);
    _OwnerIntervals(
      graph,
      function.name,
    ).block(body, {false}, valueScope: true, finalExpressionYields: true);
  }
}

/// Fresh dispatch backstop: external callbacks may invalidate mutable input state
/// after admission, so a cached descriptor cannot authorize attempted child work.
void validateRecognitionRuleEffects(
  CompiledSpec compiled,
  String target, {
  required String owner,
}) => _RecognitionGraph(compiled).checkRule(target, owner);

final class _RecognitionGraph {
  _RecognitionGraph(this.compiled) {
    for (final entry in compiled.rulesByLabel.entries) {
      final rule = entry.value;
      final effects = RecognitionActionEffects();
      if (rule.label != entry.key) effects.base.add('unknown_or_raw');
      for (final payload in rule.actionPayloads) {
        effects.visitBlock(payload.actionAst, compiled.functionRegistry);
      }
      effects.calls.addAll([
        for (final edge in rule.actionEdges)
          for (final target in edge.targets) target.label,
        for (final edge in rule.blindEdges) edge.target.label,
      ]);
      rules[entry.key] = effects;
    }
    for (final function in compiled.functions) {
      final body = parseActionBlock(function.bodySource);
      normalizeActionBlockFinalCodeblocks(body, compiled.functionRegistry);
      functionBodies[function.name] = body;
      final effects = RecognitionActionEffects();
      effects.visitBlock(
        body,
        compiled.functionRegistry,
        valueScope: true,
        finalExpressionYields: true,
      );
      final key = recognitionFunctionKey(function.name);
      if (rules.containsKey(key)) {
        rules[key]!.base.add('unknown_or_raw');
        effects.base.add('unknown_or_raw');
      }
      functions[key] = effects;
    }
  }

  final CompiledSpec compiled;
  final Map<String, RecognitionActionEffects> rules = {};
  final Map<String, RecognitionActionEffects> functions = {};
  final Map<String, ActionBlock> functionBodies = {};

  void validateRoots(String owner, RecognitionActionEffects effects) {
    for (final observed in effects.observedRules) {
      if (!compiled.rulesByLabel.containsKey(observed)) {
        throw CompiledSpecException(
          'source_location_recursive_observation_operand '
          "missing static rule '$observed'",
        );
      }
    }
    for (final target in effects.attempts) {
      checkRule(target, owner);
    }
  }

  void checkRule(String target, String owner) {
    try {
      validateRecognitionEffectGraph({
        'entry': target,
        'rules': {
          for (final entry in rules.entries)
            entry.key: entry.value.toGraphRow(),
          for (final entry in functions.entries)
            entry.key: entry.value.toGraphRow(),
        },
      });
    } on RecognitionTransactionException catch (error) {
      final record = error.toJson();
      validateRecognitionEffects(
        [record['effect']! as String],
        rule: record['rule']! as String,
        origin: '$owner:recognize_once',
      );
      rethrow;
    }
  }
}

/// Two-state interpretation of the owner's interval, separate from the callee's
/// unconditional effect union. Intrinsic result bindings never become user writes.
final class _OwnerIntervals {
  _OwnerIntervals(this.graph, this.owner);

  final _RecognitionGraph graph;
  final String owner;

  final List<Set<bool>> _returns = [];

  Set<bool> block(
    ActionBlock value,
    Set<bool> states, {
    bool consumeReturns = false,
    bool valueScope = false,
    bool finalExpressionYields = false,
  }) => statements(
    value.statements,
    states,
    consumeReturns: consumeReturns,
    valueScope: valueScope,
    finalExpressionYields: finalExpressionYields,
  );

  Set<bool> statements(
    List<ActionStatement> values,
    Set<bool> incoming, {
    bool consumeReturns = false,
    bool valueScope = false,
    bool finalExpressionYields = false,
  }) {
    var states = <bool>{...incoming};
    final returned = <bool>{};
    _returns.add(returned);
    try {
      for (var index = 0; index < values.length; index++) {
        final expr = values[index].expr;
        final marker = _markerFlow(
          values,
          index,
          states,
          valueScope: valueScope,
        );
        if (marker != null) {
          states = marker.states;
          index = marker.end;
          continue;
        }
        if (expr is ActionControlIfExpr &&
            expr.branchRole == 'if' &&
            expr.body != null) {
          var remaining = expression(expr.condition, states);
          final branches = <bool>{
            ...block(expr.body!, remaining, valueScope: valueScope),
          };
          var complete = false;
          while (index + 1 < values.length) {
            final next = values[index + 1].expr;
            if (next is ActionControlIfExpr &&
                next.branchRole == 'elseif' &&
                next.body != null) {
              index++;
              remaining = expression(next.condition, remaining);
              branches.addAll(
                block(next.body!, remaining, valueScope: valueScope),
              );
            } else if (next is ActionControlElseExpr && next.body != null) {
              index++;
              branches.addAll(
                block(next.body!, remaining, valueScope: valueScope),
              );
              complete = true;
              break;
            } else {
              break;
            }
          }
          if (!complete) branches.addAll(remaining);
          states = branches;
        } else {
          states = expression(
            expr,
            states,
            statementContext: valueScope
                ? !(finalExpressionYields && index == values.length - 1)
                : values[index].dropsValue,
            valueScope: valueScope,
          );
        }
      }
      return {...states, ...returned};
    } finally {
      _returns.removeLast();
      if (!consumeReturns && _returns.isNotEmpty)
        _returns.last.addAll(returned);
    }
  }

  ({int end, Set<bool> states})? _markerFlow(
    List<ActionStatement> values,
    int start,
    Set<bool> incoming, {
    bool valueScope = false,
  }) {
    String? opens(ActionExpr expr) => switch (expr) {
      ActionControlIfExpr(branchRole: 'if', body: null) => 'if',
      ActionControlSwitchExpr(body: null, :final cases, defaultCase: null)
          when cases.isEmpty =>
        'switch',
      _ => null,
    };
    final first = values[start].expr;
    final family = opens(first);
    if (family == null) return null;
    final stack = <String>[family];
    final parts = <({ActionExpr? header, List<ActionStatement> body})>[];
    ActionExpr? header = family == 'if' ? first : null;
    var bodyStart = start + 1;
    for (var cursor = bodyStart; cursor < values.length; cursor++) {
      final expr = values[cursor].expr;
      final opening = opens(expr);
      if (opening != null) {
        stack.add(opening);
        continue;
      }
      final closing = expr is ActionControlMarkerExpr
          ? switch (expr.canonicalKeyword) {
              'endif' => 'if',
              'endswitch' => 'switch',
              _ => null,
            }
          : null;
      if (closing != null && stack.last == closing) {
        stack.removeLast();
        if (stack.isEmpty) {
          parts.add((header: header, body: values.sublist(bodyStart, cursor)));
          var remaining = <bool>{...incoming};
          if (first is ActionControlIfExpr) {
            remaining = expression(first.condition, remaining);
          } else if (first is ActionControlSwitchExpr) {
            remaining = expression(first.sourceExpr, remaining);
          }
          final branches = <bool>{};
          var complete = false;
          for (final part in parts) {
            var branch = <bool>{...remaining};
            final head = part.header;
            if (head == null) {
              remaining = statements(
                part.body,
                remaining,
                valueScope: valueScope,
              );
              continue;
            }
            if (head is ActionControlIfExpr) {
              if (!identical(head, first)) {
                remaining = expression(head.condition, remaining);
                branch = {...remaining};
              }
              if (head.body != null)
                branch = block(head.body!, branch, valueScope: valueScope);
            } else if (head is ActionControlElseExpr) {
              complete = true;
              if (head.body != null)
                branch = block(head.body!, branch, valueScope: valueScope);
            } else if (head is ActionControlCaseExpr) {
              branch = expression(head.match, branch);
              if (head.body != null)
                branch = block(head.body!, branch, valueScope: valueScope);
            } else if (head is ActionControlDefaultExpr) {
              complete = true;
              if (head.body != null)
                branch = block(head.body!, branch, valueScope: valueScope);
            }
            branches.addAll(
              statements(part.body, branch, valueScope: valueScope),
            );
          }
          if (!complete) branches.addAll(remaining);
          return (end: cursor, states: branches);
        }
        continue;
      }
      final splits = family == 'if'
          ? expr is ActionControlElseExpr ||
                (expr is ActionControlIfExpr && expr.branchRole == 'elseif')
          : expr is ActionControlCaseExpr || expr is ActionControlDefaultExpr;
      if (stack.length == 1 && splits) {
        parts.add((header: header, body: values.sublist(bodyStart, cursor)));
        header = expr;
        bodyStart = cursor + 1;
      }
    }
    return null; // Existing control-shape validation owns unmatched markers.
  }

  void _checkBoundary(
    ActionExpr expr,
    Set<bool> states,
    bool statementContext,
  ) {
    if (!states.contains(true)) return;
    validateRecognitionEffects(
      [
        recognitionExpressionBaseEffect(
          expr,
          functions: graph.compiled.functionRegistry,
        ),
        if (statementContext &&
            recognitionStatementMutationEffect(expr) != null)
          recognitionStatementMutationEffect(expr)!,
      ],
      rule: owner,
      origin: '$owner:recognize_once',
    );
    if (expr is ActionCallExpr) {
      final target = recognitionStaticCallTarget(expr);
      if (target != null) graph.checkRule(target, owner);
    }
  }

  Set<bool> expression(
    ActionExpr expr,
    Set<bool> incoming, {
    bool statementContext = false,
    bool valueScope = false,
  }) {
    var states = <bool>{...incoming};
    _checkBoundary(expr, states, statementContext);
    if (expr is ActionRecognitionCheckpointExpr) return {true};
    if (expr is ActionRecognitionCommitExpr ||
        expr is ActionRecognitionRollbackExpr) {
      return {false};
    }
    if (expr is ActionBlockValueExpr)
      return block(
        expr.block,
        states,
        consumeReturns: true,
        valueScope: true,
        finalExpressionYields: true,
      );
    if (expr is ActionFluentChainExpr) {
      states = expression(expr.receiver, states);
      for (final call in expr.calls) {
        final effect = recognitionHelperEffect(call.method);
        void check() {
          if (states.contains(true)) {
            validateRecognitionEffects(
              [effect == 'rule_recognition' ? 'unknown_or_raw' : effect],
              rule: owner,
              origin: '$owner:recognize_once',
            );
          }
        }

        check();
        for (final arg in call.args) states = expression(arg.value, states);
        check();
      }
      return states;
    }
    if (expr is ActionCallExpr &&
        !graph.compiled.functionRegistry.hasName(expr.name)) {
      final name = canonicalActionHelperName(expr.name);
      final args = expr.args.map((arg) => arg.value).toList(growable: false);
      if ((name == 'coalesce' || name == 'coalesce_nonempty') &&
          args.isNotEmpty) {
        // Any evaluated argument can stop the lazy search. Retain every stop
        // state rather than assuming a later terminal argument is evaluated.
        final stops = <bool>{};
        var remaining = <bool>{...states};
        for (final arg in args) {
          remaining = expression(arg, remaining);
          stops.addAll(remaining);
        }
        return stops;
      }
      if ((name == 'if' || name == 'switch') && args.isNotEmpty) {
        var remaining = expression(args.first, states);
        final branches = <bool>{};
        if (name == 'if') {
          branches.addAll(
            args.length >= 2 ? expression(args[1], remaining) : remaining,
          );
          var complete = false;
          for (final arg in args.skip(2)) {
            if (arg is ActionCallExpr &&
                canonicalActionHelperName(arg.name) == 'elseif') {
              if (arg.args.length >= 2) {
                remaining = expression(arg.args.first.value, remaining);
                branches.addAll(expression(arg.args[1].value, remaining));
              }
            } else {
              final fallback =
                  arg is ActionCallExpr &&
                      canonicalActionHelperName(arg.name) == 'else'
                  ? arg.args.firstOrNull?.value
                  : arg;
              branches.addAll(
                fallback == null ? remaining : expression(fallback, remaining),
              );
              complete = true;
              break;
            }
          }
          if (!complete) branches.addAll(remaining);
        } else {
          ActionExpr? fallback;
          for (final arg in args.skip(1).whereType<ActionCallExpr>()) {
            final branch = canonicalActionHelperName(arg.name);
            if (branch == 'case' && arg.args.length >= 2) {
              remaining = expression(arg.args.first.value, remaining);
              branches.addAll(expression(arg.args[1].value, remaining));
            } else if (branch == 'default' && arg.args.isNotEmpty) {
              fallback ??= arg.args.first.value;
            }
          }
          branches.addAll(
            fallback == null ? remaining : expression(fallback, remaining),
          );
        }
        return branches;
      }
    }

    if (expr is ActionControlWhileExpr) {
      states = expression(expr.condition, states);
      final body = expr.body == null
          ? states
          : block(expr.body!, states, valueScope: valueScope);
      if (body.contains(true)) {
        validateRecognitionEffects(
          ['exit_or_unbounded_control'],
          rule: owner,
          origin: '$owner:recognize_once',
        );
      }
      return {...states, ...body};
    }
    if (expr is ActionControlSwitchExpr) {
      states = expression(expr.sourceExpr, states);
      final segments = expr.body != null
          ? analyzeAttachedSwitchBody(expr.body!).segments
          : <AttachedSwitchSegment>[
              for (final branch in expr.cases)
                AttachedSwitchSegment(
                  branch,
                  branch.body?.statements ?? const [],
                ),
              if (expr.defaultCase != null)
                AttachedSwitchSegment(
                  expr.defaultCase,
                  expr.defaultCase!.body?.statements ?? const [],
                ),
            ];
      final choices = <AttachedSwitchSegment?>[
        ...segments.where((segment) => segment.branch != null),
        if (!segments.any(
          (segment) => segment.branch is ActionControlDefaultExpr,
        ))
          null,
      ];
      final branches = <bool>{};
      for (final selected in choices) {
        var path = <bool>{...states};
        // Selection evaluates candidate matches first. Then common statements
        // and the chosen body execute in their original lexical order.
        for (final segment in segments) {
          final branch = segment.branch;
          if (branch is ActionControlCaseExpr)
            path = expression(branch.match, path);
          if (segment.branch is ActionControlCaseExpr &&
              identical(segment, selected))
            break;
        }
        for (final segment in segments) {
          if (segment.branch == null || identical(segment, selected)) {
            path = statements(segment.statements, path, valueScope: valueScope);
          }
        }
        branches.addAll(path);
      }
      return branches;
    }
    if (expr is ActionControlIfExpr) {
      states = expression(expr.condition, states);
      return {
        ...states,
        if (expr.body != null)
          ...block(expr.body!, states, valueScope: valueScope),
      };
    }
    for (final child in recognitionExpressionOperands(
      expr,
      valueScope: valueScope,
    )) {
      states = expression(
        child.expr,
        states,
        statementContext: child.statementContext,
        valueScope: child.valueScope,
      );
    }
    // Operands may have opened a transaction before this pending operation.
    _checkBoundary(expr, states, statementContext);
    if (expr is ActionCallExpr &&
        const {
          'return',
          'return_undef',
        }.contains(canonicalActionHelperName(expr.name)) &&
        _returns.isNotEmpty) {
      _returns.last.addAll(states);
    }
    return states;
  }
}
