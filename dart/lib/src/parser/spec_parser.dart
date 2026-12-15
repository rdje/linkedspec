import 'dart:collection';
import 'dart:convert';

import '../ast/spec_ast.dart';
import '../action/action_ast.dart' show ActionCallExpr;
import '../action/action_literal_scanner.dart';
import '../action/action_parser.dart';
import '../action/action_contracts.dart';
import '../trace/trace.dart';
import 'unicode_rule_label.dart';

final class SpecParseException implements Exception {
  const SpecParseException({required this.line, required this.message});

  final int line;
  final String message;

  @override
  String toString() {
    return 'SpecParseException(line $line): $message';
  }
}

SpecFile parseSpec(
  String source, {
  String sourceId = 'inline',
  LinkedSpecTraceEmitter? trace,
}) => parseSpecWithRegexColumns(source, sourceId: sourceId, trace: trace);

/// Optional parser-owned scalar columns, zero-based within each authored line.
typedef RegexSourceColumns = Map<BodyElement, ({int start, int end})>;

SpecFile parseSpecWithRegexColumns(
  String source, {
  String sourceId = 'inline',
  LinkedSpecTraceEmitter? trace,
  RegexSourceColumns? regexColumns,
}) {
  final traceScope = trace?.enterScope(
    'dart_frontend:parse_spec',
    'source_code_units=${source.length}',
    LinkedSpecTraceLevel.high,
  );
  try {
    final lines = _SourceLines(source, regexColumns);
    final rules = <Rule>[];
    var index = _skipBlanksAndComments(lines, 0);

    while (index < lines.length) {
      final parsedHeader = _parseRuleHeader(lines, index);
      if (parsedHeader != null) {
        final header = parsedHeader.header;
        final rest = header.rest.trim();
        var bodyStartIndex = parsedHeader.nextIndex;
        var inlineElements = <BodyElement>[];

        if (rest.isNotEmpty) {
          final inlineCursor = _LineCursor(header.line - 1);
          final parsedInline = _parseInlineBody(
            rest,
            header.line,
            lines,
            inlineCursor,
            parsedHeader.inlineStart,
          );
          if (parsedInline != null) {
            inlineElements = parsedInline;
            if (inlineCursor.index > bodyStartIndex) {
              bodyStartIndex = inlineCursor.index;
            }
          }
        }

        final collected = _collectBody(lines, bodyStartIndex);
        final body = <BodyElement>[...inlineElements, ...collected.body];
        rules.add(Rule(header: header, body: body));
        index = collected.nextIndex;
        continue;
      }

      if (rules.isEmpty) {
        throw SpecParseException(
          line: index + 1,
          message:
              'expected rule definition to start with a rule label '
              '(Word: or Word::), got: ${lines[index].trim()}',
        );
      }
      index += 1;
    }

    trace?.traceDecision(
      'dart_frontend:parse_spec:rules',
      true,
      'rule_count=${rules.length}',
      LinkedSpecTraceLevel.medium,
    );
    if (traceScope != null) {
      trace?.exitScope(traceScope, 'ok rule_count=${rules.length}');
    }
    return SpecFile(sourceId: sourceId, rules: rules);
  } on Object catch (error) {
    if (traceScope != null) {
      trace?.exitScope(traceScope, 'error=$error');
    }
    rethrow;
  }
}

final class _SourceLines extends ListBase<String> {
  _SourceLines(this._source, this._regexColumns)
    : _lines = const LineSplitter().convert(_source);

  final String _source;
  final List<String> _lines;
  final RegexSourceColumns? _regexColumns;
  late final _lineStarts = [
    0,
    for (final separator in RegExp(r'\r\n?|\n').allMatches(_source))
      separator.end,
  ];
  int continuationProbeDepth = 0;

  String authoredSlice(int firstLine, int start, int lastLine, int end) {
    return _source.substring(
      _lineStarts[firstLine] + start,
      _lineStarts[lastLine] + end,
    );
  }

  void recordRegexColumns(
    _ParsedElement parsed,
    String remaining,
    int lineIndex, {
    int? inlineStart,
  }) {
    final columns = _regexColumns;
    if (columns == null || parsed.element.kind is! RegexBodyElementKind) {
      return;
    }
    final line = _lines[lineIndex].trimRight();
    // The parser consumes suffixes. A header may normalize spacing before
    // the first declaration, so the header also supplies its authored start.
    final start = inlineStart ?? line.length - remaining.length;
    final end = line.length - parsed.remainder.trimRight().length;
    if (start < 0 || start >= end) {
      return;
    }
    columns[parsed.element] = (
      start: line.substring(0, start).runes.length,
      end: line.substring(0, end).runes.length,
    );
  }

  @override
  int get length => _lines.length;

  @override
  set length(int value) => throw UnsupportedError('read-only source lines');

  @override
  String operator [](int index) => _lines[index];

  @override
  void operator []=(int index, String value) =>
      throw UnsupportedError('read-only source lines');
}

final class _LineCursor {
  _LineCursor(this.index);

  int index;
}

final class _ParsedHeader {
  const _ParsedHeader({
    required this.header,
    required this.nextIndex,
    required this.inlineStart,
  });

  final RuleHeader header;
  final int nextIndex;
  final int inlineStart;
}

final class _CollectedBody {
  const _CollectedBody({required this.body, required this.nextIndex});

  final List<BodyElement> body;
  final int nextIndex;
}

final class _ParsedElement {
  const _ParsedElement({
    required this.element,
    required this.remainder,
    required this.advanced,
  });

  final BodyElement element;
  final String remainder;
  final bool advanced;
}

final class _ConsumedBlock {
  const _ConsumedBlock({
    required this.code,
    required this.remainder,
    required this.source,
  });

  final String code;
  final String remainder;
  final String source;
}

final class _AttachedCode {
  const _AttachedCode({required this.code, required this.remainder});

  final String code;
  final String remainder;
}

final class _LifecycleFluentCode {
  const _LifecycleFluentCode({
    required this.code,
    required this.remainder,
    required this.advanced,
  });

  final String code;
  final String remainder;
  final bool advanced;
}

final class _FluentParse {
  const _FluentParse({
    required this.calls,
    required this.remainder,
    required this.advanced,
  });

  final List<FluentCall> calls;
  final String remainder;
  final bool advanced;
}

final class _ParenContent {
  const _ParenContent({required this.content, required this.closeIndex});

  final String content;
  final int closeIndex;
}

final class _BoundedMode {
  const _BoundedMode({
    required this.base,
    required this.min,
    required this.max,
  });

  final String base;
  final int min;
  final int? max;
}

final _regexPattern = RegExp(r'^/([^/\\]*(?:\\.[^/\\]*)*)/');
final _namedRegexPattern = RegExp(
  r'^([^/=#]+?)[ \t]*=[ \t]*/([^/\\]*(?:\\.[^/\\]*)*)/',
);
final _lifecyclePattern = RegExp(r'^(I|LS|LE|LX|E|EX|IT)\b');
final _splitPattern = RegExp(
  r'^@[ \t]*(capture_slice|capture_from_here|move_pos|mark[ \t]*\([ \t]*\w+[ \t]*\))',
);
final _captureGapsPattern = RegExp(r'^@capture_gaps\b');
final _conditionalPattern = RegExp(r'^-\?[ \t]+\w+');
final _fluentPattern = RegExp(r'^\.[ \t]*\w+');
final _boundedModePattern = RegExp(r'^(AND|OR)\{(\d*)(?:,(\d*))?\}$');

int _skipBlanksAndComments(List<String> lines, int index) {
  var next = index;
  while (next < lines.length) {
    final trimmed = lines[next].trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      next += 1;
    } else {
      break;
    }
  }
  return next;
}

_ParsedHeader? _parseRuleHeader(List<String> lines, int index) {
  if (index >= lines.length) {
    return null;
  }

  final trimmed = lines[index].trim();
  final fields = _parseRuleHeaderFields(trimmed);
  if (fields == null) {
    return null;
  }

  final (:label, :isTop, :modeRaw, :restRaw, :modeStart) = fields;
  final parsedMode = _parseModeSuffixStrict(modeRaw);
  final RuleMode mode;
  final String rest;
  if (parsedMode == null) {
    rest = restRaw.isEmpty ? modeRaw : '$modeRaw $restRaw';
    mode = RuleMode.defaultMode;
  } else {
    rest = restRaw;
    mode = parsedMode;
  }

  return _ParsedHeader(
    header: RuleHeader(
      label: label,
      isTop: isTop,
      mode: mode,
      rest: rest,
      line: index + 1,
    ),
    nextIndex: index + 1,
    inlineStart:
        lines[index].length -
        lines[index].trimLeft().length +
        (parsedMode == null ? modeStart : trimmed.length - restRaw.length),
  );
}

({String label, bool isTop, String modeRaw, String restRaw, int modeStart})?
_parseRuleHeaderFields(String input) {
  final scan = takeRuleLabelPrefix(input);
  if (scan == null) {
    return null;
  }
  var offset = scan.label.length;
  offset = _skipHorizontalSpace(input, offset);

  final bool isTop;
  if (input.startsWith('::', offset)) {
    isTop = true;
    offset += 2;
  } else if (input.startsWith(':', offset)) {
    isTop = false;
    offset += 1;
  } else {
    return null;
  }
  if (input.startsWith(':', offset)) {
    return null;
  }

  offset = _skipHorizontalSpace(input, offset);
  final modeStart = offset;
  while (offset < input.length) {
    final codeUnit = input.codeUnitAt(offset);
    if (_isHorizontalSpace(codeUnit) || codeUnit == _slash) {
      break;
    }
    offset += 1;
  }
  final modeRaw = input.substring(modeStart, offset);
  offset = _skipHorizontalSpace(input, offset);
  return (
    label: scan.label,
    isTop: isTop,
    modeRaw: modeRaw,
    restRaw: input.substring(offset),
    modeStart: modeStart,
  );
}

RuleMode? _parseModeSuffixStrict(String raw) {
  if (raw.isEmpty) {
    return RuleMode.defaultMode;
  }

  final bounded = _parseBounded(raw);
  if (bounded != null) {
    return switch (bounded.base) {
      'AND' => RuleMode.andBounded(min: bounded.min, max: bounded.max),
      'OR' => RuleMode.orBounded(min: bounded.min, max: bounded.max),
      _ => null,
    };
  }

  return switch (raw) {
    'AND' => RuleMode.and,
    'AND+' => RuleMode.andPlus,
    'OR' => RuleMode.or,
    'OR+' => RuleMode.orPlus,
    '&' => RuleMode.single,
    '|' => RuleMode.pipe,
    '+' => RuleMode.plus,
    '*' => RuleMode.star,
    '?' => RuleMode.optional,
    _ => null,
  };
}

_BoundedMode? _parseBounded(String raw) {
  final match = _boundedModePattern.firstMatch(raw);
  if (match == null) {
    return null;
  }

  final minText = match[2]!;
  final maxText = match[3];
  final min = minText.isEmpty ? 0 : int.tryParse(minText);
  if (min == null) {
    return null;
  }

  final int? max;
  if (maxText == null) {
    max = min;
  } else if (maxText.isEmpty) {
    max = null;
  } else {
    final parsedMax = int.tryParse(maxText);
    if (parsedMax == null || parsedMax < min) {
      return null;
    }
    max = parsedMax;
  }

  return _BoundedMode(base: match[1]!, min: min, max: max);
}

List<BodyElement>? _parseInlineBody(
  String rest,
  int lineNumber,
  _SourceLines lines,
  _LineCursor cursor,
  int inlineStart,
) {
  final elements = <BodyElement>[];
  var originIndex = lineNumber - 1;
  var remaining = rest.trim();

  while (remaining.isNotEmpty) {
    final trimmed = remaining.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      break;
    }

    final before = trimmed;
    final elementCursor = _LineCursor(originIndex);
    final parsed = _parseSingleElement(
      trimmed,
      lines,
      elementCursor,
      originIndex + 1,
      allowBareEdge: elements.isEmpty,
    );
    if (parsed == null) {
      if (!_isLifecycleDiagnosticHeader(elements, trimmed)) {
        elements.add(
          BodyElement(
            kind: RawBodyElementKind(text: trimmed),
            source: trimmed,
            line: originIndex + 1,
          ),
        );
      }
      break;
    }
    _checkFluentBlockRemainder(parsed);
    lines.recordRegexColumns(
      parsed,
      trimmed,
      originIndex,
      inlineStart: elements.isEmpty ? inlineStart : null,
    );
    if (elementCursor.index > cursor.index) {
      cursor.index = elementCursor.index;
    }
    if (parsed.advanced) {
      originIndex = elementCursor.index - 1;
    }
    elements.add(parsed.element);
    remaining = parsed.remainder;
    if (remaining.trim() == before) {
      break;
    }
  }

  return elements.isEmpty ? null : elements;
}

_CollectedBody _collectBody(_SourceLines lines, int start) {
  final body = <BodyElement>[];
  final cursor = _LineCursor(start);

  while (cursor.index < lines.length) {
    final trimmed = lines[cursor.index].trim();
    final lineNumber = cursor.index + 1;

    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      cursor.index += 1;
      continue;
    }

    if (_parseRuleHeaderFields(trimmed) != null) {
      break;
    }

    final elements = _parseBodyElements(lines, cursor);
    _collectActionEdgeFluentContinuationLines(lines, cursor, elements);
    if (elements.isEmpty) {
      body.add(
        BodyElement(
          kind: RawBodyElementKind(text: trimmed),
          source: trimmed,
          line: lineNumber,
        ),
      );
      cursor.index += 1;
    } else {
      body.addAll(elements);
    }
  }

  return _CollectedBody(body: body, nextIndex: cursor.index);
}

void _collectActionEdgeFluentContinuationLines(
  List<String> lines,
  _LineCursor cursor,
  List<BodyElement> elements,
) {
  if (elements.isEmpty) {
    return;
  }

  final lastKind = elements.last.kind;
  if (lastKind is! ActionEdgeBodyElementKind) {
    return;
  }

  while (cursor.index < lines.length) {
    final trimmed = lines[cursor.index].trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('#') ||
        !trimmed.startsWith('.')) {
      break;
    }

    final continuationCursor = _LineCursor(cursor.index);
    final parsed = _parseFluentChainWithRemainder(
      trimmed,
      lines,
      continuationCursor,
      cursor.index + 1,
    );
    final remainder = parsed.remainder.trim();
    if (parsed.calls.isEmpty ||
        (remainder.isNotEmpty && !remainder.startsWith('#'))) {
      break;
    }

    lastKind.fluentChain.addAll(parsed.calls);
    cursor.index = parsed.advanced
        ? continuationCursor.index
        : cursor.index + 1;
  }
}

List<BodyElement> _parseBodyElements(_SourceLines lines, _LineCursor cursor) {
  final elements = <BodyElement>[];
  var originIndex = cursor.index;
  final line = lines[cursor.index];
  var remaining = line.trim();
  var advancedPastCurrentLine = false;

  while (true) {
    final trimmed = remaining.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      break;
    }

    final elementCursor = _LineCursor(originIndex);
    final parsed = _parseSingleElement(
      trimmed,
      lines,
      elementCursor,
      originIndex + 1,
      allowBareEdge: elements.isEmpty,
    );
    if (parsed == null) {
      if (!_isLifecycleDiagnosticHeader(elements, trimmed)) {
        elements.add(
          BodyElement(
            kind: RawBodyElementKind(text: trimmed),
            source: trimmed,
            line: originIndex + 1,
          ),
        );
      }
      break;
    }

    _checkFluentBlockRemainder(parsed);
    lines.recordRegexColumns(parsed, trimmed, originIndex);
    if (elementCursor.index > cursor.index) {
      cursor.index = elementCursor.index;
    }
    if (parsed.advanced) {
      originIndex = elementCursor.index - 1;
    }
    elements.add(parsed.element);
    remaining = parsed.remainder;
    if (parsed.advanced) {
      advancedPastCurrentLine = true;
    }
    if (remaining.trim().isEmpty) {
      break;
    }
  }

  if (elements.isNotEmpty && !advancedPastCurrentLine) {
    cursor.index += 1;
  }

  return elements;
}

// Dedicated attached controls already own their blocks. Check this only
// during body collection so continuation lookahead can still find the edge.
void _checkFluentBlockRemainder(_ParsedElement parsed) {
  if (!parsed.remainder.trimLeft().startsWith('{')) {
    return;
  }
  final calls = switch (parsed.element.kind) {
    ActionEdgeBodyElementKind(:final fluentChain) => fluentChain,
    BlindEdgeBodyElementKind(:final fluentChain) => fluentChain,
    FluentChainBodyElementKind(:final calls) => calls,
    _ => const <FluentCall>[],
  };
  if (calls.isEmpty) {
    return;
  }
  throw SpecParseException(
    line: parsed.element.line,
    message:
        "attached block after fluent method '.${calls.last.method}' needs a structured edge or lifecycle block",
  );
}

// Compact recursive-observation negatives carry a header-shaped suffix after I.
// Keep the established typed action diagnostic instead of masking it with Raw.
bool _isLifecycleDiagnosticHeader(
  List<BodyElement> elements,
  String remainder,
) {
  if (elements.isEmpty) {
    return false;
  }
  final kind = elements.last.kind;
  return kind is CodeBlockBodyElementKind &&
      kind.lifecycle == 'I' &&
      _parseRuleHeaderFields(remainder) != null;
}

_ParsedElement? _parseSingleElement(
  String trimmed,
  List<String> lines,
  _LineCursor cursor,
  int lineNumber, {
  required bool allowBareEdge,
}) {
  final namedRegexMatch = _namedRegexPattern.firstMatch(trimmed);
  if (namedRegexMatch != null && isRuleLabel(namedRegexMatch[1]!.trim())) {
    return _parseNamedRegexElement(trimmed, namedRegexMatch, lineNumber);
  }

  final regexMatch = _regexPattern.firstMatch(trimmed);
  if (regexMatch != null) {
    final fullMatch = regexMatch[0]!;
    return _ParsedElement(
      element: BodyElement(
        kind: RegexBodyElementKind(pattern: regexMatch[1]!),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: trimmed.substring(fullMatch.length),
      advanced: false,
    );
  }

  final actionPrefix = _parseActionEdgePrefix(trimmed);
  if (actionPrefix != null) {
    final fullMatch = trimmed.substring(0, actionPrefix.end);
    final targets = actionPrefix.targets;
    final rest = trimmed.substring(fullMatch.length).trimLeft();
    final savedIndex = cursor.index;

    final attached = _parseAttachedFluentWhenChain(lines, cursor, rest);
    if (attached != null) {
      return _ParsedElement(
        element: BodyElement(
          kind: ActionEdgeBodyElementKind(
            targets: targets,
            code: attached.code,
          ),
          source: fullMatch,
          line: lineNumber,
        ),
        remainder: attached.remainder,
        advanced: cursor.index > savedIndex,
      );
    }

    if (rest.startsWith('{')) {
      final block = _consumeBlockFromRest(lines, cursor, rest, _BlockUse.edge);
      if (block == null) {
        return null;
      }
      return _ParsedElement(
        element: BodyElement(
          kind: ActionEdgeBodyElementKind(targets: targets, code: block.code),
          source: fullMatch,
          line: lineNumber,
        ),
        remainder: block.remainder,
        advanced: cursor.index > savedIndex,
      );
    }

    final fluent = _parseFluentChainWithRemainder(
      rest,
      lines,
      cursor,
      lineNumber,
    );
    return _ParsedElement(
      element: BodyElement(
        kind: ActionEdgeBodyElementKind(
          targets: targets,
          fluentChain: fluent.calls,
        ),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: fluent.remainder,
      advanced: fluent.advanced,
    );
  }

  final blindPrefix = _parseBlindEdgePrefix(trimmed);
  if (blindPrefix != null) {
    final fullMatch = trimmed.substring(0, blindPrefix.end);
    final target = blindPrefix.target;
    final rest = trimmed.substring(fullMatch.length).trimLeft();
    final savedIndex = cursor.index;
    String? code;
    List<FluentCall> fluentChain;
    String remainder;

    if (rest.startsWith('{')) {
      final block = _consumeBlockFromRest(lines, cursor, rest, _BlockUse.edge);
      if (block == null) {
        return null;
      }
      code = block.code;
      fluentChain = <FluentCall>[];
      remainder = block.remainder;
    } else {
      final fluent = _parseFluentChainWithRemainder(
        rest,
        lines,
        cursor,
        lineNumber,
      );
      code = null;
      fluentChain = fluent.calls;
      remainder = fluent.remainder;
    }

    return _ParsedElement(
      element: BodyElement(
        kind: BlindEdgeBodyElementKind(
          target: target,
          index: blindPrefix.index,
          code: code,
          fluentChain: fluentChain,
        ),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: remainder,
      advanced: cursor.index > savedIndex,
    );
  }

  final lifecycleMatch = _lifecyclePattern.firstMatch(trimmed);
  if (lifecycleMatch != null) {
    final fullMatch = lifecycleMatch[0]!;
    final marker = lifecycleMatch[1]!;
    final rest = trimmed.substring(fullMatch.length).trimLeft();
    final savedIndex = cursor.index;

    final attached = _parseAttachedFluentWhenChain(lines, cursor, rest);
    if (attached != null) {
      return _ParsedElement(
        element: BodyElement(
          kind: CodeBlockBodyElementKind(
            lifecycle: marker,
            code: attached.code,
          ),
          source: fullMatch,
          line: lineNumber,
        ),
        remainder: attached.remainder,
        advanced: cursor.index > savedIndex,
      );
    }

    if (rest.startsWith('{')) {
      final block = _consumeBlockFromRest(
        lines,
        cursor,
        rest,
        _BlockUse.lifecycle,
      );
      if (block == null) {
        return null;
      }
      final suffix = trimmed.substring(fullMatch.length);
      final braceOffset = suffix.indexOf('{');
      return _ParsedElement(
        element: BodyElement(
          kind: CodeBlockBodyElementKind(lifecycle: marker, code: block.code),
          source:
              '$fullMatch${suffix.substring(0, braceOffset)}${block.source}',
          line: lineNumber,
        ),
        remainder: block.remainder,
        advanced: cursor.index > savedIndex,
      );
    }

    final fluent = _parseLifecycleFluentChainStatementCode(lines, cursor, rest);
    if (fluent != null) {
      return _ParsedElement(
        element: BodyElement(
          kind: CodeBlockBodyElementKind(lifecycle: marker, code: fluent.code),
          source: fullMatch,
          line: lineNumber,
        ),
        remainder: fluent.remainder,
        advanced: fluent.advanced,
      );
    }

    return _ParsedElement(
      element: BodyElement(
        kind: LifecycleMarkerBodyElementKind(marker: marker),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: rest,
      advanced: false,
    );
  }

  final captureGapsMatch = _captureGapsPattern.firstMatch(trimmed);
  if (captureGapsMatch != null) {
    final fullMatch = captureGapsMatch[0]!;
    return _ParsedElement(
      element: BodyElement(
        kind: const CaptureGapsDirectiveBodyElementKind(),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: trimmed.substring(fullMatch.length),
      advanced: false,
    );
  }

  final splitMatch = _splitPattern.firstMatch(trimmed);
  if (splitMatch != null) {
    final fullMatch = splitMatch[0]!;
    return _ParsedElement(
      element: BodyElement(
        kind: SplitMarkerBodyElementKind(marker: fullMatch),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: trimmed.substring(fullMatch.length),
      advanced: false,
    );
  }

  final conditionalMatch = _conditionalPattern.firstMatch(trimmed);
  if (conditionalMatch != null) {
    final fullMatch = conditionalMatch[0]!;
    return _ParsedElement(
      element: BodyElement(
        kind: ConditionalBodyElementKind(word: fullMatch.substring(2).trim()),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: trimmed.substring(fullMatch.length),
      advanced: false,
    );
  }

  final fluentMatch = _fluentPattern.firstMatch(trimmed);
  if (fluentMatch != null) {
    final fullMatch = fluentMatch[0]!;
    final fluent = _parseFluentChainWithRemainder(
      trimmed,
      lines,
      cursor,
      lineNumber,
    );
    return _ParsedElement(
      element: BodyElement(
        kind: FluentChainBodyElementKind(calls: fluent.calls),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: fluent.remainder,
      advanced: fluent.advanced,
    );
  }

  if (trimmed.startsWith('{')) {
    final savedIndex = cursor.index;
    final block = _consumeBlockFromRest(
      lines,
      cursor,
      trimmed,
      _BlockUse.lifecycle,
    );
    if (block == null) {
      return null;
    }
    return _ParsedElement(
      element: BodyElement(
        kind: CodeBlockBodyElementKind(lifecycle: 'I', code: block.code),
        source: block.source,
        line: lineNumber,
      ),
      remainder: block.remainder,
      advanced: cursor.index > savedIndex,
    );
  }

  // Recognized body members own their complete source before an invalid slot
  // name can claim them. A bare child's block may itself assign a regex.
  if (allowBareEdge) {
    final bare = _parseBareEdge(trimmed, lines, cursor, lineNumber);
    if (bare != null) {
      return bare;
    }
  }

  // Preserve the typed diagnostic for actual invalid declarations.
  if (namedRegexMatch != null) {
    return _parseNamedRegexElement(trimmed, namedRegexMatch, lineNumber);
  }

  return null;
}

_ParsedElement _parseNamedRegexElement(
  String text,
  RegExpMatch match,
  int line,
) {
  return _ParsedElement(
    element: BodyElement(
      kind: RegexBodyElementKind(pattern: match[2]!, slotId: match[1]!.trim()),
      source: match[0]!,
      line: line,
    ),
    remainder: text.substring(match.end),
    advanced: false,
  );
}

_ParsedElement? _parseBareEdge(
  String trimmed,
  List<String> lines,
  _LineCursor cursor,
  int lineNumber,
) {
  final prefix = _parseBareEdgePrefix(trimmed);
  if (prefix == null) {
    return null;
  }

  final fullMatch = trimmed.substring(0, prefix.end);
  final targets = prefix.targets;
  final rest = trimmed.substring(fullMatch.length).trimLeft();
  final savedIndex = cursor.index;

  if (rest.isEmpty || rest.startsWith('#')) {
    return _ParsedElement(
      element: BodyElement(
        kind: BareEdgeBodyElementKind(targets: targets),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: rest,
      advanced: false,
    );
  }

  if (rest.startsWith('{')) {
    final block = _consumeBlockFromRest(lines, cursor, rest, _BlockUse.edge);
    if (block == null) {
      return null;
    }
    return _ParsedElement(
      element: BodyElement(
        kind: BareEdgeBodyElementKind(targets: targets, code: block.code),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: block.remainder,
      advanced: cursor.index > savedIndex,
    );
  }

  if (rest.startsWith('.')) {
    final fluent = _parseFluentChainWithRemainder(
      rest,
      lines,
      cursor,
      lineNumber,
    );
    final remainder = fluent.remainder.trim();
    if (fluent.calls.isEmpty ||
        (remainder.isNotEmpty && !remainder.startsWith('#'))) {
      return null;
    }
    return _ParsedElement(
      element: BodyElement(
        kind: BareEdgeBodyElementKind(
          targets: targets,
          fluentChain: fluent.calls,
        ),
        source: fullMatch,
        line: lineNumber,
      ),
      remainder: fluent.remainder,
      advanced: fluent.advanced,
    );
  }

  return null;
}

({List<EdgeTarget> targets, int end})? _parseActionEdgePrefix(String input) {
  if (!input.startsWith('->')) {
    return null;
  }
  var offset = _skipHorizontalSpace(input, 2);
  final labels = <String>[];
  while (true) {
    final target = _takeRuleLabelAt(input, offset);
    if (target == null) {
      return null;
    }
    labels.add(target.label);
    offset = target.end;

    final afterSpace = _skipHorizontalSpace(input, offset);
    if (!input.startsWith('|', afterSpace)) {
      break;
    }
    offset = _skipHorizontalSpace(input, afterSpace + 1);
    if (_takeRuleLabelAt(input, offset) == null) {
      return null;
    }
  }

  final selector = _parseActionSelectorAt(input, offset);
  final end = selector.end;
  if (!_hasValidEdgeRemainder(input, end)) {
    return null;
  }
  return (
    targets: [
      for (final label in labels)
        EdgeTarget(
          label: label,
          index: selector.index,
          selectorKind: selector.kind,
          authoredSelector: selector.authored,
        ),
    ],
    end: end,
  );
}

({String kind, Object? authored, int index, int end}) _parseActionSelectorAt(
  String input,
  int offset,
) {
  if (!input.startsWith('[', offset)) {
    return (kind: 'unindexed', authored: null, index: 0, end: offset);
  }

  final close = input.indexOf(']', offset + 1);
  final blockStart = input.indexOf('{', offset + 1);
  if (close >= 0 && (blockStart < 0 || close < blockStart)) {
    final authored = input.substring(offset + 1, close).trim();
    if (_isAsciiDigits(authored)) {
      final index = int.tryParse(authored);
      if (index != null) {
        return (kind: 'numeric', authored: index, index: index, end: close + 1);
      }
    }
    if (isRuleLabel(authored)) {
      return (kind: 'named', authored: authored, index: 0, end: close + 1);
    }
    return (kind: 'invalid', authored: authored, index: 0, end: close + 1);
  }

  var end = offset + 1;
  while (end < input.length) {
    final code = input.codeUnitAt(end);
    if (_isHorizontalSpace(code) || code == _openBrace) {
      break;
    }
    end += 1;
  }
  final authored = input.substring(offset + 1, end).trim();
  return (kind: 'invalid', authored: authored, index: 0, end: end);
}

({String target, int? index, int end})? _parseBlindEdgePrefix(String input) {
  if (!input.startsWith('=>')) {
    return null;
  }
  final label = _takeRuleLabelAt(input, _skipHorizontalSpace(input, 2));
  if (label == null) {
    return null;
  }
  final parsedIndex = _parseIndexAt(input, label.end, allowSpace: true);
  final end = parsedIndex?.end ?? label.end;
  if (!_hasValidEdgeRemainder(input, end)) {
    return null;
  }
  return (target: label.label, index: parsedIndex?.index, end: end);
}

({List<BareEdgeTarget> targets, int end})? _parseBareEdgePrefix(String input) {
  var offset = 0;
  final labels = <String>[];
  while (true) {
    final target = _takeRuleLabelAt(input, offset);
    if (target == null) {
      return null;
    }
    labels.add(target.label);
    offset = target.end;

    final afterSpace = _skipHorizontalSpace(input, offset);
    if (!input.startsWith('|', afterSpace)) {
      break;
    }
    offset = _skipHorizontalSpace(input, afterSpace + 1);
    if (_takeRuleLabelAt(input, offset) == null) {
      return null;
    }
  }

  final selector = _parseActionSelectorAt(
    input,
    _skipHorizontalSpace(input, offset),
  );
  return (
    targets: [
      for (final label in labels)
        BareEdgeTarget(
          label: label,
          index: selector.kind == 'numeric' ? selector.index : null,
          selectorKind: selector.kind,
          authoredSelector: selector.authored,
        ),
    ],
    end: selector.kind == 'unindexed' ? offset : selector.end,
  );
}

({String label, int end})? _takeRuleLabelAt(String input, int offset) {
  if (offset < 0 || offset > input.length) {
    return null;
  }
  final scan = takeRuleLabelPrefix(input.substring(offset));
  if (scan == null) {
    return null;
  }
  return (label: scan.label, end: offset + scan.label.length);
}

({int index, int end})? _parseIndexAt(
  String input,
  int offset, {
  required bool allowSpace,
}) {
  var cursor = allowSpace ? _skipHorizontalSpace(input, offset) : offset;
  if (!input.startsWith('[', cursor)) {
    return null;
  }
  cursor = _skipHorizontalSpace(input, cursor + 1);
  final digitsStart = cursor;
  while (cursor < input.length && _isAsciiDigit(input.codeUnitAt(cursor))) {
    cursor += 1;
  }
  if (cursor == digitsStart) {
    return null;
  }
  final index = int.tryParse(input.substring(digitsStart, cursor));
  if (index == null) {
    return null;
  }
  cursor = _skipHorizontalSpace(input, cursor);
  if (!input.startsWith(']', cursor)) {
    return null;
  }
  return (index: index, end: cursor + 1);
}

bool _hasValidEdgeRemainder(String input, int offset) {
  final remainder = input.substring(offset);
  if (remainder.isEmpty) {
    return true;
  }
  final beginsWithSpace = _isHorizontalSpace(remainder.codeUnitAt(0));
  final trimmed = remainder.trimLeft();
  if (trimmed.isEmpty || trimmed.startsWith('#')) {
    return true;
  }
  return trimmed.startsWith('{') ||
      trimmed.startsWith('.') ||
      trimmed.startsWith('->') ||
      trimmed.startsWith('=>') ||
      (beginsWithSpace &&
          (trimmed.startsWith('/') ||
              _lifecyclePattern.hasMatch(trimmed) ||
              _splitPattern.hasMatch(trimmed) ||
              _conditionalPattern.hasMatch(trimmed)));
}

int _skipHorizontalSpace(String input, int offset) {
  var cursor = offset;
  while (cursor < input.length &&
      _isHorizontalSpace(input.codeUnitAt(cursor))) {
    cursor += 1;
  }
  return cursor;
}

bool _isHorizontalSpace(int codeUnit) => codeUnit == _space || codeUnit == _tab;

bool _isAsciiDigit(int codeUnit) => codeUnit >= _zero && codeUnit <= _nine;

bool _isAsciiDigits(String value) {
  if (value.isEmpty) {
    return false;
  }
  for (final code in value.codeUnits) {
    if (!_isAsciiDigit(code)) {
      return false;
    }
  }
  return true;
}

enum _BlockUse { lifecycle, edge, attached }

_ConsumedBlock? _consumeBlockFromRest(
  List<String> lines,
  _LineCursor cursor,
  String rest,
  _BlockUse use,
) {
  final startBrace = rest.indexOf('{');
  if (startBrace < 0) {
    return null;
  }

  final openingLine = cursor.index;
  // Use complete text for slash lookahead and multiline quote/regex state.
  final text = [
    rest.substring(startBrace),
    ...lines.skip(cursor.index + 1),
  ].join('\n');
  var depth = 0;
  int? end;
  var ambiguousRegex = false;
  for (final offset in actionBraceOffsets(
    text,
    onAmbiguousRegex: (_) => ambiguousRegex = true,
  )) {
    depth += text[offset] == '{' ? 1 : -1;
    if (depth == 0) {
      end = offset + 1;
      break;
    }
  }
  // A slash call must not borrow its closing delimiter from another rule.
  // Prefer the regex-first boundary when its complete body parses; otherwise
  // test other closes against the action grammar in their own bounded scope.
  bool completeCandidate(int candidateEnd) =>
      _isCompleteActionBody(text.substring(1, candidateEnd - 1)) &&
      _hasRecognizedBlockContinuation(lines, cursor.index, text, candidateEnd);
  if (ambiguousRegex && (end == null || !completeCandidate(end))) {
    var candidate = text.indexOf('}', 1);
    while (candidate >= 0) {
      if (candidate + 1 != end && completeCandidate(candidate + 1)) {
        end = candidate + 1;
        break;
      }
      candidate = text.indexOf('}', candidate + 1);
    }
  }
  // Only lifecycle elements retain their outer source for validation.
  // Reject missing closes before discarding or synthesizing the wrapper.
  if (end == null && use != _BlockUse.lifecycle) {
    throw SpecParseException(
      line: cursor.index + 1,
      message: 'unterminated action block',
    );
  }
  var source = text.substring(0, end);
  final lineCount = '\n'.allMatches(source).length;
  final lineEnd = end == null ? -1 : text.indexOf('\n', end);
  if (end != null &&
      use != _BlockUse.attached &&
      lineCount > 0 &&
      lines is _SourceLines) {
    // The scan joined lines for lookahead. Compile the physical body so typed
    // action offsets still count its original line endings and whitespace.
    final start =
        lines[openingLine].trimRight().length - rest.length + startBrace;
    final stop = source.length - source.lastIndexOf('\n') - 1;
    source = lines.authoredSlice(
      openingLine,
      start,
      openingLine + lineCount,
      stop,
    );
  }
  final content = source.substring(
    1,
    end == null ? source.length : source.length - 1,
  );
  final code = end == null || use == _BlockUse.attached
      ? _normalizeBlockCode(content, use)
      : content.trim();
  if (end == null) {
    cursor.index = lines.length;
  } else if (lineCount > 0) {
    cursor.index += lineCount + 1;
  }
  return _ConsumedBlock(
    code: code,
    remainder: end == null
        ? ''
        : text.substring(end, lineEnd < 0 ? null : lineEnd).trim(),
    source: source,
  );
}

bool _hasRecognizedBlockContinuation(
  List<String> lines,
  int startLine,
  String text,
  int end,
) {
  if (lines is! _SourceLines || lines.continuationProbeDepth != 0) {
    return true;
  }
  final closingLine =
      startLine + '\n'.allMatches(text.substring(0, end)).length;
  var line = closingLine;
  if (line >= lines.length) return true;
  final lineEnd = text.indexOf('\n', end);
  var remainder = text.substring(end, lineEnd < 0 ? null : lineEnd).trim();
  while (remainder.isEmpty || remainder.startsWith('#')) {
    line += 1;
    if (line >= lines.length) return true;
    remainder = lines[line].trim();
  }
  if (line > closingLine && _parseRuleHeaderFields(remainder) != null) {
    return true;
  }

  // Ask the existing rule-item readers. Their own block capture must not start
  // another continuation probe; this lookahead only recognizes the next item.
  lines.continuationProbeDepth += 1;
  try {
    final cursor = _LineCursor(line);
    if (_parseSingleElement(
          remainder,
          lines,
          cursor,
          line + 1,
          allowBareEdge: line > closingLine,
        ) !=
        null) {
      return true;
    }
    if (remainder.startsWith('.')) {
      return _parseFluentChainWithRemainder(
        remainder,
        lines,
        cursor,
        line + 1,
      ).calls.isNotEmpty;
    }
  } on SpecParseException {
    return false;
  } on ActionParseException {
    return false;
  } on FormatException {
    return false;
  } finally {
    lines.continuationProbeDepth -= 1;
  }
  return false;
}

final _parenthesizedActionSlash = RegExp(r'/\s*\(');

String _normalizeBlockCode(String content, _BlockUse use) {
  var divisionStarts = const <int>{};
  if (_parenthesizedActionSlash.hasMatch(content)) {
    try {
      final analysis = analyzeActionBlockLexically(content);
      if (analysis.isComplete) divisionStarts = analysis.divisionStarts;
    } on ActionParseException {
      // Keep malformed code unchanged for its existing compiler diagnostic.
    } on FormatException {
      // Normalization does not own contract validation.
    }
  }
  final output = StringBuffer();
  final pendingSpace = StringBuffer();
  var atLineStart = true;
  var endsInComment = false;
  var index = 0;
  while (index < content.length) {
    final ch = content[index];
    if (ch == '#' ||
        ch == '"' ||
        ch == "'" ||
        (ch == '/' &&
            !divisionStarts.contains(index) &&
            looksLikeActionRegexStart(content, index))) {
      if (!atLineStart) {
        output.write(pendingSpace);
      }
      pendingSpace.clear();
      // Quotes and slashes in a comment cannot capture the following line.
      final end = ch == '#'
          ? actionLineCommentEnd(content, index)
          : actionLiteralEnd(content, index);
      endsInComment = ch == '#';
      output.write(content.substring(index, end));
      atLineStart = false;
      index = end;
    } else {
      if (ch == '\n') {
        pendingSpace.clear();
        output.write(ch);
        atLineStart = true;
      } else if (ch.trim().isEmpty) {
        if (!atLineStart) {
          pendingSpace.write(ch);
        }
      } else {
        endsInComment = false;
        output.write(pendingSpace);
        pendingSpace.clear();
        output.write(ch);
        atLineStart = false;
      }
      index += 1;
    }
  }
  final code = output.toString().trim();
  // The attached form reconstructs its closing brace after normalization.
  return use == _BlockUse.attached && endsInComment ? '$code\n' : code;
}

bool _isCompleteActionBody(String content) {
  try {
    final analysis = analyzeActionBlockLexically(content);
    // A speculative close after a slash choice may itself be in a comment.
    // Check it with the same slash interpretation as the bounded parse.
    if (content.contains('#') &&
        !actionBraceOffsets(
          '$content}',
          divisionStarts: analysis.divisionStarts,
        ).contains(content.length)) {
      return false;
    }
    // Contract errors (unknown helpers, arity, etc.) belong to compilation.
    // Only incomplete/unsupported syntax distinguishes lexical boundaries here.
    return !resolveActionBlockContracts(
      analysis.block,
    ).diagnostics.any((diagnostic) => diagnostic.code == 'raw_perl');
  } on ActionParseException {
    return false;
  } on FormatException {
    return false;
  }
}

_AttachedCode? _parseAttachedFluentWhenChain(
  List<String> lines,
  _LineCursor parentCursor,
  String rest,
) {
  final startIndex = parentCursor.index;
  final cursor = _LineCursor(startIndex);
  final afterWhen = _stripRequiredDotKeyword(rest, 'when');
  if (afterWhen == null) {
    return null;
  }

  var remaining = afterWhen.trimLeft();
  if (!remaining.startsWith('(')) {
    return null;
  }

  remaining = [remaining, ...lines.skip(startIndex + 1)].join('\n');
  final condition = _extractParenContentWithEnd(remaining);
  if (condition == null) {
    return null;
  }
  final conditionEnd = condition.closeIndex + 1;
  final conditionEndIndex =
      startIndex + '\n'.allMatches(remaining.substring(0, conditionEnd)).length;
  cursor.index = conditionEndIndex;
  final conditionLineEnd = remaining.indexOf('\n', conditionEnd);
  remaining = remaining
      .substring(conditionEnd, conditionLineEnd < 0 ? null : conditionLineEnd)
      .trimLeft();
  if (!remaining.startsWith('{')) {
    return null;
  }

  final whenStartIndex = cursor.index;
  final whenBody = _consumeBlockFromRest(
    lines,
    cursor,
    remaining,
    _BlockUse.attached,
  );
  if (whenBody == null) {
    return null;
  }
  var code = 'when(${condition.content.trim()}) { ${whenBody.code} }';
  remaining = whenBody.remainder;
  var remainingOriginIndex = _blockRemainderOrigin(
    whenStartIndex,
    cursor.index,
    remaining,
  );

  while (true) {
    final afterOtherwise = _stripOptionalDotKeyword(remaining, 'otherwise');
    if (afterOtherwise == null) {
      break;
    }

    final remainderAfterOtherwise = afterOtherwise.trimLeft();
    if (!remainderAfterOtherwise.startsWith('{')) {
      break;
    }

    final blockOriginIndex = remainingOriginIndex;
    final currentFloorIndex = cursor.index;
    final blockCursor = _LineCursor(blockOriginIndex);
    final otherwiseBody = _consumeBlockFromRest(
      lines,
      blockCursor,
      remainderAfterOtherwise,
      _BlockUse.attached,
    );
    if (otherwiseBody == null) {
      break;
    }
    code += ' otherwise { ${otherwiseBody.code} }';
    remaining = otherwiseBody.remainder;
    cursor.index = blockCursor.index > currentFloorIndex
        ? blockCursor.index
        : currentFloorIndex;
    remainingOriginIndex = remaining.trim().isEmpty
        ? cursor.index
        : _blockRemainderOrigin(blockOriginIndex, blockCursor.index, remaining);
  }

  if (conditionEndIndex > startIndex && cursor.index == conditionEndIndex) {
    cursor.index += 1;
  }
  parentCursor.index = cursor.index;
  return _AttachedCode(code: code, remainder: remaining.trimLeft());
}

int _blockRemainderOrigin(int startIndex, int endIndex, String remainder) {
  if (remainder.trim().isNotEmpty && endIndex > startIndex) {
    return endIndex - 1;
  }
  return endIndex;
}

String? _stripRequiredDotKeyword(String text, String keyword) {
  final trimmed = text.trimLeft();
  if (!trimmed.startsWith('.')) {
    return null;
  }
  return _stripKeyword(trimmed.substring(1).trimLeft(), keyword);
}

String? _stripOptionalDotKeyword(String text, String keyword) {
  final trimmed = text.trimLeft();
  final candidate = trimmed.startsWith('.')
      ? trimmed.substring(1).trimLeft()
      : trimmed;
  return _stripKeyword(candidate, keyword);
}

String? _stripKeyword(String text, String keyword) {
  final trimmed = text.trimLeft();
  if (!trimmed.startsWith(keyword)) {
    return null;
  }
  final after = trimmed.substring(keyword.length);
  if (after.isNotEmpty) {
    final code = after.codeUnitAt(0);
    if (_isAsciiAlphaNumeric(code) || code == _underscore) {
      return null;
    }
  }
  return after;
}

_LifecycleFluentCode? _parseLifecycleFluentChainStatementCode(
  List<String> lines,
  _LineCursor cursor,
  String rest,
) {
  if (!rest.trimLeft().startsWith('.')) {
    return null;
  }
  final parsed = _parseFluentChainWithRemainder(
    rest,
    lines,
    cursor,
    cursor.index + 1,
  );
  final code = _fluentCallsToStatementCode(parsed.calls);
  if (code == null) {
    return null;
  }
  return _LifecycleFluentCode(
    code: code,
    remainder: parsed.remainder,
    advanced: parsed.advanced,
  );
}

String? _fluentCallsToStatementCode(List<FluentCall> calls) {
  if (calls.isEmpty || calls.any((call) => call.method.trim().isEmpty)) {
    return null;
  }
  return calls
      .map((call) => '${call.method.trim()}(${call.args.trim()})')
      .join('; ');
}

_FluentParse _parseFluentChainWithRemainder(
  String text,
  List<String> lines,
  _LineCursor cursor,
  int lineNumber,
) {
  if (!text.trimLeft().startsWith('.')) {
    return _FluentParse(calls: [], remainder: text.trim(), advanced: false);
  }
  final startIndex = cursor.index;
  // Full lookahead preserves genuine multiline slash literals. The extractor
  // resolves ambiguous earlier closes within the candidate argument scope.
  final source = [text, ...lines.skip(startIndex + 1)].join('\n');
  final calls = <FluentCall>[];
  var position = _skipAsciiWhitespace(source, 0);
  var end = position;
  while (_hasCodeUnitAt(source, position, _dot)) {
    final callStart = position;
    position += 1;
    final nameStart = position;
    while (position < source.length) {
      final code = source.codeUnitAt(position);
      if (!_isAsciiAlphaNumeric(code) && code != _underscore) {
        break;
      }
      position += 1;
    }
    final method = source.substring(nameStart, position);
    end = position;
    position = _skipInlineWhitespace(source, position);
    if (_hasCodeUnitAt(source, position, _openParen)) {
      final paren = _extractParenContentWithEnd(source, position);
      if (paren == null) {
        throw SpecParseException(
          line:
              lineNumber +
              '\n'.allMatches(source.substring(0, callStart)).length,
          message: 'unterminated argument list for .$method',
        );
      }
      calls.add(FluentCall(method: method, args: paren.content));
      end = paren.closeIndex + 1;
    } else {
      calls.add(FluentCall(method: method, args: ''));
    }
    position = _skipInlineWhitespace(source, end);
  }
  final consumedLines = '\n'.allMatches(source.substring(0, end)).length;
  final advanced = consumedLines > 0;
  if (advanced) {
    cursor.index = startIndex + consumedLines + 1;
  }
  final lineEnd = source.indexOf('\n', end);
  return _FluentParse(
    calls: calls,
    remainder: source.substring(end, lineEnd < 0 ? null : lineEnd).trimLeft(),
    advanced: advanced,
  );
}

_ParenContent? _extractParenContentWithEnd(String text, [int start = 0]) {
  if (!_hasCodeUnitAt(text, start, _openParen)) {
    return null;
  }
  var depth = 1;
  int? close;
  var ambiguousRegex = false;
  for (var index = start + 1; index < text.length; index += 1) {
    final code = text.codeUnitAt(index);
    if (code == _doubleQuote ||
        code == _singleQuote ||
        (code == _slash && looksLikeActionRegexStart(text, index))) {
      if (code == _slash &&
          index + 1 < text.length &&
          (text[index + 1] == '(' || text[index + 1].trim().isEmpty)) {
        ambiguousRegex = true;
      }
      index = actionLiteralEnd(text, index) - 1;
    } else if (code == _openParen) {
      depth += 1;
    } else if (code == _closeParen) {
      depth -= 1;
      if (depth == 0) {
        close = index;
        break;
      }
    }
  }
  // Keep regex-first precedence when the complete argument list parses. A
  // division call cannot borrow a delimiter from a later body/rule operand.
  bool completeArguments(int end) {
    final source = '__fluent_arguments__(${text.substring(start + 1, end)})';
    try {
      final expression = parseActionExpression(source);
      return expression is ActionCallExpr &&
          expression.name == '__fluent_arguments__' &&
          !resolveActionExpressionContracts(
            expression,
          ).diagnostics.any((diagnostic) => diagnostic.code == 'raw_perl');
    } on ActionParseException {
      return false;
    } on FormatException {
      return false;
    }
  }

  if (ambiguousRegex && (close == null || !completeArguments(close))) {
    var candidate = text.indexOf(')', start + 1);
    while (candidate >= 0) {
      if (candidate != close && completeArguments(candidate)) {
        close = candidate;
        break;
      }
      candidate = text.indexOf(')', candidate + 1);
    }
  }
  return close == null
      ? null
      : _ParenContent(
          content: text.substring(start + 1, close),
          closeIndex: close,
        );
}

int _skipInlineWhitespace(String text, int start) {
  var position = start;
  while (position < text.length &&
      text[position] != '\n' &&
      text[position].trim().isEmpty) {
    position += 1;
  }
  return position;
}

int _skipAsciiWhitespace(String text, int start) {
  var position = start;
  while (position < text.length) {
    final code = text.codeUnitAt(position);
    if (code != _space &&
        code != _tab &&
        code != _lineFeed &&
        code != _carriageReturn) {
      break;
    }
    position += 1;
  }
  return position;
}

bool _hasCodeUnitAt(String text, int position, int expected) {
  return position < text.length && text.codeUnitAt(position) == expected;
}

bool _isAsciiAlphaNumeric(int code) {
  return _isAsciiAlphabetic(code) || (code >= _zero && code <= _nine);
}

bool _isAsciiAlphabetic(int code) {
  return (code >= _uppercaseA && code <= _uppercaseZ) ||
      (code >= _lowercaseA && code <= _lowercaseZ);
}

const _space = 0x20;
const _tab = 0x09;
const _lineFeed = 0x0a;
const _carriageReturn = 0x0d;
const _dot = 0x2e;
const _slash = 0x2f;
const _singleQuote = 0x27;
const _doubleQuote = 0x22;
const _openParen = 0x28;
const _closeParen = 0x29;
const _openBrace = 0x7b;
const _zero = 0x30;
const _nine = 0x39;
const _uppercaseA = 0x41;
const _uppercaseZ = 0x5a;
const _lowercaseA = 0x61;
const _lowercaseZ = 0x7a;
const _underscore = 0x5f;
