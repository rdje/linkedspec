import 'action_literal_scanner.dart';
import 'action_ast.dart';
import 'attached_switch_body.dart';
import '../ast/spec_ast.dart' show CallableSignature;
import '../parser/unicode_rule_label.dart' show isRuleLabel;

ActionBlock parseActionBlock(String source) {
  return _parseWithSlashChoices(source, (parser) => parser.parseBlock()).node;
}

ActionStatement parseActionStatement(String source) {
  return _parseWithSlashChoices(source, (parser) {
    if (source.contains('#')) {
      final statements = parser.parseBlock().statements;
      if (statements.length == 1) return statements.single;
    }
    return parser.parseStatement();
  }).node;
}

ActionExpr parseActionExpression(String source) {
  return _parseWithSlashChoices(
    source,
    (parser) => parser.parseExpression(),
  ).node;
}

// Internal compiler seam; the public umbrella retains its explicit exports.
final class ActionBlockLexicalAnalysis {
  const ActionBlockLexicalAnalysis(this.block, this.divisionStarts);

  final ActionBlock block;
  final Set<int> divisionStarts;

  bool get isComplete => !_containsRawActionNode(block.toJson());
}

ActionBlockLexicalAnalysis analyzeActionBlockLexically(String source) {
  final result = _parseWithSlashChoices(
    source,
    (parser) => parser.parseBlock(),
  );
  return ActionBlockLexicalAnalysis(result.node, result.divisionStarts);
}

({T node, Set<int> divisionStarts}) _parseWithSlashChoices<
  T extends ActionNode
>(String source, T Function(_ActionParser) parse) {
  T attempt(_ActionLexicalChoices choices) =>
      parse(_ActionParser(source, 0, source, lexicalChoices: choices));

  final defaults = _ActionLexicalChoices(const {});
  final original = attempt(defaults);
  if (defaults.candidates.isEmpty ||
      !_containsRawActionNode(original.toJson())) {
    return (node: original, divisionStarts: const {});
  }

  // Keep regex-first success and the original failure unchanged. Only failed
  // structural parses explore slash-call choices, retaining dependent choices.
  final pending = <Set<int>>[];
  final visited = <String>{''};
  void enqueue(_ActionLexicalChoices choices) {
    for (final offset in choices.candidates.toList().reversed) {
      if (choices.divisionStarts.contains(offset)) continue;
      final next = {...choices.divisionStarts, offset};
      final key = (next.toList()..sort()).join(',');
      if (visited.add(key)) pending.add(Set.unmodifiable(next));
    }
  }

  enqueue(defaults);
  while (pending.isNotEmpty) {
    final choices = _ActionLexicalChoices(pending.removeLast());
    T? result;
    try {
      result = attempt(choices);
    } on ActionParseException {
      // A rejected alternative cannot replace the established diagnostic.
    } on FormatException {
      // Contract-owned syntax errors retain their original interpretation.
    }
    if (result != null && !_containsRawActionNode(result.toJson())) {
      return (node: result, divisionStarts: choices.divisionStarts);
    }
    enqueue(choices);
  }
  return (node: original, divisionStarts: const {});
}

bool _containsRawActionNode(Object? value) {
  if (value is Map) {
    if (value['kind'] == 'raw_perl' &&
        value.containsKey('source_span') &&
        value.containsKey('reason')) {
      return true;
    }
    return value.values.any(_containsRawActionNode);
  }
  return value is List && value.any(_containsRawActionNode);
}

final class ActionParseException implements Exception {
  const ActionParseException({
    required this.code,
    required this.sourceSpan,
    required this.message,
  });

  final String code;
  final String stage = 'action_parse';
  final ActionSourceSpan sourceSpan;
  final String message;

  Map<String, Object?> toJson() {
    return {
      'code': code,
      'stage': stage,
      'source_span': {
        ...sourceSpan.toJson(),
        'unit': 'unicode_scalar',
        'provenance': 'authored',
      },
      'message': message,
    };
  }

  @override
  String toString() {
    return 'ActionParseException($code, stage=$stage, '
        'start=${sourceSpan.start}, end=${sourceSpan.end}): $message';
  }
}

final class _ActionParser {
  _ActionParser(
    this.source,
    this.baseStart,
    this.rootSource, {
    required this.lexicalChoices,
    this.characterSpans = false,
  });

  final String source;
  final int baseStart;
  final String rootSource;
  final _ActionLexicalChoices lexicalChoices;
  final bool characterSpans;

  _ActionScanScope _scope(int start) => _ActionScanScope(lexicalChoices, start);

  _ActionParser _child(String source, int baseStart, {bool? characterSpans}) {
    return _ActionParser(
      source,
      baseStart,
      rootSource,
      lexicalChoices: lexicalChoices,
      characterSpans: characterSpans ?? this.characterSpans,
    );
  }

  ActionSourceSpan _characterSpan(int start, int end) {
    return ActionSourceSpan(
      start: rootSource.substring(0, start).runes.length,
      end: rootSource.substring(0, end).runes.length,
    );
  }

  ActionSourceSpan _span(int start, int end) {
    return characterSpans
        ? _characterSpan(start, end)
        : ActionSourceSpan(start: start, end: end);
  }

  ActionBlock parseBlock() {
    final pieces = _splitTopLevelStatements(
      source,
      baseStart,
      scope: _scope(baseStart),
    );
    return ActionBlock(
      source: source,
      sourceSpan: _span(baseStart, baseStart + source.length),
      statements: [
        for (final piece in pieces)
          _child(piece.text, piece.start).parseStatement(),
      ],
    );
  }

  ActionStatement parseStatement() {
    final trimmed = _trimWithOffsets(source, baseStart);
    final expr = trimmed.text == 'next'
        ? ActionCallExpr(
            source: trimmed.text,
            sourceSpan: _span(trimmed.start, trimmed.end),
            name: 'next',
            sourceMethod: 'next',
            args: const [],
          )
        : _child(trimmed.text, trimmed.start).parseExpression();
    return ActionStatement(
      source: trimmed.text,
      sourceSpan: _span(trimmed.start, trimmed.end),
      expr: expr,
    );
  }

  ActionExpr parseExpression() {
    final trimmed = _trimWithOffsets(source, baseStart);
    if (trimmed.text.isEmpty) {
      return _raw(trimmed, 'empty_expression');
    }
    return _parseExpr(trimmed.text, trimmed.start);
  }

  ActionExpr _parseExpr(String text, int start) {
    // Complete slash literals own their punctuation before assignment/fluent
    // scanners; symbolic division calls and receiver chains are not literals.
    if (text.startsWith('/')) {
      final literal = _parseLiteral(text, start);
      if (literal is ActionRegexLiteralExpr) {
        return literal;
      }
    }
    final assignment = _parseAssignment(text, start);
    if (assignment != null) {
      return assignment;
    }

    final receiverMutation = _parseReceiverMutationChain(text, start);
    if (receiverMutation != null) {
      return receiverMutation;
    }

    final valueAccess = _parseValueAccess(text, start);
    if (valueAccess != null) {
      return valueAccess;
    }

    // The dot on an attached fallback belongs to the control head.
    if (text.startsWith('.')) {
      final control = _parseControlFlow(text, start);
      if (control is ActionControlElseExpr && control.body != null) {
        return control;
      }
    }
    final chain = _parseFluentChain(text, start);
    if (chain != null) {
      return chain;
    }

    return _parseExprWithoutChain(text, start);
  }

  ActionExpr _parseExprWithoutChain(String text, int start) {
    final grouped = _parseGrouped(text, start);
    if (grouped != null) {
      return grouped;
    }

    final literal = _parseLiteral(text, start);
    if (literal != null) {
      return literal;
    }

    final shape = _parseShapeOrBlock(text, start);
    if (shape != null) {
      return shape;
    }

    final control = _parseControlFlow(text, start);
    if (control != null) {
      return control;
    }

    final call = _parseCall(text, start);
    if (call != null) {
      return call;
    }

    final access = _parseVariableOrAccess(text, start);
    if (access != null) {
      return access;
    }

    return ActionRawExpr(
      source: text,
      sourceSpan: _span(start, start + text.length),
      reason: 'unsupported_expression',
    );
  }

  ActionExpr? _parseGrouped(String text, int start) {
    if (!text.startsWith('(') || !text.endsWith(')')) {
      return null;
    }
    final close = _findMatchingDelimiter(
      text,
      0,
      '(',
      ')',
      scope: _scope(start),
    );
    if (close != text.length - 1) {
      return null;
    }
    final inner = text.substring(1, text.length - 1);
    final trimmed = _trimWithOffsets(inner, start + 1);
    return _child(trimmed.text, trimmed.start).parseExpression();
  }

  ActionExpr? _parseLiteral(String text, int start) {
    final end = start + text.length;
    final number = RegExp(r'^-?\d+(?:\.\d+)?$').firstMatch(text);
    if (number != null) {
      final parsed = num.parse(text);
      return ActionNumberLiteralExpr(
        source: text,
        sourceSpan: _span(start, end),
        value: parsed,
      );
    }
    if (text == 'undef') {
      return ActionUndefExpr(source: text, sourceSpan: _span(start, end));
    }
    if (text == 'true' || text == 'false') {
      return ActionBooleanLiteralExpr(
        source: text,
        sourceSpan: _span(start, end),
        value: text == 'true',
      );
    }
    if (text.length >= 2 &&
        (text.startsWith('"') || text.startsWith("'")) &&
        text.endsWith(text[0])) {
      final payload = text.substring(1, text.length - 1);
      return ActionStringLiteralExpr(
        source: text,
        sourceSpan: _span(start, end),
        value: _unescapeString(payload),
        quote: text[0],
      );
    }
    final regex = RegExp(r'^/((?:\\.|[^/])*)/([A-Za-z]*)$').firstMatch(text);
    if (regex != null && !lexicalChoices.divisionStarts.contains(start)) {
      return ActionRegexLiteralExpr(
        source: text,
        sourceSpan: _span(start, end),
        pattern: regex[1]!,
        flags: regex[2]!,
      );
    }
    return null;
  }

  ActionExpr? _parseShapeOrBlock(String text, int start) {
    if (text.startsWith('[')) {
      return _parseArrayLiteral(text, start);
    }
    if (text.startsWith('{')) {
      return _parseBraceExpr(text, start);
    }
    return null;
  }

  ActionExpr? _parseArrayLiteral(String text, int start) {
    if (!_outerDelimiterIsBalanced(text, '[', ']', scope: _scope(start))) {
      return null;
    }
    final payload = text.substring(1, text.length - 1);
    return ActionArrayLiteralExpr(
      source: text,
      sourceSpan: _span(start, start + text.length),
      items: [
        for (final part in _splitTopLevelCsv(
          payload,
          start + 1,
          scope: _scope(start + 1),
        ))
          _child(part.text, part.start).parseExpression(),
      ],
    );
  }

  ActionExpr? _parseBraceExpr(String text, int start) {
    if (!_outerDelimiterIsBalanced(text, '{', '}', scope: _scope(start))) {
      return null;
    }
    if (text.startsWith('{|')) {
      return _parseCodeblockLiteral(text, start);
    }
    final payload = text.substring(1, text.length - 1);
    if (RegExp(r'^\s+\|').hasMatch(payload)) {
      return _codeblockLiteralError(text, start, 'invalid_codeblock_opener');
    }
    if (payload.trim().isEmpty ||
        _hasTopLevelHashPairSeparator(payload, scope: _scope(start + 1))) {
      return _parseHashLiteral(text, payload, start);
    }
    return ActionBlockValueExpr(
      source: text,
      sourceSpan: _span(start, start + text.length),
      block: _child(payload, start + 1).parseBlock(),
    );
  }

  ActionExpr _parseCodeblockLiteral(String text, int start) {
    final signatureEnd = text.indexOf('|', 2);
    if (signatureEnd < 0) {
      return _codeblockLiteralError(
        text,
        start,
        'missing_codeblock_signature_closer',
      );
    }
    final parsed = _parseCodeblockSignature(text.substring(2, signatureEnd));
    if (parsed.signature == null) {
      return _codeblockLiteralError(text, start, parsed.errorCode!);
    }
    final bodyStart = start + signatureEnd + 1;
    final bodyEnd = start + text.length - 1;
    final bodySource = text.substring(signatureEnd + 1, text.length - 1);
    return ActionCodeblockLiteralExpr(
      source: text,
      sourceSpan: _characterSpan(start, start + text.length),
      version: 1,
      signature: parsed.signature!,
      bodySource: bodySource,
      bodyAst: _child(bodySource, bodyStart, characterSpans: true).parseBlock(),
      bodySpan: _characterSpan(bodyStart, bodyEnd),
    );
  }

  ActionExpr _codeblockLiteralError(String source, int start, String code) {
    return ActionCodeblockLiteralErrorExpr(
      source: source,
      sourceSpan: _characterSpan(start, start + source.length),
      code: code,
    );
  }

  ActionExpr _parseHashLiteral(String text, String payload, int start) {
    final entries = <ActionHashLiteralEntry>[];
    for (final part in _splitTopLevelCsv(
      payload,
      start + 1,
      scope: _scope(start + 1),
    )) {
      if (part.text.trim().isEmpty) {
        continue;
      }
      final separator = _findTopLevelHashPairSeparator(
        part.text,
        scope: _scope(part.start),
      );
      if (separator == null) {
        return ActionRawExpr(
          source: text,
          sourceSpan: _span(start, start + text.length),
          reason: 'invalid_hash_literal',
        );
      }
      if (separator.token == '=>') {
        return ActionRawExpr(
          source: text,
          sourceSpan: _span(start, start + text.length),
          reason: 'hash_literal_use_colon',
        );
      }
      final keyText = part.text.substring(0, separator.index);
      final valueText = part.text.substring(separator.index + separator.length);
      final key = _trimWithOffsets(keyText, part.start);
      final value = _trimWithOffsets(
        valueText,
        part.start + separator.index + separator.length,
      );
      entries.add(
        ActionHashLiteralEntry(
          key: _child(key.text, key.start).parseExpression(),
          value: _child(value.text, value.start).parseExpression(),
        ),
      );
    }
    return ActionHashLiteralExpr(
      source: text,
      sourceSpan: _span(start, start + text.length),
      entries: entries,
    );
  }

  ActionExpr? _parseControlFlow(String text, int start) {
    final attached = _splitAttachedBlock(text, scope: _scope(start));
    if (attached != null) {
      final head = _trimWithOffsets(attached.head, start);
      if (head.text.isNotEmpty) {
        return _parseControlHead(
          head.text,
          head.start,
          text,
          start,
          start + text.length,
          attached,
        );
      }
    }
    return _parseControlHead(
      text,
      start,
      text,
      start,
      start + text.length,
      null,
    );
  }

  ActionExpr? _parseControlHead(
    String head,
    int headStart,
    String fullSource,
    int fullStart,
    int fullEnd,
    _AttachedBlock? attached,
  ) {
    final normalized = _normalizeControlHead(head);
    if (normalized == null) {
      return null;
    }
    final parsed = _parseCallee(normalized.head, scope: _scope(headStart));
    if (parsed == null) {
      return null;
    }
    final canonical = _canonicalControlKeyword(parsed.name);
    if (canonical == null) {
      return null;
    }
    final args = _parseArguments(
      parsed.payload,
      headStart + parsed.payloadStart,
    );
    final body = attached == null
        ? null
        : _child(
            attached.body,
            fullStart + attached.openIndex + 1,
          ).parseBlock();
    final bodySpan = attached == null
        ? null
        : _span(
            fullStart + attached.openIndex,
            fullStart + attached.closeIndex + 1,
          );

    ActionExpr? firstArg() {
      if (args.length != 1) return null;
      final argument = args.single;
      final value = argument.value;
      // Reserved control heads consume values, never contextual callbacks.
      if (value is ActionContextualCodeblockCandidateExpr &&
          value.syntax == ActionContextualBlockSyntax.parenthesized) {
        final restored = ActionBlockValueExpr(
          source: value.source,
          sourceSpan: value.sourceSpan,
          block: value.bodyAst,
        );
        args[0] = switch (argument) {
          ActionPositionalArgument() => ActionPositionalArgument(restored),
          ActionKeywordArgument(:final name) => ActionKeywordArgument(
            name: name,
            value: restored,
          ),
        };
        return restored;
      }
      return value;
    }

    switch (parsed.name) {
      case 'if':
      case 'i':
      case 'when':
      case 'elseif':
      case 'elif':
        final condition = firstArg();
        if (condition == null) {
          return null;
        }
        return ActionControlIfExpr(
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          branchRole: parsed.name == 'elseif' || parsed.name == 'elif'
              ? 'elseif'
              : 'if',
          condition: condition,
          args: args,
          body: body,
          bodySourceSpan: bodySpan,
        );
      case 'else':
      case 'otherwise':
        if (args.isNotEmpty) {
          return null;
        }
        return ActionControlElseExpr(
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          args: args,
          body: body,
          bodySourceSpan: bodySpan,
        );
      case 'endif':
        if (args.isNotEmpty || attached != null) {
          return null;
        }
        return ActionControlMarkerExpr(
          kind: 'control_endif',
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          args: args,
        );
      case 'while':
        final condition = firstArg();
        if (condition == null) {
          return null;
        }
        return ActionControlWhileExpr(
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          condition: condition,
          args: args,
          body: body,
          bodySourceSpan: bodySpan,
        );
      case 'switch':
        final sourceExpr = firstArg();
        if (sourceExpr == null) {
          return null;
        }
        final branches = body == null
            ? const _SwitchBranches()
            : _parseSwitchBranches(body);
        return ActionControlSwitchExpr(
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          sourceExpr: sourceExpr,
          args: args,
          body: body,
          bodySourceSpan: bodySpan,
          cases: branches.cases,
          defaultCase: branches.defaultCase,
        );
      case 'case':
        final match = firstArg();
        if (match == null) {
          return null;
        }
        return ActionControlCaseExpr(
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          match: match,
          args: args,
          body: body,
          bodySourceSpan: bodySpan,
        );
      case 'default':
        if (args.isNotEmpty) {
          return null;
        }
        return ActionControlDefaultExpr(
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          args: args,
          body: body,
          bodySourceSpan: bodySpan,
        );
      case 'endcase':
      case 'endswitch':
        if (args.isNotEmpty || attached != null) {
          return null;
        }
        return ActionControlMarkerExpr(
          kind: parsed.name == 'endcase'
              ? 'control_endcase'
              : 'control_endswitch',
          source: fullSource,
          sourceSpan: _span(fullStart, fullEnd),
          keyword: normalized.keyword,
          canonicalKeyword: canonical,
          args: args,
        );
    }
    return null;
  }

  _SwitchBranches _parseSwitchBranches(ActionBlock body) {
    final layout = analyzeAttachedSwitchBody(body);
    if (layout.issues.isNotEmpty) {
      final issue = layout.issues.first;
      final start = issue.expression.sourceSpan.start;
      throw ActionParseException(
        code: issue.code,
        sourceSpan: characterSpans
            ? ActionSourceSpan(
                start: start,
                end: start + issue.source.runes.length,
              )
            : _characterSpan(start, start + issue.source.length),
        message: '${issue.code}: ${issue.source}',
      );
    }
    return _SwitchBranches(
      cases: [
        for (final segment in layout.segments)
          if (segment.branch case final ActionControlCaseExpr branch) branch,
      ],
      defaultCase: [
        for (final segment in layout.segments)
          if (segment.branch case final ActionControlDefaultExpr branch) branch,
      ].firstOrNull,
    );
  }

  ActionExpr? _parseCall(String text, int start) {
    final attached = _splitAttachedBlock(text, scope: _scope(start));
    if (attached != null) {
      final head = _trimWithOffsets(attached.head, start);
      final parsed = _parseCallee(head.text, scope: _scope(head.start));
      if (parsed == null) {
        return null;
      }
      final args = _parseArguments(
        parsed.payload,
        head.start + parsed.payloadStart,
        digitRuleTarget: parsed.name == 'call',
      );
      final blockSource = text.substring(
        attached.openIndex,
        attached.closeIndex + 1,
      );
      args.add(
        ActionPositionalArgument(
          _contextualCodeblockCandidate(
            source: blockSource,
            start: start + attached.openIndex,
            syntax: ActionContextualBlockSyntax.attached,
          ),
        ),
      );
      return ActionCallExpr(
        source: text,
        sourceSpan: _span(start, start + text.length),
        name: parsed.name,
        sourceMethod: parsed.sourceMethod,
        args: args,
        trailingBlockArg: true,
        trailingBlockSourceSpan: _span(
          start + attached.openIndex,
          start + attached.closeIndex + 1,
        ),
      );
    }

    final parsed = _parseCallee(text, scope: _scope(start));
    if (parsed == null) {
      return null;
    }
    final args = _parseArguments(
      parsed.payload,
      start + parsed.payloadStart,
      digitRuleTarget: parsed.name == 'call',
    );
    final transaction = _recognitionTransactionExpr(
      name: parsed.name,
      args: args,
      source: text,
      sourceSpan: _span(start, start + text.length),
    );
    if (transaction != null) {
      return transaction;
    }
    return ActionCallExpr(
      source: text,
      sourceSpan: _span(start, start + text.length),
      name: parsed.name,
      sourceMethod: parsed.sourceMethod,
      args: args,
    );
  }

  ActionExpr? _recognitionTransactionExpr({
    required String name,
    required List<ActionArgument> args,
    required String source,
    required ActionSourceSpan sourceSpan,
  }) {
    String? bareName(ActionArgument argument) {
      if (argument case ActionPositionalArgument(
        value: ActionVariableExpr(:final name),
      )) {
        return name;
      }
      return null;
    }

    Never invalid() => throw FormatException(
      'LINKEDSPEC_RECOGNITION_TRANSACTION_ERROR:'
      'recognition_static_form_required:$name',
    );

    Never invalidObservationTarget() => throw const FormatException(
      'source_location_recursive_observation_target',
    );

    Never invalidObservationOperand() => throw const FormatException(
      'source_location_recursive_observation_operand',
    );

    switch (name) {
      case 'recognition_checkpoint':
        if (args.isNotEmpty) {
          invalid();
        }
        return ActionRecognitionCheckpointExpr(
          source: source,
          sourceSpan: sourceSpan,
        );
      case 'recognize_once':
        if (args.length != 2) {
          invalid();
        }
        final token = bareName(args.first);
        final operand = args.last;
        if (token == null ||
            operand is! ActionPositionalArgument ||
            operand.value is! ActionCallExpr) {
          invalid();
        }
        final call = operand.value as ActionCallExpr;
        if (call.name != 'call' ||
            call.sourceMethod != 'call' ||
            call.args.length != 1) {
          invalid();
        }
        final rule = bareName(call.args.single);
        if (rule == null) {
          invalid();
        }
        return ActionRecognizeOnceExpr(
          source: source,
          sourceSpan: sourceSpan,
          token: token,
          rule: rule,
        );
      case 'recognition_commit':
      case 'recognition_rollback':
        if (args.length != 1) {
          invalid();
        }
        final token = bareName(args.single);
        if (token == null) {
          invalid();
        }
        return name == 'recognition_commit'
            ? ActionRecognitionCommitExpr(
                source: source,
                sourceSpan: sourceSpan,
                token: token,
              )
            : ActionRecognitionRollbackExpr(
                source: source,
                sourceSpan: sourceSpan,
                token: token,
              );
      case 'observe_recognition':
        if (args.isEmpty || bareName(args.first) == null) {
          invalidObservationTarget();
        }
        if (args.length != 2) {
          invalidObservationOperand();
        }
        final operand = args.last;
        if (operand is! ActionPositionalArgument ||
            operand.value is! ActionCallExpr) {
          invalidObservationOperand();
        }
        final call = operand.value as ActionCallExpr;
        if (call.name != 'call' ||
            call.sourceMethod != 'call' ||
            call.args.length != 1) {
          invalidObservationOperand();
        }
        final rule = bareName(call.args.single);
        if (rule == null) {
          invalidObservationOperand();
        }
        return ActionObserveRecognitionExpr(
          source: source,
          sourceSpan: sourceSpan,
          target: bareName(args.first)!,
          rule: rule,
        );
      default:
        return null;
    }
  }

  ActionValueAccessExpr? _parseValueAccess(String text, int start) {
    final state = _ScanState(_scope(start));
    for (var index = 0; index < text.length; index += 1) {
      final ch = text[index];
      if (index > 0 && state.isTopLevel && ch == '[') {
        final prefix = _trimWithOffsets(text.substring(0, index), start);
        // Keep grouped-postfix reconciliation with its existing owner.
        if (!prefix.text.startsWith('(')) {
          final receiver =
              _parseCall(prefix.text, prefix.start) ??
              _child(prefix.text, prefix.start).parseExpression();
          if (receiver is ActionCallExpr ||
              receiver is ActionFluentChainExpr ||
              receiver is ActionArrayLiteralExpr ||
              receiver is ActionHashLiteralExpr ||
              receiver is ActionBlockValueExpr ||
              receiver is ActionValueAccessExpr) {
            final segments = _parseAccessSegments(text, index, start);
            if (segments != null && segments.isNotEmpty) {
              return ActionValueAccessExpr(
                source: text,
                sourceSpan: _span(start, start + text.length),
                receiver: receiver,
                segments: segments,
              );
            }
          }
        }
      }
      _consumeScanChar(state, text, index, ch);
    }
    return null;
  }

  ActionExpr? _parseVariableOrAccess(String text, int start) {
    final match = RegExp(r'^\$?([A-Za-z_]\w*)').firstMatch(text);
    if (match == null) {
      return null;
    }
    final name = match[1]!;
    var pos = match[0]!.length;
    while (pos < text.length && text[pos].trim().isEmpty) {
      pos += 1;
    }
    if (pos == text.length) {
      return ActionVariableExpr(
        source: text,
        sourceSpan: _span(start, start + text.length),
        name: name,
      );
    }
    if (text[pos] != '[') {
      return null;
    }
    final segments = _parseAccessSegments(text, pos, start);
    if (segments == null || segments.isEmpty) {
      return null;
    }
    if (segments.length == 1 && segments.single is ActionIndexAccessSegment) {
      return ActionIndexedVarExpr(
        source: text,
        sourceSpan: _span(start, start + text.length),
        name: name,
        index: (segments.single as ActionIndexAccessSegment).expr,
      );
    }
    return ActionNestedAccessExpr(
      source: text,
      sourceSpan: _span(start, start + text.length),
      base: name,
      segments: segments,
    );
  }

  List<ActionAccessSegment>? _parseAccessSegments(
    String text,
    int pos,
    int start,
  ) {
    final segments = <ActionAccessSegment>[];
    while (pos < text.length) {
      while (pos < text.length && text[pos].trim().isEmpty) {
        pos += 1;
      }
      if (pos == text.length) {
        return segments;
      }
      if (text[pos] != '[') {
        return null;
      }
      final close = _findMatchingDelimiter(
        text,
        pos,
        '[',
        ']',
        scope: _scope(start),
      );
      if (close == null) {
        return null;
      }
      final payload = text.substring(pos + 1, close);
      final trimmed = _trimWithOffsets(payload, start + pos + 1);
      final expr = _child(trimmed.text, trimmed.start).parseExpression();
      final segmentSource = text.substring(pos, close + 1);
      final segmentSpan = _span(start + pos, start + close + 1);
      if (expr is ActionStringLiteralExpr) {
        segments.add(
          ActionKeyAccessSegment(
            value: expr.value,
            source: segmentSource,
            sourceSpan: segmentSpan,
          ),
        );
      } else {
        segments.add(
          ActionIndexAccessSegment(
            expr: expr,
            source: segmentSource,
            sourceSpan: segmentSpan,
          ),
        );
      }
      pos = close + 1;
    }
    return segments;
  }

  ({String base, List<ActionWritePathSegment> segments})?
  _parseNestedWriteTarget(_TextSpan left) {
    final open = left.text.indexOf('[');
    if (open < 0) {
      return null;
    }
    final rootPrefix = left.text.substring(0, open).trimRight();
    if (!_isIdentifier(rootPrefix)) {
      final message = rootPrefix == '{}'
          ? 'nested write root must be a bare identifier'
          : 'nested write root must remain a bare identifier';
      _nestedWriteSyntaxError(
        code: 'nested_write_root_not_addressable',
        start: left.start,
        end: left.start + rootPrefix.length,
        message: message,
      );
    }
    if (_nestedWriteReservedRoots.contains(rootPrefix)) {
      _nestedWriteSyntaxError(
        code: 'nested_write_root_reserved',
        start: left.start,
        end: left.start + rootPrefix.length,
        message: "nested write root '$rootPrefix' is reserved",
      );
    }

    final segments = <ActionWritePathSegment>[];
    var pos = open;
    while (pos < left.text.length) {
      while (pos < left.text.length && left.text[pos].trim().isEmpty) {
        pos += 1;
      }
      if (pos == left.text.length) {
        break;
      }
      if (left.text[pos] != '[') {
        _nestedWriteSyntaxError(
          code: 'nested_write_root_not_addressable',
          start: left.start,
          end: left.end,
          message: 'nested write root must remain a bare identifier',
        );
      }
      final close = _findMatchingDelimiter(
        left.text,
        pos,
        '[',
        ']',
        scope: _scope(left.start),
      );
      if (close == null) {
        _nestedWriteSyntaxError(
          code: 'nested_write_segment_unclosed',
          start: left.start + pos,
          end: left.end,
          message: 'nested write segment is missing its closing bracket',
        );
      }
      final payload = left.text.substring(pos + 1, close);
      final trimmed = _trimWithOffsets(payload, left.start + pos + 1);
      if (trimmed.text.isEmpty) {
        _nestedWriteSyntaxError(
          code: 'nested_write_segment_empty',
          start: left.start + pos,
          end: left.start + close + 1,
          message: 'nested write segment may not be empty',
        );
      }
      final expression = _child(
        trimmed.text,
        trimmed.start,
        characterSpans: true,
      ).parseExpression();
      if (expression is ActionRawExpr) {
        _nestedWriteSyntaxError(
          code: 'nested_write_segment_expression_invalid',
          start: trimmed.start,
          end: trimmed.end,
          message: 'segment must be one balanced ActionIR value expression',
        );
      }
      segments.add(
        ActionWritePathSegment(
          source: trimmed.text,
          sourceSpan: _characterSpan(trimmed.start, trimmed.end),
          expression: expression,
        ),
      );
      pos = close + 1;
    }
    return (base: rootPrefix, segments: List.unmodifiable(segments));
  }

  Never _nestedWriteSyntaxError({
    required String code,
    required int start,
    required int end,
    required String message,
  }) {
    throw ActionParseException(
      code: code,
      sourceSpan: _characterSpan(start, end),
      message: message,
    );
  }

  ActionExpr? _parseAssignment(String text, int start) {
    final appendIndex = _findTopLevelToken(text, '+=', scope: _scope(start));
    if (appendIndex != null) {
      final left = text.substring(0, appendIndex).trim();
      if (!_isIdentifier(left)) {
        return null;
      }
      final value = _trimWithOffsets(
        text.substring(appendIndex + 2),
        start + appendIndex + 2,
      );
      return ActionAssignArrayAppendExpr(
        source: text,
        sourceSpan: _span(start, start + text.length),
        name: left,
        value: _child(value.text, value.start).parseExpression(),
      );
    }

    final eqIndex =
        _findTopLevelAssignmentEquals(text, scope: _scope(start)) ??
        _findUnclosedNestedWriteAssignmentEquals(text, scope: _scope(start));
    if (eqIndex == null) {
      return null;
    }
    final left = _trimWithOffsets(text.substring(0, eqIndex), start);
    if (left.text.isEmpty) {
      return null;
    }
    final right = _trimWithOffsets(
      text.substring(eqIndex + 1),
      start + eqIndex + 1,
    );
    final nestedTarget = _parseNestedWriteTarget(left);
    if (nestedTarget != null) {
      final value = _child(
        right.text,
        right.start,
        characterSpans: true,
      ).parseExpression();
      return ActionAssignNestedAccessExpr(
        source: text,
        sourceSpan: _characterSpan(start, start + text.length),
        base: nestedTarget.base,
        segments: nestedTarget.segments,
        value: value,
      );
    }
    final value = _child(right.text, right.start).parseExpression();
    if (_isIdentifier(left.text)) {
      if (value case ActionCallExpr(
        name: 'parse_job',
        sourceMethod: 'parse_job',
        :final args,
      )) {
        if (args.length != 2 ||
            args[0] is! ActionPositionalArgument ||
            args[1] is! ActionPositionalArgument) {
          _stagedParseJobInvalid('staged_parse_job_options_required');
        }
        final textPlan = _parseStagedParseJobTextPlan(args[0].value);
        final options = _parseStagedParseJobOptions(args[1].value);
        return ActionStagedParseJobExpr(
          source: text,
          sourceSpan: _span(start, start + text.length),
          target: left.text,
          textPlan: textPlan,
          options: options,
        );
      }
      if (value case ActionCallExpr(
        name: 'dispatch_span',
        sourceMethod: 'dispatch_span',
        :final args,
      )) {
        Never invalid(String code) => throw FormatException(
          'LINKEDSPEC_PROGRESSIVE_SPAN_DISPATCH_ERROR:$code',
        );

        final parserId = switch (args.firstOrNull) {
          ActionPositionalArgument(
            value: ActionStringLiteralExpr(:final value),
          ) =>
            value,
          _ => invalid('progressive_parser_identity_literal_required'),
        };
        if (!RegExp(
          r'^[a-z][a-z0-9]*(?:[._:-][a-z0-9]+)*$',
        ).hasMatch(parserId)) {
          invalid('progressive_parser_identity_invalid');
        }
        final topRule = switch (args.length > 1 ? args[1] : null) {
          ActionPositionalArgument(
            value: ActionStringLiteralExpr(:final value),
          ) =>
            value,
          _ => invalid('progressive_top_rule_literal_required'),
        };
        if (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(topRule)) {
          invalid('progressive_top_rule_invalid');
        }
        final span = switch (args.length > 2 ? args[2] : null) {
          ActionPositionalArgument(value: ActionVariableExpr(:final name))
              when args.length == 3 =>
            name,
          _ => invalid('progressive_span_binding_required'),
        };
        return ActionProgressiveDispatchSpanExpr(
          source: text,
          sourceSpan: _span(start, start + text.length),
          target: left.text,
          parserId: parserId,
          topRule: topRule,
          span: span,
        );
      }
      return ActionAssignScalarExpr(
        source: text,
        sourceSpan: _span(start, start + text.length),
        name: left.text,
        value: value,
      );
    }
    return null;
  }

  ActionExpr? _parseFluentChain(String text, int start) {
    final segments = _splitTopLevelFluentSegments(text, scope: _scope(start));
    if (segments.length <= 1) {
      return null;
    }
    var receiverEnd = segments.first.end;
    final reversedCalls = <ActionFluentCall>[];
    // Keep every contiguous method in one chain for existing arity preflight.
    // A segment ending in brackets belongs to the recursively parsed receiver.
    for (var index = segments.length - 1; index >= 1; index -= 1) {
      final segment = segments[index];
      final call = _parseFluentCallSegment(
        segment.text,
        start + segment.start,
        start + segment.end,
        allowBareIdentifier: index == segments.length - 1,
      );
      if (call == null) {
        // A bare intermediate method must not become a final alias when its
        // prefix is reparsed. Only indexed values need this receiver fallback.
        if (!segment.text.endsWith(']')) {
          return ActionRawExpr(
            source: text,
            sourceSpan: _span(start, start + text.length),
            reason: 'invalid_fluent_chain',
          );
        }
        receiverEnd = segment.end;
        break;
      }
      reversedCalls.add(call);
    }
    if (reversedCalls.isEmpty) {
      return ActionRawExpr(
        source: text,
        sourceSpan: _span(start, start + text.length),
        reason: 'invalid_fluent_chain',
      );
    }
    final prefix = _trimWithOffsets(text.substring(0, receiverEnd), start);
    final receiver = _child(prefix.text, prefix.start).parseExpression();
    if (receiver is ActionRawExpr && receiverEnd != segments.first.end) {
      return ActionRawExpr(
        source: text,
        sourceSpan: _span(start, start + text.length),
        reason: 'invalid_fluent_chain',
      );
    }
    return ActionFluentChainExpr(
      source: text,
      sourceSpan: _span(start, start + text.length),
      receiver: receiver,
      calls: reversedCalls.reversed.toList(),
    );
  }

  /// Parse the one reserved v1 bang-method surface without widening ordinary
  /// identifiers or fluent calls to accept `!`.
  ActionExpr? _parseReceiverMutationChain(String text, int start) {
    final functionForm = RegExp(r'^map_leaves!\s*\(').firstMatch(text);
    if (functionForm != null) {
      _receiverMutationSyntaxError(
        code: 'bang_method_function_form_invalid',
        start: start,
        end: start + 'map_leaves!'.length,
        message:
            'map_leaves! is receiver-only; use '
            'binding.map_leaves!() { ... }',
      );
    }

    final segments = _splitTopLevelFluentSegments(text, scope: _scope(start));
    if (segments.length <= 1) {
      return null;
    }
    final bangPattern = RegExp(r'^([A-Za-z_][A-Za-z0-9_]*)(\s*)(!+)');
    int? mutationIndex;
    RegExpMatch? bangMatch;
    for (var index = 1; index < segments.length; index += 1) {
      final match = bangPattern.firstMatch(segments[index].text);
      if (match != null) {
        mutationIndex = index;
        bangMatch = match;
        break;
      }
    }
    if (mutationIndex == null || bangMatch == null) {
      return null;
    }

    final mutationSegment = segments[mutationIndex];
    var dot = mutationSegment.start - 1;
    while (dot >= 0 && text[dot].trim().isEmpty) {
      dot -= 1;
    }
    if (dot < 0 || text[dot] != '.') {
      return null;
    }
    final receiverText = _trimWithOffsets(text.substring(0, dot), start);
    final method = bangMatch.group(1)!;
    final separatingWhitespace = bangMatch.group(2)!;
    final bangs = bangMatch.group(3)!;
    final methodStart = start + mutationSegment.start;
    final methodEnd = methodStart + method.length;
    final bangStart = methodEnd + separatingWhitespace.length;
    final bangEnd = bangStart + bangs.length;
    final sourceMethod = '$method$separatingWhitespace$bangs';

    if (method != 'map_leaves') {
      _receiverMutationSyntaxError(
        code: 'bang_method_unknown',
        start: methodStart,
        end: bangEnd,
        message: "unsupported bang method '$sourceMethod'",
      );
    }
    if (separatingWhitespace.isNotEmpty) {
      _receiverMutationSyntaxError(
        code: 'bang_method_suffix_invalid',
        start: methodStart,
        end: bangEnd,
        message: 'the bang suffix must immediately follow map_leaves',
      );
    }
    if (bangs.length != 1) {
      _receiverMutationSyntaxError(
        code: 'bang_method_suffix_invalid',
        start: methodStart,
        end: bangEnd,
        message: 'map_leaves! accepts exactly one bang suffix',
      );
    }
    if (!_isIdentifier(receiverText.text)) {
      _receiverMutationSyntaxError(
        code: 'receiver_mutation_receiver_not_addressable',
        start: receiverText.start,
        end: receiverText.end,
        message:
            'receiver mutation requires one bare uniform-binding identifier',
      );
    }
    if (_nestedWriteReservedRoots.contains(receiverText.text)) {
      _receiverMutationSyntaxError(
        code: 'receiver_mutation_receiver_reserved',
        start: receiverText.start,
        end: receiverText.end,
        message:
            "receiver mutation cannot target reserved binding '${receiverText.text}'",
      );
    }

    final mutationText = mutationSegment.text;
    var cursor = bangMatch.end;
    while (cursor < mutationText.length &&
        mutationText[cursor].trim().isEmpty) {
      cursor += 1;
    }
    final argsOpen = cursor;
    if (argsOpen >= mutationText.length || mutationText[argsOpen] != '(') {
      _receiverMutationSyntaxError(
        code: 'map_leaves_mutation_arguments_invalid',
        start: methodStart + argsOpen,
        end: methodStart + argsOpen,
        message: 'map_leaves! expects empty parentheses before its callback',
      );
    }
    final argsClose = _findMatchingDelimiter(
      mutationText,
      argsOpen,
      '(',
      ')',
      scope: _scope(methodStart),
    );
    if (argsClose == null) {
      _receiverMutationSyntaxError(
        code: 'map_leaves_mutation_arguments_invalid',
        start: methodStart + argsOpen,
        end: start + mutationSegment.end,
        message: 'map_leaves! expects empty parentheses before its callback',
      );
    }
    if (mutationText.substring(argsOpen + 1, argsClose).trim().isNotEmpty) {
      _receiverMutationSyntaxError(
        code: 'map_leaves_mutation_arguments_invalid',
        start: methodStart + argsOpen,
        end: methodStart + argsClose + 1,
        message: 'map_leaves! expects empty parentheses before its callback',
      );
    }
    cursor = argsClose + 1;
    while (cursor < mutationText.length &&
        mutationText[cursor].trim().isEmpty) {
      cursor += 1;
    }
    if (cursor >= mutationText.length || mutationText[cursor] != '{') {
      _receiverMutationSyntaxError(
        code: 'map_leaves_mutation_callback_missing',
        start: methodStart,
        end: methodStart + cursor,
        message: 'map_leaves! requires one immediate trailing callback block',
      );
    }
    final callbackOpen = cursor;
    final callbackClose = _findMatchingDelimiter(
      mutationText,
      callbackOpen,
      '{',
      '}',
      scope: _scope(methodStart),
    );
    if (callbackClose == null ||
        mutationText.substring(callbackClose + 1).trim().isNotEmpty) {
      _receiverMutationSyntaxError(
        code: 'map_leaves_mutation_callback_missing',
        start: methodStart,
        end: start + mutationSegment.end,
        message: 'map_leaves! requires one immediate trailing callback block',
      );
    }
    final callbackBodyStart = methodStart + callbackOpen + 1;
    final callbackBodySource = mutationText.substring(
      callbackOpen + 1,
      callbackClose,
    );
    final callbackBody = _child(
      callbackBodySource,
      callbackBodyStart,
      characterSpans: true,
    ).parseBlock();

    final continuation = <ActionReceiverMutationContinuationCall>[];
    for (var index = mutationIndex + 1; index < segments.length; index += 1) {
      final segment = segments[index];
      final continuationBang = bangPattern.firstMatch(segment.text);
      if (continuationBang != null) {
        final continuationStart = start + segment.start;
        _receiverMutationSyntaxError(
          code: 'receiver_mutation_continuation_bang_invalid',
          start: continuationStart,
          end: continuationStart + continuationBang.end,
          message:
              'a receiver-mutation chain continuation must use an existing '
              'non-bang fluent call',
        );
      }
      final segmentStart = start + segment.start;
      final continuationParser = _child(
        segment.text,
        segmentStart,
        characterSpans: true,
      );
      final parsed = continuationParser._parseFluentCallSegment(
        segment.text,
        segmentStart,
        start + segment.end,
        allowBareIdentifier: false,
      );
      final attached = _splitAttachedBlock(
        segment.text,
        scope: _scope(segmentStart),
      );
      final head = _trimWithOffsets(
        attached?.head ?? segment.text,
        segmentStart,
      );
      final callee = _parseCallee(head.text, scope: _scope(head.start));
      final open = _findTopLevelOpenParen(head.text, scope: _scope(head.start));
      final close = open == null
          ? null
          : _findMatchingDelimiter(
              head.text,
              open,
              '(',
              ')',
              scope: _scope(head.start),
            );
      if (parsed == null || callee == null || open == null || close == null) {
        return ActionRawExpr(
          source: text,
          sourceSpan: _characterSpan(start, start + text.length),
          reason: 'invalid_receiver_mutation_continuation',
        );
      }
      continuation.add(
        ActionReceiverMutationContinuationCall(
          source: segment.text,
          sourceSpan: _characterSpan(segmentStart, start + segment.end),
          method: parsed.method,
          sourceMethod: parsed.sourceMethod ?? parsed.method,
          argsSource: head.text.substring(open + 1, close),
          argsSpan: _characterSpan(head.start + open + 1, head.start + close),
          args: parsed.args,
        ),
      );
    }

    return ActionReceiverMutationChainExpr(
      source: text,
      sourceSpan: _characterSpan(start, start + text.length),
      receiver: ActionReceiverMutationBindingReference(
        source: receiverText.text,
        sourceSpan: _characterSpan(receiverText.start, receiverText.end),
        name: receiverText.text,
      ),
      mutation: ActionReceiverMutationCall(
        source: mutationText,
        sourceSpan: _characterSpan(methodStart, start + mutationSegment.end),
        method: 'map_leaves',
        sourceMethod: 'map_leaves!',
        methodSpan: _characterSpan(methodStart, bangEnd),
        argsSpan: _characterSpan(
          methodStart + argsOpen,
          methodStart + argsClose + 1,
        ),
        callback: ActionReceiverMutationCallback(
          source: mutationText.substring(callbackOpen, callbackClose + 1),
          sourceSpan: _characterSpan(
            methodStart + callbackOpen,
            methodStart + callbackClose + 1,
          ),
          body: callbackBody,
        ),
      ),
      continuation: List.unmodifiable(continuation),
    );
  }

  Never _receiverMutationSyntaxError({
    required String code,
    required int start,
    required int end,
    required String message,
  }) {
    throw ActionParseException(
      code: code,
      sourceSpan: _characterSpan(start, end),
      message: message,
    );
  }

  ActionFluentCall? _parseFluentCallSegment(
    String text,
    int start,
    int end, {
    required bool allowBareIdentifier,
  }) {
    final parsed = _parseCallee(text, scope: _scope(start));
    if (parsed != null) {
      return ActionFluentCall(
        method: parsed.name,
        sourceMethod: parsed.sourceMethod,
        args: _parseArguments(parsed.payload, start + parsed.payloadStart),
        source: text,
        sourceSpan: _span(start, end),
      );
    }
    final bare = text.trim();
    if (allowBareIdentifier && _isIdentifier(bare)) {
      return ActionFluentCall(
        method: bare,
        sourceMethod: bare,
        args: const [],
        source: text,
        sourceSpan: _span(start, end),
      );
    }
    final attached = _splitAttachedBlock(text, scope: _scope(start));
    if (attached == null) {
      return null;
    }
    final head = _trimWithOffsets(attached.head, start);
    final headCall = _parseCallee(head.text, scope: _scope(head.start));
    if (headCall == null) {
      return null;
    }
    final args = _parseArguments(
      headCall.payload,
      head.start + headCall.payloadStart,
    );
    final blockSource = text.substring(
      attached.openIndex,
      attached.closeIndex + 1,
    );
    args.add(
      ActionPositionalArgument(
        _contextualCodeblockCandidate(
          source: blockSource,
          start: start + attached.openIndex,
          syntax: ActionContextualBlockSyntax.attached,
        ),
      ),
    );
    return ActionFluentCall(
      method: headCall.name,
      sourceMethod: headCall.sourceMethod,
      args: args,
      source: text,
      sourceSpan: _span(start, end),
      trailingBlockArg: true,
      receiverTrailingBlockArg: true,
      trailingBlockSourceSpan: _span(
        start + attached.openIndex,
        start + attached.closeIndex + 1,
      ),
    );
  }

  List<ActionArgument> _parseArguments(
    String payload,
    int start, {
    bool digitRuleTarget = false,
  }) {
    final args = <ActionArgument>[];
    for (final part in _splitTopLevelCsv(
      payload,
      start,
      scope: _scope(start),
    )) {
      if (part.text.trim().isEmpty) {
        continue;
      }
      if (digitRuleTarget &&
          args.isEmpty &&
          _isDigit(part.text[0]) &&
          isRuleLabel(part.text)) {
        args.add(
          ActionPositionalArgument(
            ActionVariableExpr(
              source: part.text,
              sourceSpan: _span(part.start, part.end),
              name: part.text,
            ),
          ),
        );
        continue;
      }
      final separator = _findTopLevelHashPairSeparator(
        part.text,
        scope: _scope(part.start),
      );
      if (separator != null && separator.token == ':') {
        final name = part.text.substring(0, separator.index).trim();
        if (_isIdentifier(name)) {
          final value = _trimWithOffsets(
            part.text.substring(separator.index + separator.length),
            part.start + separator.index + separator.length,
          );
          final expression = _child(value.text, value.start).parseExpression();
          args.add(
            ActionKeywordArgument(
              name: name,
              value: _parenthesizedCodeblockCandidate(expression, value.start),
            ),
          );
          continue;
        }
      }
      final parsedExpression = _child(part.text, part.start).parseExpression();
      final expression = _parenthesizedCodeblockCandidate(
        parsedExpression,
        part.start,
      );
      final keywordIndex = _findTopLevelAssignmentEquals(
        part.text,
        scope: _scope(part.start),
      );
      if (keywordIndex != null && expression is! ActionAssignScalarExpr) {
        final name = part.text.substring(0, keywordIndex).trim();
        if (_isIdentifier(name)) {
          final value = _trimWithOffsets(
            part.text.substring(keywordIndex + 1),
            part.start + keywordIndex + 1,
          );
          args.add(
            ActionKeywordArgument(
              name: name,
              value: _child(value.text, value.start).parseExpression(),
            ),
          );
          continue;
        }
      }
      args.add(ActionPositionalArgument(expression));
    }
    return args;
  }

  ActionRawExpr _raw(_TextSpan text, String reason) {
    return ActionRawExpr(
      source: text.text,
      sourceSpan: _span(text.start, text.end),
      reason: reason,
    );
  }

  ActionExpr _parenthesizedCodeblockCandidate(
    ActionExpr expression,
    int start,
  ) {
    if (expression is! ActionBlockValueExpr) {
      return expression;
    }
    return _contextualCodeblockCandidate(
      source: expression.source,
      start: start,
      syntax: ActionContextualBlockSyntax.parenthesized,
    );
  }

  ActionContextualCodeblockCandidateExpr _contextualCodeblockCandidate({
    required String source,
    required int start,
    required ActionContextualBlockSyntax syntax,
  }) {
    final bodySource = source.substring(1, source.length - 1);
    final bodyStart = start + 1;
    return ActionContextualCodeblockCandidateExpr(
      source: source,
      sourceSpan: _characterSpan(start, start + source.length),
      syntax: syntax,
      version: 1,
      signature: const CallableSignature(
        kind: 'callable_signature',
        version: 1,
        positionalParams: [],
        restParam: null,
        minArity: 0,
        maxArity: 0,
      ),
      bodySource: bodySource,
      bodyAst: _child(bodySource, bodyStart, characterSpans: true).parseBlock(),
      bodySpan: _characterSpan(bodyStart, start + source.length - 1),
    );
  }
}

Never _stagedParseJobInvalid(String code) =>
    throw FormatException('LINKEDSPEC_STAGED_AST_ENRICHMENT_ERROR:$code');

String? _stagedLiteralString(ActionExpr expr) {
  return switch (expr) {
    ActionStringLiteralExpr(:final value) => value,
    _ => null,
  };
}

ActionStagedParseJobOptions _parseStagedParseJobOptions(ActionExpr expr) {
  if (expr is! ActionCallExpr ||
      expr.name != 'hash' ||
      expr.args.isEmpty ||
      expr.args.length.isOdd) {
    _stagedParseJobInvalid('staged_parse_job_options_required');
  }
  const allowed = <String>{
    'node_kind',
    'payload_kind',
    'spec',
    'top',
    'result_policy',
    'into',
    'on_error',
    'required_capabilities',
  };
  final values = <String, ActionExpr>{};
  for (var index = 0; index < expr.args.length; index += 2) {
    final keyArgument = expr.args[index];
    final valueArgument = expr.args[index + 1];
    final key = keyArgument is ActionPositionalArgument
        ? _stagedLiteralString(keyArgument.value)
        : null;
    if (key == null) {
      _stagedParseJobInvalid('staged_parse_job_options_required');
    }
    if (!allowed.contains(key)) {
      _stagedParseJobInvalid('staged_parse_job_option_unknown');
    }
    if (valueArgument is! ActionPositionalArgument || values.containsKey(key)) {
      _stagedParseJobInvalid('staged_parse_job_options_required');
    }
    values[key] = valueArgument.value;
  }

  String requiredString(String name) {
    final value = values[name];
    final literal = value == null ? null : _stagedLiteralString(value);
    if (literal == null) {
      _stagedParseJobInvalid('staged_parse_job_options_required');
    }
    return literal;
  }

  String? optionalString(String name) {
    final value = values[name];
    if (value == null) {
      return null;
    }
    final literal = _stagedLiteralString(value);
    if (literal == null) {
      _stagedParseJobInvalid('staged_parse_job_options_required');
    }
    return literal;
  }

  final nodeKind = requiredString('node_kind');
  final payloadKind = requiredString('payload_kind');
  final spec = requiredString('spec');
  final top = optionalString('top');
  final resultPolicy = requiredString('result_policy');
  final into = optionalString('into');
  final onError = requiredString('on_error');
  if (!_stagedIdentifierPattern.hasMatch(nodeKind) ||
      !_stagedIdentifierPattern.hasMatch(payloadKind)) {
    _stagedParseJobInvalid('staged_parse_job_options_required');
  }
  if (!_stagedParserIdentityPattern.hasMatch(spec)) {
    _stagedParseJobInvalid('staged_parser_identity_invalid');
  }
  if (top != null && !_stagedFieldPattern.hasMatch(top)) {
    _stagedParseJobInvalid('staged_top_rule_invalid');
  }
  if (!const <String>{
    'replace_marker',
    'replace_field',
    'sibling_field',
    'append_child',
  }.contains(resultPolicy)) {
    _stagedParseJobInvalid('staged_result_policy_invalid');
  }
  if (!const <String>{
    'fail',
    'keep_text',
    'diagnostic_node',
  }.contains(onError)) {
    _stagedParseJobInvalid('staged_failure_policy_invalid');
  }
  final targetIsValid = into != null && _stagedFieldPattern.hasMatch(into);
  if ((resultPolicy == 'replace_marker' && into != null) ||
      (resultPolicy != 'replace_marker' && !targetIsValid)) {
    _stagedParseJobInvalid('staged_result_target_invalid');
  }

  final requiredCapabilities = <String>[];
  final capabilityExpr = values['required_capabilities'];
  if (capabilityExpr != null) {
    if (capabilityExpr is! ActionCallExpr || capabilityExpr.name != 'array') {
      _stagedParseJobInvalid('staged_parse_job_options_required');
    }
    final seen = <String>{};
    for (final argument in capabilityExpr.args) {
      final capability = argument is ActionPositionalArgument
          ? _stagedLiteralString(argument.value)
          : null;
      if (capability == null ||
          !_stagedParserIdentityPattern.hasMatch(capability) ||
          !seen.add(capability)) {
        _stagedParseJobInvalid('staged_parse_job_options_required');
      }
    }
    requiredCapabilities.addAll(seen.toList()..sort());
  }

  return ActionStagedParseJobOptions(
    nodeKind: nodeKind,
    payloadKind: payloadKind,
    spec: spec,
    top: top,
    resultPolicy: resultPolicy,
    into: into,
    onError: onError,
    requiredCapabilities: requiredCapabilities,
  );
}

ActionStagedParseJobDirectTextPlan? _parseStagedDirectTextPlan(
  ActionExpr expr,
) {
  if (expr is! ActionCallExpr) {
    return null;
  }
  if (const <String>{'entry_text', 'match_text'}.contains(expr.name)) {
    if (expr.args.isNotEmpty) {
      _stagedParseJobInvalid('staged_source_provenance_invalid');
    }
    return ActionStagedParseJobDirectTextPlan(source: expr.name);
  }
  if (const <String>{'entry_group', 'match_group'}.contains(expr.name)) {
    if (expr.args.length != 1 ||
        expr.args.single is! ActionPositionalArgument) {
      _stagedParseJobInvalid('staged_source_provenance_invalid');
    }
    final indexExpr = expr.args.single.value;
    if (indexExpr is! ActionNumberLiteralExpr ||
        !indexExpr.value.isFinite ||
        indexExpr.value < 0 ||
        indexExpr.value != indexExpr.value.truncateToDouble()) {
      _stagedParseJobInvalid('staged_source_provenance_invalid');
    }
    return ActionStagedParseJobDirectTextPlan(
      source: expr.name,
      index: indexExpr.value.toInt(),
    );
  }
  return null;
}

ActionStagedParseJobTextPlan _parseStagedParseJobTextPlan(ActionExpr expr) {
  final direct = _parseStagedDirectTextPlan(expr);
  if (direct != null) {
    return ActionStagedParseJobDirectSpanPlan(
      source: direct.source,
      index: direct.index,
    );
  }
  if (expr is! ActionCallExpr || expr.name != 'cat' || expr.args.isEmpty) {
    _stagedParseJobInvalid('staged_source_provenance_invalid');
  }
  final segments = <ActionStagedParseJobDirectTextPlan>[];
  for (final argument in expr.args) {
    if (argument is! ActionPositionalArgument) {
      _stagedParseJobInvalid('staged_source_provenance_invalid');
    }
    final nested = _parseStagedParseJobTextPlan(argument.value);
    switch (nested) {
      case ActionStagedParseJobDirectSpanPlan(:final source, :final index):
        segments.add(
          ActionStagedParseJobDirectTextPlan(source: source, index: index),
        );
      case ActionStagedParseJobDerivedTextPlan(segments: final nestedSegments):
        segments.addAll(nestedSegments);
    }
  }
  return ActionStagedParseJobDerivedTextPlan(segments: segments);
}

final _stagedIdentifierPattern = RegExp(r'^[a-z][a-z0-9_]*$');
final _stagedParserIdentityPattern = RegExp(
  r'^[a-z][a-z0-9]*(?:[._:-][a-z0-9]+)*$',
);
final _stagedFieldPattern = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');

final class _TextSpan {
  const _TextSpan({required this.text, required this.start, required this.end});

  final String text;
  final int start;
  final int end;
}

final class _AttachedBlock {
  const _AttachedBlock({
    required this.head,
    required this.body,
    required this.openIndex,
    required this.closeIndex,
  });

  final String head;
  final String body;
  final int openIndex;
  final int closeIndex;
}

final class _ParsedCallee {
  const _ParsedCallee({
    required this.name,
    required this.sourceMethod,
    required this.payload,
    required this.payloadStart,
  });

  final String name;
  final String sourceMethod;
  final String payload;
  final int payloadStart;
}

final class _ControlHead {
  const _ControlHead({required this.head, required this.keyword});

  final String head;
  final String keyword;
}

final class _SwitchBranches {
  const _SwitchBranches({this.cases = const [], this.defaultCase});

  final List<ActionControlCaseExpr> cases;
  final ActionControlDefaultExpr? defaultCase;
}

final class _Separator {
  const _Separator({
    required this.index,
    required this.length,
    required this.token,
  });

  final int index;
  final int length;
  final String token;
}

final class _CodeblockSignatureResult {
  const _CodeblockSignatureResult.valid(this.signature) : errorCode = null;

  const _CodeblockSignatureResult.invalid(this.errorCode) : signature = null;

  final CallableSignature? signature;
  final String? errorCode;
}

const _nestedWriteReservedRoots = <String>{
  'CAPTURE',
  'IINDEX',
  'IMATCH',
  'IMATCH_HASH',
  'IMATCH_LIST',
  'IPOS',
  'LINDEX',
  'LMATCH',
  'LMATCH_HASH',
  'LMATCH_LIST',
  'LSPOS',
  'STRING',
  'descr',
  'false',
  'info',
  'minfo',
  'null',
  'retv',
  'true',
  'undef',
};

const _reservedCodeblockParameters = <String>{
  'fn',
  'return',
  'I',
  'LS',
  'LE',
  'E',
  'EX',
  'IT',
  'LX',
  'STRING',
  'descr',
  'minfo',
  'LSPOS',
  'LEPOS',
  'LMATCH',
  'LSMATCH',
  'IMATCH',
  'IMATCH_LIST',
  'LMATCH_LIST',
  'IMATCH_HASH',
  'LMATCH_HASH',
  'SELF',
  'this',
  'ctx',
  'runtime_ctx',
};

_CodeblockSignatureResult _parseCodeblockSignature(String source) {
  final parts = source.isEmpty
      ? const <String>[]
      : source.split(',').map((part) => part.trim()).toList();
  if (parts.any((part) => part.isEmpty)) {
    return const _CodeblockSignatureResult.invalid('invalid_parameter');
  }

  final positional = <String>[];
  String? rest;
  final seen = <String>{};
  for (final (index, part) in parts.indexed) {
    late final String name;
    if (part.startsWith('...')) {
      if (index != parts.length - 1) {
        return const _CodeblockSignatureResult.invalid(
          'rest_parameter_must_be_final',
        );
      }
      final match = RegExp(
        r'^\.\.\.([A-Za-z_][A-Za-z0-9_]*)$',
      ).firstMatch(part);
      if (match == null) {
        return const _CodeblockSignatureResult.invalid(
          'invalid_rest_parameter',
        );
      }
      name = match[1]!;
      rest = name;
    } else {
      if (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(part)) {
        return const _CodeblockSignatureResult.invalid('invalid_parameter');
      }
      name = part;
      positional.add(name);
    }
    if (!seen.add(name)) {
      return const _CodeblockSignatureResult.invalid('duplicate_parameter');
    }
    if (_reservedCodeblockParameters.contains(name)) {
      return const _CodeblockSignatureResult.invalid('reserved_parameter');
    }
  }

  return _CodeblockSignatureResult.valid(
    CallableSignature(
      kind: 'callable_signature',
      version: 1,
      positionalParams: List.unmodifiable(positional),
      restParam: rest,
      minArity: positional.length,
      maxArity: rest == null ? positional.length : null,
    ),
  );
}

_TextSpan _trimWithOffsets(String text, int baseStart) {
  var leading = 0;
  while (leading < text.length && text[leading].trim().isEmpty) {
    leading += 1;
  }
  var trailing = text.length;
  while (trailing > leading && text[trailing - 1].trim().isEmpty) {
    trailing -= 1;
  }
  return _TextSpan(
    text: text.substring(leading, trailing),
    start: baseStart + leading,
    end: baseStart + trailing,
  );
}

String _unescapeString(String payload) {
  return payload.replaceAllMapped(
    RegExp(r'''\\([\\'"])'''),
    (match) => match[1]!,
  );
}

bool _outerDelimiterIsBalanced(
  String text,
  String open,
  String close, {
  _ActionScanScope? scope,
}) {
  if (!text.startsWith(open) || !text.endsWith(close)) {
    return false;
  }
  return _findMatchingDelimiter(text, 0, open, close, scope: scope) ==
      text.length - 1;
}

int? _findMatchingDelimiter(
  String text,
  int openIndex,
  String open,
  String close, {
  _ActionScanScope? scope,
}) {
  var depth = 0;
  final state = _ScanState(scope);
  for (var index = openIndex; index < text.length; index += 1) {
    final ch = text[index];
    if (_consumeLiteralOrComment(state, text, index, ch)) {
      continue;
    }
    if (ch == '"' || ch == "'") {
      state.quote = ch;
      continue;
    }
    if (ch == '/' && state.startsRegex(text, index)) {
      state.inRegex = true;
      continue;
    }
    if (ch == open) {
      depth += 1;
    } else if (ch == close) {
      depth -= 1;
      if (depth == 0) {
        return index;
      }
    }
  }
  return null;
}

List<_TextSpan> _splitTopLevelStatements(
  String text,
  int baseStart, {
  _ActionScanScope? scope,
}) {
  final pieces = <_TextSpan>[];
  final state = _ScanState(scope);
  var segmentStart = 0;
  void finish(int end) {
    final piece = _trimWithOffsets(
      text.substring(segmentStart, end),
      baseStart + segmentStart,
    );
    if (piece.text.isNotEmpty) pieces.add(piece);
  }

  for (var index = 0; index < text.length; index += 1) {
    final ch = text[index];
    if (ch == '#' && state.isTopLevel) {
      // Nested comments stay in the parent's source. Only the parser of
      // their own block should exclude them from statement source spans.
      finish(index);
      segmentStart = actionLineCommentEnd(text, index);
      index = segmentStart - 1;
      continue;
    }
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
    if (ch == '}' && state.isTopLevel) {
      final next = _nextNonWhitespaceIndex(text, index + 1);
      if (next != null && _startsAttachedBranchContinuation(text, next)) {
        finish(index + 1);
        segmentStart = next;
        index = next - 1;
        continue;
      }
    }
    final separator =
        state.isTopLevel && (ch == ';' || ch == '\n' || ch == '\r');
    if (!separator) {
      continue;
    }
    finish(index);
    segmentStart = index + 1;
  }
  finish(text.length);
  return pieces;
}

int? _nextNonWhitespaceIndex(String text, int start) {
  for (var index = start; index < text.length; index += 1) {
    if (text[index].trim().isNotEmpty) {
      return index;
    }
  }
  return null;
}

bool _startsAttachedBranchContinuation(String text, int index) {
  if (text.startsWith('.', index)) {
    final keyword = _nextNonWhitespaceIndex(text, index + 1);
    if (keyword == null || !text.startsWith('otherwise', keyword)) {
      return false;
    }
    final open = _nextNonWhitespaceIndex(text, keyword + 'otherwise'.length);
    return open != null && text[open] == '{';
  }
  for (final keyword in const [
    'elseif',
    'elif',
    'else',
    'otherwise',
    'case',
    'default',
  ]) {
    if (!text.startsWith(keyword, index)) {
      continue;
    }
    final end = index + keyword.length;
    if (end >= text.length) {
      return true;
    }
    final next = text[end];
    if (next.trim().isEmpty || next == '(' || next == '{') {
      return true;
    }
  }
  return false;
}

List<_TextSpan> _splitTopLevelCsv(
  String text,
  int baseStart, {
  _ActionScanScope? scope,
}) {
  return _splitTopLevelOn(text, baseStart, ',', scope: scope);
}

List<_TextSpan> _splitTopLevelOn(
  String text,
  int baseStart,
  String separator, {
  _ActionScanScope? scope,
}) {
  final pieces = <_TextSpan>[];
  final state = _ScanState(scope);
  var segmentStart = 0;
  for (var index = 0; index < text.length; index += 1) {
    final ch = text[index];
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
    if (state.isTopLevel && ch == separator) {
      final piece = _trimWithOffsets(
        text.substring(segmentStart, index),
        baseStart + segmentStart,
      );
      if (piece.text.isNotEmpty) {
        pieces.add(piece);
      }
      segmentStart = index + 1;
    }
  }
  final finalPiece = _trimWithOffsets(
    text.substring(segmentStart),
    baseStart + segmentStart,
  );
  if (finalPiece.text.isNotEmpty) {
    pieces.add(finalPiece);
  }
  return pieces;
}

bool _hasTopLevelHashPairSeparator(String text, {_ActionScanScope? scope}) {
  return _findTopLevelHashPairSeparator(text, scope: scope) != null;
}

_Separator? _findTopLevelHashPairSeparator(
  String text, {
  _ActionScanScope? scope,
}) {
  final state = _ScanState(scope);
  for (var index = 0; index < text.length; index += 1) {
    final ch = text[index];
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
    if (!state.isTopLevel) {
      continue;
    }
    if (ch == '=' && index + 1 < text.length && text[index + 1] == '>') {
      return _Separator(index: index, length: 2, token: '=>');
    }
    if (ch == ':') {
      final prev = index > 0 ? text[index - 1] : '';
      final next = index + 1 < text.length ? text[index + 1] : '';
      if (prev != ':' && next != ':') {
        return _Separator(index: index, length: 1, token: ':');
      }
    }
  }
  return null;
}

int? _findTopLevelToken(String text, String token, {_ActionScanScope? scope}) {
  final state = _ScanState(scope);
  for (var index = 0; index <= text.length - token.length; index += 1) {
    final ch = text[index];
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
    if (state.isTopLevel && text.startsWith(token, index)) {
      return index;
    }
  }
  return null;
}

int? _findTopLevelAssignmentEquals(String text, {_ActionScanScope? scope}) {
  final state = _ScanState(scope);
  for (var index = 0; index < text.length; index += 1) {
    final ch = text[index];
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
    if (!state.isTopLevel || ch != '=') {
      continue;
    }
    final prev = index > 0 ? text[index - 1] : '';
    final next = index + 1 < text.length ? text[index + 1] : '';
    if (prev == '!' ||
        prev == '<' ||
        prev == '>' ||
        prev == ':' ||
        prev == '=' ||
        next == '=' ||
        next == '>') {
      continue;
    }
    return index;
  }
  return null;
}

int? _findUnclosedNestedWriteAssignmentEquals(
  String text, {
  _ActionScanScope? scope,
}) {
  final root = RegExp(r'^\s*[A-Za-z_][A-Za-z0-9_]*\s*\[').firstMatch(text);
  if (root == null) {
    return null;
  }
  final open = text.indexOf('[', root.start);
  if (_findMatchingDelimiter(text, open, '[', ']', scope: scope) != null) {
    return null;
  }
  final state = _ScanState(scope);
  for (var index = open + 1; index < text.length; index += 1) {
    final ch = text[index];
    if (_consumeLiteralOrComment(state, text, index, ch)) {
      continue;
    }
    if (ch == '"' || ch == "'") {
      state.quote = ch;
      continue;
    }
    if (ch != '=') {
      continue;
    }
    final prev = index > 0 ? text[index - 1] : '';
    final next = index + 1 < text.length ? text[index + 1] : '';
    if (prev != '!' &&
        prev != '<' &&
        prev != '>' &&
        prev != ':' &&
        prev != '=' &&
        next != '=' &&
        next != '>') {
      return index;
    }
  }
  return null;
}

_AttachedBlock? _splitAttachedBlock(String text, {_ActionScanScope? scope}) {
  final open = _findTopLevelOpenBrace(text, 0, scope: scope);
  if (open == null) {
    return null;
  }
  final close = _findMatchingDelimiter(text, open, '{', '}', scope: scope);
  if (close == null || text.substring(close + 1).trim().isNotEmpty) {
    return null;
  }
  return _AttachedBlock(
    head: text.substring(0, open),
    body: text.substring(open + 1, close),
    openIndex: open,
    closeIndex: close,
  );
}

int? _findTopLevelOpenBrace(String text, int start, {_ActionScanScope? scope}) {
  final state = _ScanState(scope);
  for (var index = start; index < text.length; index += 1) {
    final ch = text[index];
    if (state.isTopLevel && ch == '{') {
      return index;
    }
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
  }
  return null;
}

_ParsedCallee? _parseCallee(String text, {_ActionScanScope? scope}) {
  final trimmed = text.trim();
  final trimmedScope = scope?.shifted(text.length - text.trimLeft().length);
  final open = _findTopLevelOpenParen(trimmed, scope: trimmedScope);
  if (open == null) {
    return null;
  }
  final close = _findMatchingDelimiter(
    trimmed,
    open,
    '(',
    ')',
    scope: trimmedScope,
  );
  if (close != trimmed.length - 1) {
    return null;
  }
  final rawName = trimmed.substring(0, open).trim();
  if (!_isIdentifier(rawName) && !_isSymbolCallee(rawName)) {
    return null;
  }
  return _ParsedCallee(
    name: rawName,
    sourceMethod: rawName,
    payload: trimmed.substring(open + 1, close),
    payloadStart: open + 1,
  );
}

int? _findTopLevelOpenParen(String text, {_ActionScanScope? scope}) {
  final state = _ScanState(scope);
  for (var index = 0; index < text.length; index += 1) {
    final ch = text[index];
    if (state.isTopLevel && ch == '(') {
      return index;
    }
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
  }
  return null;
}

_ControlHead? _normalizeControlHead(String head) {
  final trimmed = head.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  if (trimmed == 'otherwise' ||
      (trimmed.startsWith('.') &&
          trimmed.substring(1).trimLeft() == 'otherwise')) {
    return const _ControlHead(head: 'else()', keyword: 'otherwise');
  }
  if (const {
    'else',
    'endif',
    'default',
    'endcase',
    'endswitch',
  }.contains(trimmed)) {
    return _ControlHead(head: '$trimmed()', keyword: trimmed);
  }
  final match = RegExp(r'^([A-Za-z_]\w*)').firstMatch(trimmed);
  if (match == null || _canonicalControlKeyword(match[1]!) == null) {
    return null;
  }
  return _ControlHead(head: trimmed, keyword: match[1]!);
}

String? _canonicalControlKeyword(String method) {
  return switch (method) {
    'i' || 'when' => 'if',
    'elif' => 'elseif',
    'otherwise' => 'else',
    'if' ||
    'elseif' ||
    'else' ||
    'endif' ||
    'while' ||
    'switch' ||
    'case' ||
    'default' ||
    'endcase' ||
    'endswitch' => method,
    _ => null,
  };
}

List<_TextSpan> _splitTopLevelFluentSegments(
  String text, {
  _ActionScanScope? scope,
}) {
  final segments = <_TextSpan>[];
  final state = _ScanState(scope);
  var segmentStart = 0;
  for (var index = 0; index < text.length; index += 1) {
    final ch = text[index];
    if (_consumeScanChar(state, text, index, ch)) {
      continue;
    }
    if (!state.isTopLevel || ch != '.') {
      continue;
    }
    final prev = index > 0 ? text[index - 1] : '';
    final next = index + 1 < text.length ? text[index + 1] : '';
    if (_isDigit(prev) && _isDigit(next)) {
      continue;
    }
    final piece = _trimWithOffsets(
      text.substring(segmentStart, index),
      segmentStart,
    );
    segments.add(piece);
    segmentStart = index + 1;
  }
  if (segments.isEmpty) {
    return const [];
  }
  segments.add(_trimWithOffsets(text.substring(segmentStart), segmentStart));
  return segments;
}

bool _isIdentifier(String value) {
  return RegExp(r'^[A-Za-z_]\w*$').hasMatch(value);
}

bool _isSymbolCallee(String value) {
  return const {
    '+',
    '-',
    '*',
    '/',
    '%',
    '=',
    '==',
    '!=',
    '>',
    '>=',
    '<',
    '<=',
  }.contains(value);
}

bool _isDigit(String value) {
  return value.length == 1 &&
      value.codeUnitAt(0) >= 48 &&
      value.codeUnitAt(0) <= 57;
}

bool _slashCallCanReachLiteralEnd(String text, int start) {
  final end = actionLiteralEnd(text, start);
  if (end == text.length && text[end - 1] != '/') return true;

  // Under the call interpretation, the first unescaped slash must belong to a
  // string or start a new operand. It cannot follow an ordinary value without
  // a separator: infix slash is not part of the action grammar.
  String? quote;
  for (var index = start + 1; index < end - 1; index += 1) {
    final ch = text[index];
    if (ch == r'\') {
      index += 1;
    } else if (quote != null) {
      if (ch == quote) quote = null;
    } else if (ch == '"' || ch == "'") {
      quote = ch;
    }
  }
  if (quote != null) return true;
  var previous = end - 2;
  var lineBreak = false;
  while (previous > start && text[previous].trim().isEmpty) {
    lineBreak |= text[previous] == '\n' || text[previous] == '\r';
    previous -= 1;
  }
  return lineBreak || '([{,=:;}.|'.contains(text[previous]);
}

final class _ActionLexicalChoices {
  _ActionLexicalChoices(this.divisionStarts);

  final Set<int> divisionStarts;
  Set<int>? _candidates;
  Set<int> get candidates => _candidates ?? const {};

  bool startsRegex(String text, int index, int baseStart) {
    if (!looksLikeActionRegexStart(text, index)) return false;
    final next = _nextNonWhitespaceIndex(text, index + 1);
    if (next != null &&
        text[next] == '(' &&
        _slashCallCanReachLiteralEnd(text, index)) {
      final offset = baseStart + index;
      (_candidates ??= <int>{}).add(offset);
      return !divisionStarts.contains(offset);
    }
    return true;
  }
}

final class _ActionScanScope {
  const _ActionScanScope(this.choices, this.baseStart);

  final _ActionLexicalChoices choices;
  final int baseStart;

  bool startsRegex(String text, int index) =>
      choices.startsRegex(text, index, baseStart);

  _ActionScanScope shifted(int offset) =>
      _ActionScanScope(choices, baseStart + offset);
}

final class _ScanState {
  _ScanState([this.scope]);

  final _ActionScanScope? scope;
  bool startsRegex(String text, int index) =>
      scope?.startsRegex(text, index) ?? looksLikeActionRegexStart(text, index);

  String? quote;
  bool escaped = false;
  bool inRegex = false;
  bool inComment = false;
  int parenDepth = 0;
  int bracketDepth = 0;
  int braceDepth = 0;

  bool get isTopLevel =>
      quote == null &&
      !inRegex &&
      !inComment &&
      parenDepth == 0 &&
      bracketDepth == 0 &&
      braceDepth == 0;
}

bool _consumeScanChar(_ScanState state, String text, int index, String ch) {
  if (_consumeLiteralOrComment(state, text, index, ch)) {
    return true;
  }
  if (ch == '"' || ch == "'") {
    state.quote = ch;
    return true;
  }
  if (ch == '/' && state.startsRegex(text, index)) {
    state.inRegex = true;
    return true;
  }
  switch (ch) {
    case '(':
      state.parenDepth += 1;
    case ')':
      if (state.parenDepth > 0) {
        state.parenDepth -= 1;
      }
    case '[':
      state.bracketDepth += 1;
    case ']':
      if (state.bracketDepth > 0) {
        state.bracketDepth -= 1;
      }
    case '{':
      state.braceDepth += 1;
    case '}':
      if (state.braceDepth > 0) {
        state.braceDepth -= 1;
      }
  }
  return false;
}

bool _consumeLiteralOrComment(
  _ScanState state,
  String text,
  int index,
  String ch,
) {
  if (state.inComment) {
    state.inComment = ch != '\n' && ch != '\r';
    return state.inComment;
  }
  if (state.quote != null) {
    if (state.escaped) {
      state.escaped = false;
      return true;
    }
    if (ch == r'\') {
      state.escaped = true;
      return true;
    }
    if (ch == state.quote) {
      state.quote = null;
    }
    return true;
  }
  if (state.inRegex) {
    if (state.escaped) {
      state.escaped = false;
      return true;
    }
    if (ch == r'\') {
      state.escaped = true;
      return true;
    }
    if (ch == '/') {
      state.inRegex = false;
    }
    return true;
  }
  if (ch == '#') {
    state.inComment = true;
    return true;
  }
  return false;
}
