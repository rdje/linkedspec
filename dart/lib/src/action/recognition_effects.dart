import 'action_ast.dart';
import 'action_contracts.dart';
import 'function_registry.dart';

// Authored v1 assignments, checked against the neutral contract by the consumer.
// New helpers require an explicit assignment; membership in the helper registry
// alone never grants recognition safety.
const _helperGroups = <String, String>{
  'pure_value': '''
!= % * + - / < <= = == > >= abs add and array avg cat ceil clamp coalesce
coalesce_nonempty concat_arrays contains contains_substr copy count count_keys
div drop_back drop_front drop_keys ends_with eq filter_match filter_nonempty
first flat flat_array flat_hash floor ge gt has_key hash index_of is_defined
is_empty is_nonempty is_undefined join_values last le length lowercase
lowercase_each lt matches max median merge_hash min mod mul ne not num_abs
num_add num_avg num_ceil num_clamp num_div num_eq num_floor num_ge num_gt num_le
num_lt num_max num_median num_min num_mod num_mul num_ne num_range num_round
num_sub num_sum or pick_keys range rename_key replace_substr reversed rm_prefix
rm_suffix round slice sorted sorted_keys sorted_values split_each
split_tagged_records starts_with str_eq str_ge str_gt str_le str_lt str_ne sub
substr sum take take_last trim trim_each uniq uppercase uppercase_each
''',
  'source_read': '''
capture_between capture_from capture_len_between capture_len_from capture_rest
capture_rest_from capture_rest_len capture_rest_len_from capture_slice
capture_slice_col capture_slice_len capture_slice_line capture_slice_pos
capture_slice_until_cursor capture_slice_until_cursor_len capture_until_boundary
capture_until_cursor_from capture_until_cursor_len_from cursor_col cursor_line
cursor_pos cursor_rest cursor_rest_len entry_col entry_end_col entry_end_line
entry_end_pos entry_group entry_groups entry_has entry_len entry_line entry_map
entry_named entry_slot entry_start_col entry_start_line entry_start_pos entry_text
gap_kind gap_span gap_text input_end_col input_end_line input_end_pos input_len
input_slice input_text mark_col mark_exists mark_line mark_pos match_col
match_end_col match_end_line match_end_pos match_group match_groups match_has
match_len match_line match_map match_named match_start_col match_start_line
match_start_pos match_text
''',
  'structured_control':
      'case default elif else elseif endcase endif endswitch '
      'i if otherwise switch when',
  'rule_recognition': 'call',
  'capture_boundary_write': '''
capture_take capture_take_between capture_take_between_len capture_take_len
capture_take_len_from capture_take_rest capture_take_rest_from
capture_take_rest_len capture_take_rest_len_from capture_take_until_cursor
capture_take_until_cursor_from capture_take_until_cursor_len
capture_take_until_cursor_len_from mark_capture_slice start_capture_slice
start_capture_slice_from
''',
  'invocation_mark_write':
      'clear_mark mark_copy mark_entry_end mark_entry_start '
      'mark_here mark_input_end mark_input_start mark_match_end mark_match_start',
  'staged_return': 'return return_undef',
  'binding_write': 'set',
  'aggregate_write':
      'pop_back pop_front push push_back push_front set_key split',
  'compatibility_cursor_control':
      'restore_cursor rewind_entry_start rewind_match_start save_cursor',
  'output': 'print print_each say',
  'exit_or_unbounded_control': 'exit_now next while',
  'dynamic_callable': 'map_leaves reduce_leaves walk_leaves with',
};

final _helperEffects = <String, String>{
  for (final group in _helperGroups.entries)
    for (final name in group.value.trim().split(RegExp(r'\s+')))
      name: group.key,
};

String recognitionHelperEffect(String name) =>
    _helperEffects[name] ?? 'unknown_or_raw';

String recognitionFunctionKey(String name) => '#function:$name';

String? recognitionStaticCallTarget(ActionCallExpr expr) {
  if (canonicalActionHelperName(expr.name) != 'call' || expr.args.length != 1) {
    return null;
  }
  return switch (expr.args.single.value) {
    ActionVariableExpr(:final name) => name,
    ActionStringLiteralExpr(:final value) => value,
    _ => null,
  };
}

bool isRecognitionResultBinding(ActionExpr expr) =>
    expr is ActionAssignScalarExpr &&
    (expr.value is ActionRecognitionCheckpointExpr ||
        expr.value is ActionRecognizeOnceExpr ||
        expr.value is ActionRecognitionCommitExpr);

/// The ordinary value helper stays pure; its void statement profile adds the
/// canonical mutation performed by the runtime's statement lowerer.
String? recognitionStatementMutationEffect(ActionExpr expr) {
  if (expr is! ActionCallExpr || expr.args.isEmpty) return null;
  final name = canonicalActionHelperName(expr.name);
  final arity = switch (name) {
    'trim_each' ||
    'filter_nonempty' ||
    'lowercase_each' ||
    'uppercase_each' ||
    'uniq' => 1,
    'split_each' || 'filter_match' => 2,
    _ => null,
  };
  if (arity != null &&
      expr.args.length == arity &&
      expr.args.first.value is ActionVariableExpr)
    return 'aggregate_write';
  final target = expr.args.first.value;
  final scalarTarget =
      target is ActionVariableExpr ||
      (target is ActionCallExpr &&
          target.name == 'scalar' &&
          target.args.length == 1 &&
          target.args.single.value is ActionVariableExpr);
  if ((name == 'substr' || name == 'regex_subst') &&
      expr.args.length >= 3 &&
      scalarTarget)
    return 'binding_write';
  return null;
}

String recognitionExpressionBaseEffect(
  ActionExpr expr, {
  UserFunctionRegistry? functions,
}) => switch (expr) {
  ActionCallExpr(:final name) =>
    functions?.hasName(name) == true
        ? 'dynamic_callable'
        : canonicalActionHelperName(name) == 'call' &&
              recognitionStaticCallTarget(expr) == null
        ? 'unknown_or_raw'
        : recognitionHelperEffect(name),
  ActionProgressiveDispatchSpanExpr() ||
  ActionStagedParseJobExpr() => 'parser_registry_or_staged_dispatch',
  ActionRecognitionCheckpointExpr() ||
  ActionRecognizeOnceExpr() ||
  ActionRecognitionCommitExpr() ||
  ActionRecognitionRollbackExpr() => 'transaction_state',
  ActionObserveRecognitionExpr() => 'binding_write',
  ActionAssignScalarExpr() =>
    isRecognitionResultBinding(expr) ? 'transaction_state' : 'binding_write',
  ActionAssignHashIndexExpr() ||
  ActionAssignNestedAccessExpr() => 'binding_write',
  ActionAssignArrayAppendExpr() => 'aggregate_write',
  ActionReceiverMutationChainExpr() => 'ast_or_object_write',
  ActionControlWhileExpr() => 'exit_or_unbounded_control',
  ActionControlMarkerExpr(:final canonicalKeyword)
      when const {'endif', 'endcase', 'endswitch'}.contains(canonicalKeyword) =>
    'structured_control',
  ActionControlIfExpr() ||
  ActionControlElseExpr() ||
  ActionControlSwitchExpr() ||
  ActionControlCaseExpr() ||
  ActionControlDefaultExpr() => 'structured_control',
  ActionVariableExpr() ||
  ActionIndexedVarExpr() ||
  ActionNestedAccessExpr() ||
  ActionValueAccessExpr() ||
  ActionArrayLiteralExpr() ||
  ActionHashLiteralExpr() ||
  ActionBlockValueExpr() ||
  ActionCodeblockArgumentExpr() ||
  ActionCodeblockLiteralExpr() ||
  ActionStringLiteralExpr() ||
  ActionNumberLiteralExpr() ||
  ActionBooleanLiteralExpr() ||
  ActionRegexLiteralExpr() ||
  ActionUndefExpr() ||
  ActionFluentChainExpr() => 'pure_value',
  _ => 'unknown_or_raw',
};

/// Only evaluated operands. Inert bodies and descriptive projections are absent.
Iterable<ActionExpr> recognitionExpressionChildren(ActionExpr expr) sync* {
  Iterable<ActionExpr> block(ActionBlock? value) =>
      value?.statements.map((s) => s.expr) ?? const <ActionExpr>[];
  Iterable<ActionExpr> args(Iterable<ActionArgument> values) =>
      values.map((arg) => arg.value);
  Iterable<ActionExpr> access(Iterable<ActionAccessSegment> values) =>
      values.whereType<ActionIndexAccessSegment>().map((s) => s.expr);
  switch (expr) {
    case ActionCallExpr(:final args):
      yield* args.map((arg) => arg.value);
    case ActionIndexedVarExpr(:final index):
      yield index;
    case ActionNestedAccessExpr(:final segments):
      yield* access(segments);
    case ActionValueAccessExpr(:final receiver, :final segments):
      yield receiver;
      yield* access(segments);
    case ActionArrayLiteralExpr(:final items):
      yield* items;
    case ActionHashLiteralExpr(:final entries):
      for (final entry in entries) {
        yield entry.key;
        yield entry.value;
      }
    case ActionBlockValueExpr(:final block):
      yield* block.statements.map((s) => s.expr);
    case ActionAssignScalarExpr(:final value):
    case ActionAssignArrayAppendExpr(:final value):
      yield value;
    case ActionAssignHashIndexExpr(:final key, :final value):
      yield key;
      yield value;
    case ActionAssignNestedAccessExpr(:final segments, :final value):
      yield* segments.map((s) => s.expression);
      yield value;
    case ActionReceiverMutationChainExpr(:final mutation, :final continuation):
      yield* block(mutation.callback.body);
      for (final call in continuation) {
        yield* args(call.args);
      }
    case ActionFluentChainExpr(:final receiver, :final calls):
      yield receiver;
      for (final call in calls) {
        yield* args(call.args);
      }
    case ActionControlIfExpr(:final condition, :final body):
    case ActionControlWhileExpr(:final condition, :final body):
      yield condition;
      yield* block(body);
    case ActionControlElseExpr(:final body):
    case ActionControlDefaultExpr(:final body):
      yield* block(body);
    case ActionControlMarkerExpr(:final args):
      yield* args.map((arg) => arg.value);
    case ActionControlCaseExpr(:final match, :final body):
      yield match;
      yield* block(body);
    case ActionControlSwitchExpr(
      :final sourceExpr,
      :final body,
      :final cases,
      :final defaultCase,
    ):
      yield sourceExpr;
      if (body != null) {
        yield* block(body);
      } else {
        yield* cases;
        if (defaultCase != null) yield defaultCase;
      }
    default:
      break;
  }
}

final class RecognitionActionEffects {
  final Set<String> base = {};
  final Set<String> calls = {};
  final Set<String> attempts = {};
  final Set<String> observedRules = {};

  void visitBlock(
    ActionBlock block,
    UserFunctionRegistry functions, {
    bool valueScope = false,
    bool finalExpressionYields = false,
  }) {
    for (final child in recognitionBlockOperands(
      block,
      valueScope: valueScope,
      finalExpressionYields: finalExpressionYields,
    )) {
      visit(
        child.expr,
        functions,
        statementContext: child.statementContext,
        valueScope: child.valueScope,
      );
    }
  }

  void visit(
    ActionExpr expr,
    UserFunctionRegistry functions, {
    bool statementContext = false,
    bool valueScope = false,
  }) {
    base.add(recognitionExpressionBaseEffect(expr, functions: functions));
    if (statementContext) {
      final mutation = recognitionStatementMutationEffect(expr);
      if (mutation != null) base.add(mutation);
    }
    switch (expr) {
      case ActionCallExpr(:final name) when functions.hasName(name):
        calls.add(recognitionFunctionKey(name));
      case ActionRecognizeOnceExpr(:final rule):
        attempts.add(rule);
        calls.add(rule);
      case ActionObserveRecognitionExpr(:final rule):
        observedRules.add(rule);
        calls.add(rule);
      case ActionCallExpr(:final name)
          when canonicalActionHelperName(name) == 'call':
        final target = recognitionStaticCallTarget(expr);
        if (target != null) {
          calls.add(target);
        } else {
          base.add('unknown_or_raw');
        }
      case ActionFluentChainExpr(:final calls):
        for (final call in calls) {
          final effect = recognitionHelperEffect(call.method);
          base.add(effect);
          // Rule dispatch is the dedicated call(Rule) surface. A fluent value
          // cannot stand in for its unevaluated static rule operand.
          if (effect == 'rule_recognition') base.add('unknown_or_raw');
        }
      default:
        break;
    }
    for (final child in recognitionExpressionOperands(
      expr,
      valueScope: valueScope,
    )) {
      visit(
        child.expr,
        functions,
        statementContext: child.statementContext,
        valueScope: child.valueScope,
      );
    }
  }

  Map<String, Object?> toGraphRow() => {
    'base': base.toList(growable: false),
    'calls': calls.toList(growable: false),
  };
}

typedef RecognitionOperand = ({
  ActionExpr expr,
  bool statementContext,
  bool valueScope,
});

/// Normal action statements honor dropsValue. Value scopes instead derive void
/// versus final-value roles from the executor's finalExpressionYields mode.
Iterable<RecognitionOperand> recognitionBlockOperands(
  ActionBlock block, {
  bool valueScope = false,
  bool finalExpressionYields = false,
}) sync* {
  for (var index = 0; index < block.statements.length; index++) {
    final statement = block.statements[index];
    yield (
      expr: statement.expr,
      valueScope: valueScope,
      statementContext: valueScope
          ? !(finalExpressionYields && index == block.statements.length - 1)
          : statement.dropsValue,
    );
  }
}

Iterable<RecognitionOperand> recognitionExpressionOperands(
  ActionExpr expr, {
  bool valueScope = false,
}) sync* {
  RecognitionOperand value(ActionExpr expr) =>
      (expr: expr, statementContext: false, valueScope: false);
  Iterable<RecognitionOperand> body(
    ActionBlock? block, {
    bool? scope,
    bool finalExpressionYields = false,
  }) => block == null
      ? const <RecognitionOperand>[]
      : recognitionBlockOperands(
          block,
          valueScope: scope ?? valueScope,
          finalExpressionYields: finalExpressionYields,
        );
  switch (expr) {
    case ActionBlockValueExpr(:final block):
      yield* body(block, scope: true, finalExpressionYields: true);
    case ActionControlIfExpr(:final condition, body: final block):
    case ActionControlWhileExpr(:final condition, body: final block):
      yield value(condition);
      yield* body(block);
    case ActionControlElseExpr(body: final block):
    case ActionControlDefaultExpr(body: final block):
      yield* body(block);
    case ActionControlCaseExpr(:final match, body: final block):
      yield value(match);
      yield* body(block);
    case ActionControlSwitchExpr(
      :final sourceExpr,
      body: final block,
      :final cases,
      :final defaultCase,
    ):
      yield value(sourceExpr);
      if (block != null) {
        yield* body(block);
      } else {
        for (final branch in cases) {
          yield (expr: branch, statementContext: false, valueScope: valueScope);
        }
        if (defaultCase != null) {
          yield (
            expr: defaultCase,
            statementContext: false,
            valueScope: valueScope,
          );
        }
      }
    case ActionReceiverMutationChainExpr(:final mutation, :final continuation):
      yield* body(
        mutation.callback.body,
        scope: true,
        finalExpressionYields: true,
      );
      for (final call in continuation) {
        for (final arg in call.args) yield value(arg.value);
      }
    default:
      for (final child in recognitionExpressionChildren(expr))
        yield value(child);
  }
}
