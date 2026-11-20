import 'action_ast.dart';

/// An execution view of the complete body. Statement nodes retain their authored
/// source and spans; branch projections never replace the original body.
final class AttachedSwitchSegment {
  const AttachedSwitchSegment(this.branch, this.statements);

  final ActionExpr? branch;
  final List<ActionStatement> statements;
}

final class AttachedSwitchBodyIssue {
  const AttachedSwitchBodyIssue(this.code, this.expression, this.source);

  final String code;
  final ActionExpr expression;
  final String source;
}

final class AttachedSwitchBody {
  const AttachedSwitchBody(this.segments, this.issues);

  final List<AttachedSwitchSegment> segments;
  final List<AttachedSwitchBodyIssue> issues;
}

AttachedSwitchBody analyzeAttachedSwitchBody(ActionBlock body) {
  final segments = <AttachedSwitchSegment>[];
  final issues = <AttachedSwitchBodyIssue>[];
  var statements = <ActionStatement>[];
  ActionExpr? branch;
  ActionControlDefaultExpr? firstDefault;
  final nestedSwitches = <ActionControlSwitchExpr>[];

  void flush() {
    if (branch != null || statements.isNotEmpty) {
      segments.add(
        AttachedSwitchSegment(branch, List.unmodifiable(statements)),
      );
    }
    statements = [];
    branch = null;
  }

  for (final statement in body.statements) {
    final expr = statement.expr;
    if (expr is ActionControlSwitchExpr &&
        expr.body == null &&
        expr.cases.isEmpty &&
        expr.defaultCase == null) {
      nestedSwitches.add(expr);
      statements.add(statement);
      continue;
    }
    if (expr is ActionControlMarkerExpr &&
        expr.canonicalKeyword == 'endswitch' &&
        nestedSwitches.isNotEmpty) {
      nestedSwitches.removeLast();
      statements.add(statement);
      continue;
    }
    if (nestedSwitches.isNotEmpty) {
      statements.add(statement);
      continue;
    }
    if (expr is ActionControlCaseExpr || expr is ActionControlDefaultExpr) {
      flush();
      ActionBlock? attached;
      if (expr is ActionControlCaseExpr) {
        attached = expr.body;
        if (expr.args.length != 1) {
          issues.add(
            AttachedSwitchBodyIssue('invalid_switch_branch', expr, expr.source),
          );
        }
      } else if (expr is ActionControlDefaultExpr) {
        attached = expr.body;
        if (expr.args.isNotEmpty) {
          issues.add(
            AttachedSwitchBodyIssue('invalid_switch_branch', expr, expr.source),
          );
        }
        if (firstDefault != null) {
          issues.add(
            AttachedSwitchBodyIssue(
              'duplicate_switch_default',
              expr,
              expr.source,
            ),
          );
        }
        firstDefault ??= expr;
      }
      if (attached != null) {
        segments.add(AttachedSwitchSegment(expr, attached.statements));
      } else {
        branch = expr;
      }
      continue;
    }
    if (expr is ActionControlMarkerExpr && expr.canonicalKeyword == 'endcase') {
      flush();
      continue;
    }
    if (expr is ActionCallExpr &&
        (expr.name == 'case' || expr.name == 'default')) {
      final block = expr.trailingBlockArg && expr.args.isNotEmpty
          ? expr.args.last.value.source
          : null;
      final header = block == null || !expr.source.endsWith(block)
          ? expr.source
          : expr.source
                .substring(0, expr.source.length - block.length)
                .trimRight();
      issues.add(
        AttachedSwitchBodyIssue('invalid_switch_branch', expr, header),
      );
    }
    statements.add(statement);
  }
  flush();
  for (final nested in nestedSwitches) {
    issues.add(
      AttachedSwitchBodyIssue('invalid_switch_branch', nested, nested.source),
    );
  }
  return AttachedSwitchBody(
    List.unmodifiable(segments),
    List.unmodifiable(issues),
  );
}
