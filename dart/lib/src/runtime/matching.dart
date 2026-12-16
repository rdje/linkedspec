import '../ast/spec_ast.dart';

enum LinkedSpecParseMode {
  seek,
  consume;

  factory LinkedSpecParseMode.fromName(String name) {
    return switch (name) {
      'seek' => LinkedSpecParseMode.seek,
      'consume' => LinkedSpecParseMode.consume,
      _ => throw FormatException('unsupported parse mode $name'),
    };
  }

  String get jsonName {
    return switch (this) {
      LinkedSpecParseMode.seek => 'seek',
      LinkedSpecParseMode.consume => 'consume',
    };
  }
}

/// Compiled regex operations over either an SDK regex or a bounded matcher.
///
/// The view preserves the underlying pattern's identity. Matchers and SDK-input
/// alternatives construct it; arbitrary Pattern inputs are not accepted.
extension type RuntimeRegexPattern._(Pattern _value) implements Pattern {
  String get pattern => switch (_value) {
    RegExp regex => regex.pattern,
    _StructuralRegExp regex => regex.pattern,
    _ => throw StateError('Unknown runtime regex representation'),
  };

  bool get isCaseSensitive => switch (_value) {
    RegExp regex => regex.isCaseSensitive,
    _StructuralRegExp regex => regex.isCaseSensitive,
    _ => throw StateError('Unknown runtime regex representation'),
  };

  bool get isMultiLine => switch (_value) {
    RegExp regex => regex.isMultiLine,
    _StructuralRegExp regex => regex.isMultiLine,
    _ => throw StateError('Unknown runtime regex representation'),
  };

  bool get isUnicode => switch (_value) {
    RegExp regex => regex.isUnicode,
    _StructuralRegExp regex => regex.isUnicode,
    _ => throw StateError('Unknown runtime regex representation'),
  };

  bool get isDotAll => switch (_value) {
    RegExp regex => regex.isDotAll,
    _StructuralRegExp regex => regex.isDotAll,
    _ => throw StateError('Unknown runtime regex representation'),
  };

  Iterable<RuntimeRegexPatternMatch> allMatches(
    String input, [
    int start = 0,
  ]) => _value.allMatches(input, start).map(RuntimeRegexPatternMatch._);

  RuntimeRegexPatternMatch? firstMatch(String input) =>
      allMatches(input).firstOrNull;

  RuntimeRegexPatternMatch? matchAsPrefix(String input, [int start = 0]) {
    final match = _value.matchAsPrefix(input, start);
    return match == null ? null : RuntimeRegexPatternMatch._(match);
  }

  bool hasMatch(String input) => firstMatch(input) != null;

  String? stringMatch(String input) => firstMatch(input)?.group(0);
}

/// A raw match with positional and named captures and its compiled pattern view.
extension type RuntimeRegexPatternMatch._(Match _value) implements Match {
  RuntimeRegexPattern get pattern => RuntimeRegexPattern._(_value.pattern);

  Iterable<String> get groupNames => switch (_value) {
    RegExpMatch match => match.groupNames,
    _StructuralRegExpMatch match => match.groupNames,
    _ => throw StateError('Unknown runtime regex match representation'),
  };

  String? namedGroup(String name) => switch (_value) {
    RegExpMatch match => match.namedGroup(name),
    _StructuralRegExpMatch match => match.namedGroup(name),
    _ => throw StateError('Unknown runtime regex match representation'),
  };
}

final class RuntimeRegexAlternation {
  RuntimeRegexAlternation._(this.alternatives);

  factory RuntimeRegexAlternation.compile(
    Iterable<String> patterns, {
    bool caseSensitive = true,
    bool multiLine = false,
    bool unicode = false,
    bool dotAll = false,
  }) {
    return RuntimeRegexAlternation._(
      List.unmodifiable([
        for (final (index, pattern) in patterns.indexed)
          RuntimeRegexAlternative.fromPattern(
            index: index,
            pattern: pattern,
            regex: compileRuntimeRegex(
              pattern,
              caseSensitive: caseSensitive,
              multiLine: multiLine,
              unicode: unicode,
              dotAll: dotAll,
            ),
          ),
      ]),
    );
  }

  final List<RuntimeRegexAlternative> alternatives;

  bool get isEmpty => alternatives.isEmpty;

  RuntimeRegexMatch? match(
    String input,
    int codeUnitCursor, {
    LinkedSpecParseMode parseMode = LinkedSpecParseMode.seek,
  }) {
    return switch (parseMode) {
      LinkedSpecParseMode.seek => seekMatch(input, codeUnitCursor),
      LinkedSpecParseMode.consume => consumeMatch(input, codeUnitCursor),
    };
  }

  /// Match only the required authored alternative while preserving its index.
  RuntimeRegexMatch? matchAlternative(
    int alternativeIndex,
    String input,
    int codeUnitCursor, {
    LinkedSpecParseMode parseMode = LinkedSpecParseMode.seek,
  }) {
    if (alternativeIndex < 0 || alternativeIndex >= alternatives.length) {
      throw RangeError.index(
        alternativeIndex,
        alternatives,
        'alternativeIndex',
      );
    }
    final alternative = alternatives[alternativeIndex];
    final cursor = _clampCodeUnitOffset(input, codeUnitCursor);
    final RuntimeRegexPatternMatch? rawMatch;
    switch (parseMode) {
      case LinkedSpecParseMode.seek:
        rawMatch = alternative.regex.allMatches(input, cursor).firstOrNull;
      case LinkedSpecParseMode.consume:
        final prefix = alternative.regex.matchAsPrefix(input, cursor);
        rawMatch = prefix != null && prefix.start == cursor ? prefix : null;
    }
    if (rawMatch == null) {
      return null;
    }
    return RuntimeRegexMatch._fromPatternMatch(
      input: input,
      alternativeIndex: alternative.index,
      pattern: alternative.pattern,
      regex: alternative.regex,
      match: rawMatch,
    );
  }

  RuntimeRegexMatch? seekMatch(String input, int codeUnitCursor) {
    final cursor = _clampCodeUnitOffset(input, codeUnitCursor);
    RuntimeRegexMatch? best;
    for (final alternative in alternatives) {
      final rawMatch = alternative.regex.allMatches(input, cursor).firstOrNull;
      if (rawMatch == null) {
        continue;
      }
      final candidate = RuntimeRegexMatch._fromPatternMatch(
        input: input,
        alternativeIndex: alternative.index,
        pattern: alternative.pattern,
        regex: alternative.regex,
        match: rawMatch,
      );
      if (_isBetterSeekCandidate(candidate, best)) {
        best = candidate;
      }
    }
    return best;
  }

  RuntimeRegexMatch? consumeMatch(String input, int codeUnitCursor) {
    final cursor = _clampCodeUnitOffset(input, codeUnitCursor);
    for (final alternative in alternatives) {
      final rawMatch = alternative.regex.matchAsPrefix(input, cursor);
      if (rawMatch == null || rawMatch.start != cursor) {
        continue;
      }
      return RuntimeRegexMatch._fromPatternMatch(
        input: input,
        alternativeIndex: alternative.index,
        pattern: alternative.pattern,
        regex: alternative.regex,
        match: rawMatch,
      );
    }
    return null;
  }

  JsonObject toJson() {
    return {
      'patterns': [for (final alternative in alternatives) alternative.pattern],
    };
  }
}

final class RuntimeRegexAlternative {
  const RuntimeRegexAlternative({
    required this.index,
    required this.pattern,
    required RegExp regex,
  }) : _regex = regex;

  const RuntimeRegexAlternative.fromPattern({
    required this.index,
    required this.pattern,
    required RuntimeRegexPattern regex,
  }) : _regex = regex;

  final int index;
  final String pattern;
  final Pattern _regex;

  RuntimeRegexPattern get regex => RuntimeRegexPattern._(_regex);
}

final class RuntimeRegexMatch {
  RuntimeRegexMatch._({
    required this.input,
    required this.alternativeIndex,
    required this.pattern,
    required this.codeUnitStart,
    required this.codeUnitEnd,
    required this.groups,
    required this.captures,
    required List<int> captureGroupIndices,
    required int captureRegexOptions,
    required this.named,
  }) : _captureGroupIndices = captureGroupIndices,
       _captureRegexOptions = captureRegexOptions;

  factory RuntimeRegexMatch.reindexed(
    RuntimeRegexMatch match,
    int alternativeIndex,
  ) {
    return RuntimeRegexMatch._(
      input: match.input,
      alternativeIndex: alternativeIndex,
      pattern: match.pattern,
      codeUnitStart: match.codeUnitStart,
      codeUnitEnd: match.codeUnitEnd,
      groups: match.groups,
      captures: match.captures,
      captureGroupIndices: match._captureGroupIndices,
      captureRegexOptions: match._captureRegexOptions,
      named: match.named,
    );
  }

  factory RuntimeRegexMatch._fromPatternMatch({
    required String input,
    required int alternativeIndex,
    required String pattern,
    required RuntimeRegexPattern regex,
    required RuntimeRegexPatternMatch match,
  }) {
    final groups = <String>[];
    final captures = <String>[];
    final captureGroupIndices = <int>[];
    for (var index = 0; index <= match.groupCount; index += 1) {
      final value = match.group(index);
      if (index == 0) {
        groups.add(value ?? '');
        continue;
      }
      if (value != null) {
        captures.add(value);
        captureGroupIndices.add(index);
      }
      groups.add(value ?? '');
    }

    final named = <String, String>{};
    for (final name in match.groupNames) {
      final value = match.namedGroup(name);
      if (value != null) {
        named[name] = value;
      }
    }

    return RuntimeRegexMatch._(
      input: input,
      alternativeIndex: alternativeIndex,
      pattern: pattern,
      codeUnitStart: match.start,
      codeUnitEnd: match.end,
      groups: List.unmodifiable(groups),
      captures: List.unmodifiable(captures),
      captureGroupIndices: List.unmodifiable(captureGroupIndices),
      captureRegexOptions: _runtimeRegexOptions(regex),
      named: Map.unmodifiable(named),
    );
  }

  final String input;
  final int alternativeIndex;
  final String pattern;
  final int codeUnitStart;
  final int codeUnitEnd;
  final List<String> groups;
  final List<String> captures;
  final List<int> _captureGroupIndices;
  final int _captureRegexOptions;
  List<({int start, int end})?>? _stagedCaptureSpanCache;
  final Map<String, String> named;

  String get text => groups.firstOrNull ?? '';
  int get codeUnitLength => codeUnitEnd - codeUnitStart;
  int get charStart => codeUnitOffsetToCharOffset(input, codeUnitStart);
  int get charEnd => codeUnitOffsetToCharOffset(input, codeUnitEnd);
  int get charLength => charEnd - charStart;
  bool get isZeroWidth => codeUnitStart == codeUnitEnd;

  LineColumn get startLineColumn {
    return lineColumnAtCodeUnitOffset(input, codeUnitStart);
  }

  String? namedCapture(String name) => named[name];

  bool madeProgressFrom(int codeUnitCursor) {
    return codeUnitEnd > _clampCodeUnitOffset(input, codeUnitCursor);
  }

  bool isZeroProgressFrom(int codeUnitCursor) {
    return codeUnitEnd == _clampCodeUnitOffset(input, codeUnitCursor);
  }

  JsonObject toJson() {
    final lineColumn = startLineColumn;
    return {
      'alternative_index': alternativeIndex,
      'pattern': pattern,
      'text': text,
      'code_unit_start': codeUnitStart,
      'code_unit_end': codeUnitEnd,
      'code_unit_length': codeUnitLength,
      'char_start': charStart,
      'char_end': charEnd,
      'char_length': charLength,
      'line': lineColumn.line,
      'column': lineColumn.column,
      'groups': groups,
      'captures': captures,
      'named': named,
      'zero_width': isZeroWidth,
    };
  }
}

/// Returns one live-regex-proven participating-capture range for the private
/// staged-provenance carrier, or `null` when bounded instrumentation cannot
/// preserve and prove the original match.
///
/// This internal module function deliberately is not exported by the package
/// umbrella. Existing match JSON and public capture helpers remain unchanged.
({int start, int end})? stagedCaptureCodeUnitSpan(
  RuntimeRegexMatch match,
  int compactCaptureIndex,
) {
  if (compactCaptureIndex < 0 || compactCaptureIndex >= match.captures.length) {
    return null;
  }
  final spans = match._stagedCaptureSpanCache ??= List.unmodifiable(
    _recoverCaptureCodeUnitSpans(
      pattern: match.pattern,
      input: match.input,
      matchStart: match.codeUnitStart,
      matchEnd: match.codeUnitEnd,
      matchText: match.text,
      regexOptions: match._captureRegexOptions,
      captureGroupIndices: match._captureGroupIndices,
      captures: match.captures,
    ),
  );
  return spans[compactCaptureIndex];
}

final class _CapturePatternGroup {
  const _CapturePatternGroup({
    required this.index,
    required this.contentStart,
    required this.close,
  });

  final int index;
  final int contentStart;
  final int close;
}

final class _OpenPatternGroup {
  const _OpenPatternGroup({
    required this.captureIndex,
    required this.contentStart,
  });

  final int? captureIndex;
  final int? contentStart;
}

List<({int start, int end})?> _recoverCaptureCodeUnitSpans({
  required String pattern,
  required String input,
  required int matchStart,
  required int matchEnd,
  required String matchText,
  required int regexOptions,
  required List<int> captureGroupIndices,
  required List<String> captures,
}) {
  final unavailable = List<({int start, int end})?>.filled(
    captures.length,
    null,
  );
  if (captures.isEmpty) {
    return unavailable;
  }
  final groups = _parseCapturePatternGroups(pattern);
  if (groups == null) {
    return unavailable;
  }
  final byIndex = <int, _CapturePatternGroup>{
    for (final group in groups) group.index: group,
  };
  final result = <({int start, int end})?>[];
  for (var index = 0; index < captures.length; index += 1) {
    final group = byIndex[captureGroupIndices[index]];
    if (group == null) {
      return unavailable;
    }
    final span = _instrumentedCaptureSpan(
      pattern: pattern,
      group: group,
      input: input,
      matchStart: matchStart,
      matchEnd: matchEnd,
      matchText: matchText,
      regexOptions: regexOptions,
    );
    if (span == null ||
        input.substring(span.start, span.end) != captures[index]) {
      return unavailable;
    }
    result.add(span);
  }
  return result;
}

({int start, int end})? _instrumentedCaptureSpan({
  required String pattern,
  required _CapturePatternGroup group,
  required String input,
  required int matchStart,
  required int matchEnd,
  required String matchText,
  required int regexOptions,
}) {
  var startName = 'lsStagedStart${group.index}';
  var endName = 'lsStagedEnd${group.index}';
  while (pattern.contains('?<$startName>') || pattern.contains('?<$endName>')) {
    startName = '${startName}x';
    endName = '${endName}x';
  }
  final startProbe = '(?=(?<$startName>[\\s\\S]*))';
  final endProbe = '(?=(?<$endName>[\\s\\S]*))';
  final instrumented =
      '${pattern.substring(0, group.contentStart)}'
      '$startProbe${pattern.substring(group.contentStart, group.close)}'
      '$endProbe${pattern.substring(group.close)}';
  try {
    final instrumentedRegex = compileRuntimeRegex(
      instrumented,
      caseSensitive: regexOptions & 1 != 0,
      multiLine: regexOptions & 2 != 0,
      unicode: regexOptions & 4 != 0,
      dotAll: regexOptions & 8 != 0,
    );
    final raw = instrumentedRegex.matchAsPrefix(input, matchStart);
    if (raw == null ||
        raw.start != matchStart ||
        raw.end != matchEnd ||
        raw.group(0) != matchText) {
      return null;
    }
    final startSuffix = raw.namedGroup(startName);
    final endSuffix = raw.namedGroup(endName);
    if (startSuffix == null || endSuffix == null) {
      return null;
    }
    final start = input.length - startSuffix.length;
    final end = input.length - endSuffix.length;
    if (start < matchStart || end < start || end > matchEnd) {
      return null;
    }
    return (start: start, end: end);
  } on FormatException {
    return null;
  }
}

int _runtimeRegexOptions(RuntimeRegexPattern regex) {
  return (regex.isCaseSensitive ? 1 : 0) |
      (regex.isMultiLine ? 2 : 0) |
      (regex.isUnicode ? 4 : 0) |
      (regex.isDotAll ? 8 : 0);
}

List<_CapturePatternGroup>? _parseCapturePatternGroups(String pattern) {
  final completed = <_CapturePatternGroup>[];
  final stack = <_OpenPatternGroup>[];
  var captureIndex = 0;
  var escaped = false;
  var inClass = false;
  for (var index = 0; index < pattern.length; index += 1) {
    final char = pattern[index];
    if (escaped) {
      if (!inClass && RegExp(r'[1-9]').hasMatch(char)) {
        return null;
      }
      escaped = false;
      continue;
    }
    if (char == r'\') {
      escaped = true;
      continue;
    }
    if (char == '[' && !inClass) {
      inClass = true;
      continue;
    }
    if (char == ']' && inClass) {
      inClass = false;
      continue;
    }
    if (inClass) {
      continue;
    }
    if (char == '(') {
      final contentStart = _captureGroupContentStart(pattern, index);
      final currentCaptureIndex = contentStart == null ? null : ++captureIndex;
      stack.add(
        _OpenPatternGroup(
          captureIndex: currentCaptureIndex,
          contentStart: contentStart,
        ),
      );
      continue;
    }
    if (char != ')') {
      continue;
    }
    if (stack.isEmpty) {
      return null;
    }
    final open = stack.removeLast();
    if (open.captureIndex != null) {
      completed.add(
        _CapturePatternGroup(
          index: open.captureIndex!,
          contentStart: open.contentStart!,
          close: index,
        ),
      );
    }
  }
  if (escaped || inClass || stack.isNotEmpty) {
    return null;
  }
  completed.sort((left, right) => left.index.compareTo(right.index));
  return completed;
}

int? _captureGroupContentStart(String pattern, int openIndex) {
  if (openIndex + 1 >= pattern.length || pattern[openIndex + 1] != '?') {
    return openIndex + 1;
  }
  if (openIndex + 2 >= pattern.length) {
    return null;
  }
  final marker = pattern[openIndex + 2];
  final named =
      marker == '<' ||
      (marker == 'P' &&
          openIndex + 3 < pattern.length &&
          pattern[openIndex + 3] == '<');
  if (!named) {
    return null;
  }
  final nameStart = marker == '<' ? openIndex + 3 : openIndex + 4;
  if (nameStart >= pattern.length) {
    return null;
  }
  final lookbehindMarker = pattern[nameStart];
  if (marker == '<' && (lookbehindMarker == '=' || lookbehindMarker == '!')) {
    return null;
  }
  final close = pattern.indexOf('>', nameStart);
  return close < 0 ? null : close + 1;
}

_StructuralRegExp? _compileStructuralRegex(
  String pattern, {
  required bool caseSensitive,
  required bool multiLine,
  required bool unicode,
  required bool dotAll,
}) {
  final kind = _StructuralRegexKind.fromPattern(pattern);
  if (kind == null) {
    return null;
  }
  return _StructuralRegExp(
    pattern,
    kind: kind,
    isCaseSensitive: caseSensitive,
    isMultiLine: multiLine,
    isUnicode: unicode,
    isDotAll: dotAll,
  );
}

const _specLineEnd = r'(?=\r?$))';
const _specCommentOrLineEnd = r'(?=#|\r?$))';
const _specLifecycleLineBlockPrefix =
    r'''(?m:^[ \t]*(I|LS|LE|LX|E|EX|IT)[ \t]*(?<blkLBL>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkLBL))*+\})[ \t]*''';
const _specStandaloneLifecycleBlockPattern =
    r'''(?m:^[ \t]*(?<blkSLB>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkSLB))*+\})[ \t]*(?=\r?$))''';
const _specStandaloneLifecycleMemberPattern =
    r'''(?:\G\s*|(?m:^[ \t]*))(?<blkSLB>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkSLB))*+\})''';
const _specBareHeaderPrefix =
    r'(?m:(?:^|(?<inline_bare>\G)(?![ \t]*(?:I|LS|LE|LX|E|EX|IT)(?!\w)))[ \t]*';
const _specBarePlainSuffix =
    r')[ \t]*(?:\[[ \t]*(?<selector>[^\]\s]+)[ \t]*\][ \t]*)?[ \t]*';
const _specBareFluentLifecycleGuard = r'(?!(?:I|LS|LE|LX|E|EX|IT)\s*\.)';
const _specFunctionBodyTokenPrefix = r'\/\/[^\n]*|#[^\n]*|';
const _specFunctionBodyTokenSuffix = r'|\/|(?&blk';
const _specFunctionBodyOpen = r'>\{(?:';
const _specFunctionBodyTextBranch = r'''|[^{}"'\/#]++''';

enum _StructuralRegexKind {
  squareBrackets,
  ebnfReturnScalar,
  ebnfReturnArray,
  ebnfReturnObject,
  specActionBlock,
  specActionFluent,
  specBlindBlock,
  specBlindFluent,
  specBareBlock,
  specBareFluent,
  specBarePlain,
  specLifecycleLineBlock,
  specStandaloneLifecycleBlock,
  specStandaloneLifecycleMember,
  specLifecycleBlock,
  specLifecycleFluent,
  specFunctionDefinition;

  static _StructuralRegexKind? fromPattern(String pattern) {
    if (pattern == r'(\[(?:[^\[\]]++|(?R))+\])') {
      return _StructuralRegexKind.squareBrackets;
    }
    if (pattern ==
        r'->\s*\K(?:\$\d+|"[^"]*"|'
            "'"
            r"[^']*'"
            r')') {
      return _StructuralRegexKind.ebnfReturnScalar;
    }
    if (pattern.startsWith(r'->\s*\K(?&array_structure)(?(DEFINE)')) {
      return _StructuralRegexKind.ebnfReturnArray;
    }
    if (pattern.startsWith(r'->\s*\K(?&object_structure)(?(DEFINE)')) {
      return _StructuralRegexKind.ebnfReturnObject;
    }
    if (pattern.startsWith(r'->[ \t]*((?:') && pattern.contains('(?<blkAB>')) {
      return _StructuralRegexKind.specActionBlock;
    }
    if (pattern.startsWith(r'->[ \t]*(') && pattern.contains('(?<chAF>')) {
      return _StructuralRegexKind.specActionFluent;
    }
    if (pattern.startsWith(r'=>[ \t]*(') && pattern.contains('(?<blkBB>')) {
      return _StructuralRegexKind.specBlindBlock;
    }
    if (pattern.startsWith(r'=>[ \t]*(') && pattern.contains('(?<chBF>')) {
      return _StructuralRegexKind.specBlindFluent;
    }
    final legacyBare = pattern.startsWith(r'(?m:^[ \t]*(');
    if ((legacyBare ||
            pattern.startsWith('${_specBareHeaderPrefix}(?<targets>')) &&
        pattern.contains('(?<blkBE>')) {
      return _StructuralRegexKind.specBareBlock;
    }
    final headerBareTarget = pattern.startsWith(
      '${_specBareHeaderPrefix}(?<target>',
    );
    if ((legacyBare || headerBareTarget) && pattern.contains('(?<blkBEF>')) {
      return _StructuralRegexKind.specBareFluent;
    }
    if (headerBareTarget &&
        (pattern.endsWith('$_specBarePlainSuffix$_specLineEnd') ||
            pattern.endsWith('$_specBarePlainSuffix$_specCommentOrLineEnd'))) {
      return _StructuralRegexKind.specBarePlain;
    }
    if (pattern == '$_specLifecycleLineBlockPrefix$_specLineEnd' ||
        pattern == '$_specLifecycleLineBlockPrefix$_specCommentOrLineEnd') {
      return _StructuralRegexKind.specLifecycleLineBlock;
    }
    if (pattern == _specStandaloneLifecycleBlockPattern) {
      return _StructuralRegexKind.specStandaloneLifecycleBlock;
    }
    if (pattern == _specStandaloneLifecycleMemberPattern) {
      return _StructuralRegexKind.specStandaloneLifecycleMember;
    }
    if (pattern.startsWith(r'(I|LS|LE|LX|E|EX|IT)[ \t]*(?<blkLB>') ||
        pattern.startsWith(r'(\w++)[ \t]*(?<blkLB>')) {
      return _StructuralRegexKind.specLifecycleBlock;
    }
    if (pattern.startsWith(r'(I|LS|LE|LX|E|EX|IT)(?<chLF>') ||
        pattern.startsWith(r'(\w++)(?<chLF>')) {
      return _StructuralRegexKind.specLifecycleFluent;
    }
    if (pattern.startsWith(r'fn[ \t]+') &&
        (pattern.contains('(?<blkFN>') || pattern.contains('(?<blkVFN>'))) {
      return _StructuralRegexKind.specFunctionDefinition;
    }
    return null;
  }
}

RegExp? _compileSpecStructuralPrefix(
  String pattern,
  _StructuralRegexKind kind, {
  required bool caseSensitive,
  required bool unicode,
}) {
  switch (kind) {
    case _StructuralRegexKind.specActionBlock:
      final label = _specRuleLabelAtom(pattern, r'->[ \t]*((?:');
      return RegExp(
        '->[ \\t]*((?:$label[ \\t]*(?:\\[[ \\t]*\\d+[ \\t]*\\][ \\t]*)?)'
        '(?:[ \\t]*\\|[ \\t]*$label[ \\t]*(?:\\[[ \\t]*\\d+[ \\t]*\\][ \\t]*)?)*)[ \\t]*',
        caseSensitive: caseSensitive,
        unicode: unicode,
      );
    case _StructuralRegexKind.specActionFluent:
      final label = _specRuleLabelAtom(pattern, r'->[ \t]*(');
      return RegExp(
        '->[ \\t]*($label)[ \\t]*(?:\\[[ \\t]*\\d+[ \\t]*\\][ \\t]*)?',
        caseSensitive: caseSensitive,
        unicode: unicode,
      );
    case _StructuralRegexKind.specBlindBlock:
    case _StructuralRegexKind.specBlindFluent:
      final label = _specRuleLabelAtom(pattern, r'=>[ \t]*(');
      return RegExp(
        '=>[ \\t]*($label)[ \\t]*',
        caseSensitive: caseSensitive,
        unicode: unicode,
      );
    case _StructuralRegexKind.specBareBlock:
      final header = pattern.startsWith(_specBareHeaderPrefix);
      final label = _specRuleLabelAtom(
        pattern,
        header ? '${_specBareHeaderPrefix}(?<targets>' : r'(?m:^[ \t]*(',
      );
      final start = header ? '' : '^';
      final selector = header ? r'[^\]\s]+' : r'\d+';
      return RegExp(
        '$start[ \\t]*($label(?:[ \\t]*\\[[ \\t]*$selector[ \\t]*\\])?'
        '(?:[ \\t]*\\|[ \\t]*$label(?:[ \\t]*\\[[ \\t]*$selector[ \\t]*\\])?)*)[ \\t]*',
        caseSensitive: caseSensitive,
        multiLine: true,
        unicode: unicode,
      );
    case _StructuralRegexKind.specBareFluent:
    case _StructuralRegexKind.specBarePlain:
      final header = pattern.startsWith(_specBareHeaderPrefix);
      final labelPrefix = header
          ? '${_specBareHeaderPrefix}(?<target>'
          : r'(?m:^[ \t]*(';
      final guard =
          pattern.startsWith('$labelPrefix$_specBareFluentLifecycleGuard')
          ? _specBareFluentLifecycleGuard
          : '';
      final label = _specRuleLabelAtom(pattern, '$labelPrefix$guard');
      final start = header ? '' : '^';
      final selector = header ? r'[^\]\s]+' : r'\d+';
      return RegExp(
        '$start[ \\t]*($guard$label)[ \\t]*(?:\\[[ \\t]*($selector)[ \\t]*\\][ \\t]*)?',
        caseSensitive: caseSensitive,
        multiLine: true,
        unicode: unicode,
      );
    case _StructuralRegexKind.specLifecycleLineBlock:
      return RegExp(
        r'^[ \t]*(I|LS|LE|LX|E|EX|IT)[ \t]*',
        caseSensitive: caseSensitive,
        multiLine: true,
      );
    case _StructuralRegexKind.specStandaloneLifecycleBlock:
    case _StructuralRegexKind.specStandaloneLifecycleMember:
      return RegExp(r'^[ \t]*', caseSensitive: caseSensitive, multiLine: true);
    case _StructuralRegexKind.specLifecycleBlock:
      return RegExp(
        pattern.startsWith('(I|')
            ? r'(I|LS|LE|LX|E|EX|IT)[ \t]*'
            : r'(\w+)[ \t]*',
        caseSensitive: caseSensitive,
      );
    case _StructuralRegexKind.specLifecycleFluent:
      return RegExp(
        pattern.startsWith('(I|') ? r'(I|LS|LE|LX|E|EX|IT)' : r'(\w+)',
        caseSensitive: caseSensitive,
      );
    case _StructuralRegexKind.specFunctionDefinition:
      final body = pattern.indexOf(
        pattern.contains('(?<blkVFN>') ? '(?<blkVFN>' : '(?<blkFN>',
      );
      return RegExp(pattern.substring(0, body), caseSensitive: caseSensitive);
    case _StructuralRegexKind.squareBrackets:
    case _StructuralRegexKind.ebnfReturnScalar:
    case _StructuralRegexKind.ebnfReturnArray:
    case _StructuralRegexKind.ebnfReturnObject:
      return null;
  }
}

String _specRuleLabelAtom(String pattern, String prefix) {
  if (!pattern.startsWith(prefix)) {
    throw FormatException('unsupported self-hosted rule-label prefix', pattern);
  }
  final start = prefix.length;
  if (pattern.startsWith(r'\w+', start)) {
    return r'\w+';
  }
  if (start >= pattern.length || pattern.codeUnitAt(start) != _openBracket) {
    throw FormatException('missing self-hosted rule-label class', pattern);
  }
  final end = pattern.indexOf(']+', start);
  if (end < 0) {
    throw FormatException('unterminated self-hosted rule-label class', pattern);
  }
  return pattern.substring(start, end + 2);
}

final class _StructuralRegExp implements Pattern {
  _StructuralRegExp(
    this.pattern, {
    required this.kind,
    required bool isCaseSensitive,
    required bool isMultiLine,
    required bool isUnicode,
    required bool isDotAll,
  }) : _isCaseSensitive = isCaseSensitive,
       _isMultiLine = isMultiLine,
       _isUnicode = isUnicode,
       _isDotAll = isDotAll,
       _hasBareHeader = pattern.startsWith(_specBareHeaderPrefix),
       _allowsTrailingComment = pattern.endsWith(_specCommentOrLineEnd) {
    _specPrefix = _compileSpecStructuralPrefix(
      pattern,
      kind,
      caseSensitive: isCaseSensitive,
      unicode: isUnicode,
    );
  }

  final _StructuralRegexKind kind;

  final String pattern;

  final bool _isCaseSensitive;
  final bool _isMultiLine;
  final bool _isUnicode;
  final bool _isDotAll;
  final bool _hasBareHeader;
  final bool _allowsTrailingComment;
  late final RegExp? _specPrefix;
  late final RegExp? _functionBodyToken = _compileFunctionBodyToken();
  static final _cursorWhitespacePrefix = RegExp(r'\s*');
  static final _bareTargetSeparator = RegExp(r'[ \t\[|]');
  static const _lifecycleMarkers = {'I', 'LS', 'LE', 'LX', 'E', 'EX', 'IT'};

  bool get isCaseSensitive => _isCaseSensitive;

  bool get isMultiLine => _isMultiLine;

  bool get isUnicode => _isUnicode;

  bool get isDotAll => _isDotAll;

  RegExp? _compileFunctionBodyToken() {
    final comments = pattern.indexOf(_specFunctionBodyTokenPrefix);
    final opening = pattern.indexOf(_specFunctionBodyOpen);
    if (comments < 0 || opening < 0) {
      return null;
    }
    final text = pattern.indexOf(_specFunctionBodyTextBranch, comments);
    final start = text < 0 ? comments : opening + _specFunctionBodyOpen.length;
    final end = text < 0
        ? pattern.indexOf(_specFunctionBodyTokenSuffix, comments)
        : text;
    if (end < start) {
      return null;
    }
    return RegExp(
      pattern.substring(start, end),
      caseSensitive: _isCaseSensitive,
      unicode: _isUnicode,
      dotAll: _isDotAll,
    );
  }

  @override
  Iterable<_StructuralRegExpMatch> allMatches(
    String input, [
    int start = 0,
  ]) sync* {
    var cursor = _clampCodeUnitOffset(input, start);
    var cursorAnchor = cursor;
    while (cursor <= input.length) {
      final match = _matchAt(input, cursor, cursorAnchor: cursorAnchor);
      if (match != null) {
        yield match;
        cursor = match.end > cursor ? match.end : cursor + 1;
        cursorAnchor = cursor;
        continue;
      }
      cursor += 1;
    }
  }

  _StructuralRegExpMatch? firstMatch(String input) {
    return allMatches(input).firstOrNull;
  }

  bool hasMatch(String input) {
    return firstMatch(input) != null;
  }

  @override
  _StructuralRegExpMatch? matchAsPrefix(String input, [int start = 0]) {
    return _matchAt(input, _clampCodeUnitOffset(input, start));
  }

  String? stringMatch(String input) {
    return firstMatch(input)?.group(0);
  }

  _StructuralRegExpMatch? _matchAt(
    String input,
    int start, {
    int? cursorAnchor,
  }) {
    return switch (kind) {
      _StructuralRegexKind.squareBrackets => _matchSquareBrackets(input, start),
      _StructuralRegexKind.ebnfReturnScalar => _matchEbnfReturnScalar(
        input,
        start,
      ),
      _StructuralRegexKind.ebnfReturnArray => _matchEbnfReturnStructure(
        input,
        start,
        open: _openBracket,
        close: _closeBracket,
      ),
      _StructuralRegexKind.ebnfReturnObject => _matchEbnfReturnStructure(
        input,
        start,
        open: _openBrace,
        close: _closeBrace,
      ),
      _StructuralRegexKind.specActionBlock => _matchSpecActionBlock(
        input,
        start,
      ),
      _StructuralRegexKind.specActionFluent => _matchSpecFluent(
        input,
        start,
        prefix: _specPrefix!,
        blockName: 'blkAF',
        chainName: 'chAF',
      ),
      _StructuralRegexKind.specBlindBlock => _matchSpecBlock(
        input,
        start,
        prefix: _specPrefix!,
        blockName: 'blkBB',
      ),
      _StructuralRegexKind.specBlindFluent => _matchSpecFluent(
        input,
        start,
        prefix: _specPrefix!,
        blockName: 'blkBF',
        chainName: 'chBF',
      ),
      _StructuralRegexKind.specBareBlock => _matchSpecBareBlock(
        input,
        start,
        cursorAnchor,
      ),
      _StructuralRegexKind.specBareFluent => _matchSpecBareFluent(
        input,
        start,
        cursorAnchor,
      ),
      _StructuralRegexKind.specBarePlain => _matchSpecBarePlain(
        input,
        start,
        cursorAnchor,
      ),
      _StructuralRegexKind.specLifecycleLineBlock => _matchSpecBlock(
        input,
        start,
        prefix: _specPrefix!,
        blockName: 'blkLBL',
        completeLine: true,
      ),
      _StructuralRegexKind.specStandaloneLifecycleBlock =>
        _matchSpecStandaloneLifecycleBlock(input, start),
      _StructuralRegexKind.specStandaloneLifecycleMember =>
        _matchSpecStandaloneLifecycleBlock(
          input,
          start,
          atCursorStart: cursorAnchor == null || cursorAnchor == start,
          completeLine: false,
        ),
      _StructuralRegexKind.specLifecycleBlock => _matchSpecBlock(
        input,
        start,
        prefix: _specPrefix!,
        blockName: 'blkLB',
      ),
      _StructuralRegexKind.specLifecycleFluent => _matchSpecFluent(
        input,
        start,
        prefix: _specPrefix!,
        blockName: 'blkLF',
        chainName: 'chLF',
      ),
      _StructuralRegexKind.specFunctionDefinition => _matchSpecFunction(
        input,
        start,
      ),
    };
  }

  _StructuralRegExpMatch? _matchSquareBrackets(String input, int start) {
    if (!_hasCodeUnit(input, start, _openBracket)) {
      return null;
    }
    final end = _parseBalanced(input, start, _openBracket, _closeBracket);
    if (end == null || end == start + 2) {
      return null;
    }
    final text = input.substring(start, end);
    return _match(input, start, end, [text, text]);
  }

  _StructuralRegExpMatch? _matchEbnfReturnScalar(String input, int start) {
    final valueStart = _ebnfReturnValueStart(input, start);
    if (valueStart == null) {
      return null;
    }
    final first = input.codeUnitAt(valueStart);
    int? end;
    if (first == _dollar) {
      var cursor = valueStart + 1;
      while (cursor < input.length && _isDigitCode(input.codeUnitAt(cursor))) {
        cursor += 1;
      }
      if (cursor > valueStart + 1) {
        end = cursor;
      }
    } else if (first == _doubleQuote || first == _singleQuote) {
      end = _parseSimpleQuoted(input, valueStart, first);
    }
    if (end == null) {
      return null;
    }
    return _match(input, valueStart, end, [input.substring(valueStart, end)]);
  }

  _StructuralRegExpMatch? _matchEbnfReturnStructure(
    String input,
    int start, {
    required int open,
    required int close,
  }) {
    final valueStart = _ebnfReturnValueStart(input, start);
    if (valueStart == null || !_hasCodeUnit(input, valueStart, open)) {
      return null;
    }
    final end = _parseBalanced(input, valueStart, open, close);
    if (end == null) {
      return null;
    }
    return _match(input, valueStart, end, [input.substring(valueStart, end)]);
  }

  int? _ebnfReturnValueStart(String input, int start) {
    if (start + 2 > input.length ||
        input.codeUnitAt(start) != _hyphen ||
        input.codeUnitAt(start + 1) != _greaterThan) {
      return null;
    }
    return _skipWhitespace(input, start + 2);
  }

  _StructuralRegExpMatch? _matchSpecActionBlock(String input, int start) {
    final prefix = _specPrefix!.matchAsPrefix(input, start);
    if (prefix == null) {
      return null;
    }
    final blockStart = prefix.end;
    final blockEnd = _parseBalancedCodeBlock(input, blockStart);
    if (blockEnd == null) {
      return null;
    }
    final block = input.substring(blockStart, blockEnd);
    return _match(
      input,
      start,
      blockEnd,
      [input.substring(start, blockEnd), prefix.group(1), block],
      named: {'blkAB': block},
    );
  }

  ({Match prefix, bool inline})? _matchSpecBarePrefix(
    String input,
    int start,
    int? cursorAnchor,
  ) {
    final inline =
        _hasBareHeader &&
        start != 0 &&
        !_hasCodeUnit(input, start - 1, _lineFeed);
    // Seeking may discover another physical line, but only the original
    // search cursor supplies the inline alternative.
    if (inline && cursorAnchor != null && cursorAnchor != start) {
      return null;
    }
    final prefix = _specPrefix!.matchAsPrefix(input, start);
    if (prefix == null) {
      return null;
    }
    if (inline) {
      final target = prefix.group(1)!.split(_bareTargetSeparator).first;
      if (_lifecycleMarkers.contains(
        _isCaseSensitive ? target : target.toUpperCase(),
      )) {
        return null;
      }
    }
    return (prefix: prefix, inline: inline);
  }

  _StructuralRegExpMatch? _matchSpecBareBlock(
    String input,
    int start,
    int? cursorAnchor,
  ) {
    final match = _matchSpecBarePrefix(input, start, cursorAnchor);
    if (match == null) {
      return null;
    }
    final prefix = match.prefix;
    final blockStart = prefix.end;
    final blockEnd = _parseBalancedCodeBlock(input, blockStart);
    if (blockEnd == null) {
      return null;
    }
    final end = _physicalLineMatchEnd(
      input,
      blockEnd,
      allowComment: _allowsTrailingComment,
    );
    if (end == null) {
      return null;
    }
    final block = input.substring(blockStart, blockEnd);
    final targets = prefix.group(1)!;
    return _match(
      input,
      start,
      end,
      [
        input.substring(start, end),
        if (_hasBareHeader) match.inline ? '' : null,
        targets,
        block,
      ],
      named: {
        if (match.inline) 'inline_bare': '',
        if (_hasBareHeader) 'targets': targets,
        'blkBE': block,
      },
    );
  }

  _StructuralRegExpMatch? _matchSpecBareFluent(
    String input,
    int start,
    int? cursorAnchor,
  ) {
    final match = _matchSpecBarePrefix(input, start, cursorAnchor);
    if (match == null) {
      return null;
    }
    final prefix = match.prefix;
    final chainStart = prefix.end;
    final chainEnd = _parseFluentChain(input, chainStart);
    if (chainEnd == null) {
      return null;
    }
    var contentEnd = chainEnd;
    String? block;
    final afterChain = _skipWhitespace(input, chainEnd);
    if (_hasCodeUnit(input, afterChain, _openBrace)) {
      final blockEnd = _parseBalancedCodeBlock(input, afterChain);
      if (blockEnd == null) {
        return null;
      }
      block = input.substring(afterChain, blockEnd);
      contentEnd = blockEnd;
    }
    final end = _physicalLineMatchEnd(
      input,
      contentEnd,
      allowComment: _allowsTrailingComment,
    );
    if (end == null) {
      return null;
    }
    final chain = input.substring(chainStart, chainEnd);
    final target = prefix.group(1)!;
    final selector = prefix.group(2);
    return _match(
      input,
      start,
      end,
      [
        input.substring(start, end),
        if (_hasBareHeader) match.inline ? '' : null,
        target,
        selector,
        chain,
        block,
      ],
      named: {
        if (match.inline) 'inline_bare': '',
        if (_hasBareHeader) 'target': target,
        if (_hasBareHeader && selector != null) 'selector': selector,
        if (_hasBareHeader) 'chain': chain,
        if (block != null) 'blkBEF': block,
      },
    );
  }

  _StructuralRegExpMatch? _matchSpecBarePlain(
    String input,
    int start,
    int? cursorAnchor,
  ) {
    final match = _matchSpecBarePrefix(input, start, cursorAnchor);
    if (match == null) {
      return null;
    }
    final end = _physicalLineMatchEnd(
      input,
      match.prefix.end,
      allowComment: _allowsTrailingComment,
    );
    if (end == null) {
      return null;
    }
    final target = match.prefix.group(1)!;
    final selector = match.prefix.group(2);
    return _match(
      input,
      start,
      end,
      [input.substring(start, end), match.inline ? '' : null, target, selector],
      named: {
        if (match.inline) 'inline_bare': '',
        'target': target,
        if (selector != null) 'selector': selector,
      },
    );
  }

  _StructuralRegExpMatch? _matchSpecBlock(
    String input,
    int start, {
    required RegExp prefix,
    required String blockName,
    bool completeLine = false,
  }) {
    final prefixMatch = prefix.matchAsPrefix(input, start);
    if (prefixMatch == null) {
      return null;
    }
    final blockStart = prefixMatch.end;
    final blockEnd = _parseBalancedCodeBlock(input, blockStart);
    if (blockEnd == null) {
      return null;
    }
    final end = completeLine
        ? _physicalLineMatchEnd(
            input,
            blockEnd,
            allowComment: _allowsTrailingComment,
          )
        : blockEnd;
    if (end == null) {
      return null;
    }
    final block = input.substring(blockStart, blockEnd);
    return _match(
      input,
      start,
      end,
      [input.substring(start, end), prefixMatch.group(1), block],
      named: {blockName: block},
    );
  }

  _StructuralRegExpMatch? _matchSpecStandaloneLifecycleBlock(
    String input,
    int start, {
    bool atCursorStart = false,
    bool completeLine = true,
  }) {
    // The current shipped spelling admits a member at the search cursor or at
    // a physical line start. A failed cursor attempt must not slide to an
    // arbitrary brace later on the same line. The old spelling stays line-only.
    final prefixMatch = atCursorStart
        ? _cursorWhitespacePrefix.matchAsPrefix(input, start)
        : _specPrefix!.matchAsPrefix(input, start);
    if (prefixMatch == null) {
      return null;
    }
    final blockStart = prefixMatch.end;
    final blockEnd = _parseBalancedCodeBlock(input, blockStart);
    if (blockEnd == null) {
      return null;
    }
    final end = completeLine
        ? _physicalLineMatchEnd(input, blockEnd)
        : blockEnd;
    if (end == null) {
      return null;
    }
    final block = input.substring(blockStart, blockEnd);
    return _match(
      input,
      start,
      end,
      [input.substring(start, end), block],
      named: {'blkSLB': block},
    );
  }

  _StructuralRegExpMatch? _matchSpecFluent(
    String input,
    int start, {
    required RegExp prefix,
    required String blockName,
    required String chainName,
  }) {
    final prefixMatch = prefix.matchAsPrefix(input, start);
    if (prefixMatch == null) {
      return null;
    }
    final chainStart = prefixMatch.end;
    final chainEnd = _parseFluentChain(input, chainStart);
    if (chainEnd == null) {
      return null;
    }
    var end = chainEnd;
    String? block;
    final afterChain = _skipWhitespace(input, chainEnd);
    if (_hasCodeUnit(input, afterChain, _openBrace)) {
      final blockEnd = _parseBalancedCodeBlock(input, afterChain);
      if (blockEnd == null) {
        return null;
      }
      block = input.substring(afterChain, blockEnd);
      end = blockEnd;
    }
    final chain = input.substring(chainStart, chainEnd);
    return _match(
      input,
      start,
      end,
      [input.substring(start, end), prefixMatch.group(1), chain, block],
      named: {chainName: chain, if (block != null) blockName: block},
    );
  }

  _StructuralRegExpMatch? _matchSpecFunction(String input, int start) {
    final variadic = pattern.contains('(?<blkVFN>');
    final prefix = _specPrefix!.matchAsPrefix(input, start) as RegExpMatch?;
    if (prefix == null) {
      return null;
    }
    final blockStart = prefix.end;
    final blockEnd = _parseBalancedCodeBlock(
      input,
      blockStart,
      bodyToken: _functionBodyToken,
    );
    if (blockEnd == null) {
      return null;
    }
    final block = input.substring(blockStart, blockEnd);
    final groups = variadic
        ? [
            input.substring(start, blockEnd),
            prefix.group(1),
            prefix.group(2) ?? '',
            prefix.group(3),
            block,
          ]
        : [
            input.substring(start, blockEnd),
            prefix.group(1),
            prefix.group(2) ?? '',
            block,
          ];
    return _match(
      input,
      start,
      blockEnd,
      groups,
      named: {
        for (final name in prefix.groupNames)
          if (prefix.namedGroup(name) case final String capture) name: capture,
        variadic ? 'blkVFN' : 'blkFN': block,
      },
    );
  }

  _StructuralRegExpMatch _match(
    String input,
    int start,
    int end,
    List<String?> groups, {
    Map<String, String> named = const {},
  }) {
    return _StructuralRegExpMatch(
      pattern: this,
      input: input,
      start: start,
      end: end,
      groups: List.unmodifiable(groups),
      named: Map.unmodifiable(named),
    );
  }
}

final class _StructuralRegExpMatch implements Match {
  const _StructuralRegExpMatch({
    required _StructuralRegExp pattern,
    required this.input,
    required this.start,
    required this.end,
    required List<String?> groups,
    required Map<String, String> named,
  }) : _pattern = pattern,
       _groups = groups,
       _named = named;

  final _StructuralRegExp _pattern;
  final List<String?> _groups;
  final Map<String, String> _named;

  @override
  _StructuralRegExp get pattern => _pattern;

  @override
  final String input;

  @override
  final int start;

  @override
  final int end;

  @override
  int get groupCount => _groups.length - 1;

  Iterable<String> get groupNames => _named.keys;

  @override
  String? group(int group) {
    if (group < 0 || group >= _groups.length) {
      throw RangeError.range(group, 0, _groups.length - 1, 'group');
    }
    return _groups[group];
  }

  @override
  String? operator [](int group) => this.group(group);

  @override
  List<String?> groups(List<int> groupIndices) {
    return [for (final index in groupIndices) group(index)];
  }

  String? namedGroup(String name) => _named[name];
}

final class RuntimeMatchRegisters {
  const RuntimeMatchRegisters({
    required this.input,
    required this.cursorCodeUnit,
    this.entryMatch,
    this.localMatch,
    this.captureStartCodeUnit,
  });

  factory RuntimeMatchRegisters.empty(String input, {int cursorCodeUnit = 0}) {
    final cursor = _clampCodeUnitOffset(input, cursorCodeUnit);
    return RuntimeMatchRegisters(
      input: input,
      cursorCodeUnit: cursor,
      captureStartCodeUnit: cursor,
    );
  }

  final String input;
  final int cursorCodeUnit;
  final RuntimeRegexMatch? entryMatch;
  final RuntimeRegexMatch? localMatch;
  final int? captureStartCodeUnit;

  int get cursorCharOffset {
    return codeUnitOffsetToCharOffset(input, cursorCodeUnit);
  }

  LineColumn get cursorLineColumn {
    return lineColumnAtCodeUnitOffset(input, cursorCodeUnit);
  }

  RuntimeMatchRegisters enterChild() {
    return RuntimeMatchRegisters(
      input: input,
      cursorCodeUnit: cursorCodeUnit,
      entryMatch: localMatch,
      captureStartCodeUnit: localMatch?.codeUnitEnd ?? cursorCodeUnit,
    );
  }

  RuntimeMatchRegisters withLocalMatch(RuntimeRegexMatch match) {
    if (!identical(input, match.input) && input != match.input) {
      throw ArgumentError('match input does not belong to this register input');
    }
    return RuntimeMatchRegisters(
      input: input,
      cursorCodeUnit: match.codeUnitEnd,
      entryMatch: entryMatch ?? match,
      localMatch: match,
      captureStartCodeUnit: captureStartCodeUnit ?? match.codeUnitEnd,
    );
  }

  RuntimeMatchRegisters withCursorCodeUnit(int codeUnitCursor) {
    return RuntimeMatchRegisters(
      input: input,
      cursorCodeUnit: _clampCodeUnitOffset(input, codeUnitCursor),
      entryMatch: entryMatch,
      localMatch: localMatch,
      captureStartCodeUnit: captureStartCodeUnit,
    );
  }

  RuntimeMatchRegisters withCaptureStartCodeUnit(int codeUnitCursor) {
    return RuntimeMatchRegisters(
      input: input,
      cursorCodeUnit: cursorCodeUnit,
      entryMatch: entryMatch,
      localMatch: localMatch,
      captureStartCodeUnit: _clampCodeUnitOffset(input, codeUnitCursor),
    );
  }

  bool zeroProgressSince(int previousCodeUnitCursor) {
    return cursorCodeUnit ==
        _clampCodeUnitOffset(input, previousCodeUnitCursor);
  }

  JsonObject toJson() {
    final lineColumn = cursorLineColumn;
    return {
      'cursor_code_unit': cursorCodeUnit,
      'cursor_char_offset': cursorCharOffset,
      'cursor_line': lineColumn.line,
      'cursor_column': lineColumn.column,
      if (captureStartCodeUnit != null)
        'capture_start_code_unit': captureStartCodeUnit,
      if (entryMatch != null) 'entry_match': entryMatch!.toJson(),
      if (localMatch != null) 'local_match': localMatch!.toJson(),
    };
  }
}

final class LineColumn {
  const LineColumn({required this.line, required this.column});

  final int line;
  final int column;

  JsonObject toJson() => {'line': line, 'column': column};
}

int codeUnitOffsetToCharOffset(String input, int codeUnitOffset) {
  final clamped = _clampCodeUnitOffset(input, codeUnitOffset);
  return input.substring(0, clamped).runes.length;
}

int charOffsetToCodeUnitOffset(String input, int charOffset) {
  if (charOffset <= 0) {
    return 0;
  }
  var seen = 0;
  var codeUnitOffset = 0;
  for (final rune in input.runes) {
    if (seen >= charOffset) {
      break;
    }
    codeUnitOffset += String.fromCharCode(rune).length;
    seen += 1;
  }
  return codeUnitOffset.clamp(0, input.length);
}

LineColumn lineColumnAtCodeUnitOffset(String input, int codeUnitOffset) {
  final charOffset = codeUnitOffsetToCharOffset(input, codeUnitOffset);
  var line = 1;
  var column = 1;
  var index = 0;
  for (final rune in input.runes) {
    if (index >= charOffset) {
      break;
    }
    if (rune == _lineFeed) {
      line += 1;
      column = 1;
    } else {
      column += 1;
    }
    index += 1;
  }
  return LineColumn(line: line, column: column);
}

bool _isBetterSeekCandidate(
  RuntimeRegexMatch candidate,
  RuntimeRegexMatch? current,
) {
  if (current == null) {
    return true;
  }
  if (candidate.codeUnitStart != current.codeUnitStart) {
    return candidate.codeUnitStart < current.codeUnitStart;
  }
  return candidate.alternativeIndex < current.alternativeIndex;
}

RuntimeRegexPattern compileRuntimeRegex(
  String pattern, {
  bool caseSensitive = true,
  bool multiLine = false,
  bool unicode = false,
  bool dotAll = false,
}) {
  final effectiveUnicode = unicode || _containsSupplementaryScalar(pattern);
  final structural = _compileStructuralRegex(
    pattern,
    caseSensitive: caseSensitive,
    multiLine: multiLine,
    unicode: effectiveUnicode,
    dotAll: dotAll,
  );
  if (structural != null) {
    return RuntimeRegexPattern._(structural);
  }

  final normalized = _normalizePattern(pattern);
  return RuntimeRegexPattern._(
    RegExp(
      normalized.pattern,
      caseSensitive: caseSensitive && !normalized.caseInsensitive,
      multiLine: multiLine || normalized.multiLine,
      unicode: effectiveUnicode,
      dotAll: dotAll || normalized.dotAll,
    ),
  );
}

bool _containsSupplementaryScalar(String pattern) {
  return pattern.runes.any((scalar) => scalar > 0xFFFF);
}

_NormalizedRegexPattern _normalizePattern(String pattern) {
  final inline = _normalizeInlineFlagGroups(pattern);
  return _NormalizedRegexPattern(
    pattern: _normalizePossessiveQuantifiers(
      _normalizeLowerUnboundedQuantifiers(
        _normalizePosixCharacterClasses(
          _normalizePythonNamedCaptureSyntax(inline.pattern),
        ),
      ),
    ),
    caseInsensitive: inline.caseInsensitive,
    multiLine: inline.multiLine,
    dotAll: inline.dotAll,
  );
}

final class _NormalizedRegexPattern {
  const _NormalizedRegexPattern({
    required this.pattern,
    required this.caseInsensitive,
    required this.multiLine,
    required this.dotAll,
  });

  final String pattern;
  final bool caseInsensitive;
  final bool multiLine;
  final bool dotAll;
}

String _normalizePythonNamedCaptureSyntax(String pattern) {
  return _replaceRegexTokensOutsideClasses(
    pattern,
    _openParen,
    RegExp(r'\(\?P<([A-Za-z_][A-Za-z0-9_]*)>'),
    (match) => '(?<${match[1]}>',
  );
}

_NormalizedRegexPattern _normalizeInlineFlagGroups(String pattern) {
  var caseInsensitive = false;
  var multiLine = false;
  var dotAll = false;
  final normalized = _replaceRegexTokensOutsideClasses(
    pattern,
    _openParen,
    RegExp(r'\(\?([ims]+)([:)])'),
    (match) {
      final flags = match[1]!;
      caseInsensitive = caseInsensitive || flags.contains('i');
      multiLine = multiLine || flags.contains('m');
      dotAll = dotAll || flags.contains('s');
      return match[2] == ':' ? '(?:' : '';
    },
  );

  return _NormalizedRegexPattern(
    pattern: normalized,
    caseInsensitive: caseInsensitive,
    multiLine: multiLine,
    dotAll: dotAll,
  );
}

String _normalizePosixCharacterClasses(String pattern) {
  final output = StringBuffer();
  var escaped = false;
  var inClass = false;

  for (var index = 0; index < pattern.length; index += 1) {
    final code = pattern.codeUnitAt(index);
    if (escaped) {
      output.writeCharCode(code);
      escaped = false;
      continue;
    }
    if (code == _backslash) {
      output.writeCharCode(code);
      escaped = true;
      continue;
    }
    if (inClass && code == _openBracket) {
      final replacement = _posixCharacterClassAt(pattern, index);
      if (replacement != null) {
        output.write(replacement.value);
        index = replacement.endIndex;
        continue;
      }
    }
    if (code == _openBracket) {
      inClass = true;
      output.writeCharCode(code);
      continue;
    }
    if (code == _closeBracket) {
      inClass = false;
      output.writeCharCode(code);
      continue;
    }
    output.writeCharCode(code);
  }

  return output.toString();
}

_PosixCharacterClassReplacement? _posixCharacterClassAt(
  String pattern,
  int index,
) {
  if (index + 4 >= pattern.length ||
      pattern.codeUnitAt(index) != _openBracket ||
      pattern.codeUnitAt(index + 1) != _colon) {
    return null;
  }

  var nameEnd = index + 2;
  while (nameEnd + 1 < pattern.length &&
      pattern.codeUnitAt(nameEnd) != _colon) {
    nameEnd += 1;
  }
  if (nameEnd + 1 >= pattern.length ||
      pattern.codeUnitAt(nameEnd + 1) != _closeBracket) {
    return null;
  }

  final value =
      _posixCharacterClassReplacements[pattern.substring(index + 2, nameEnd)];
  if (value == null) {
    return null;
  }
  return _PosixCharacterClassReplacement(value: value, endIndex: nameEnd + 1);
}

final class _PosixCharacterClassReplacement {
  const _PosixCharacterClassReplacement({
    required this.value,
    required this.endIndex,
  });

  final String value;
  final int endIndex;
}

const _posixCharacterClassReplacements = {
  'alnum': 'A-Za-z0-9',
  'alpha': 'A-Za-z',
  'ascii': r'\x00-\x7F',
  'blank': r'\t ',
  'cntrl': r'\x00-\x1F\x7F',
  'digit': '0-9',
  'graph': r'\x21-\x7E',
  'lower': 'a-z',
  'print': r'\x20-\x7E',
  'punct': r'''!"#$%&'()*+,\-./:;<=>?@\[\\\]^_`{|}~''',
  'space': r'\s',
  'upper': 'A-Z',
  'word': r'A-Za-z0-9_',
  'xdigit': 'A-Fa-f0-9',
};

String _normalizeLowerUnboundedQuantifiers(String pattern) {
  return _replaceRegexTokensOutsideClasses(
    pattern,
    _openBrace,
    RegExp(r'\{,(\d+)\}'),
    (match) => '{0,${match[1]}}',
  );
}

// These token grammars contain no escapes or class delimiters themselves.
// Preserve literal text before asking either dialect pass to rewrite a token.
String _replaceRegexTokensOutsideClasses(
  String pattern,
  int tokenStart,
  RegExp token,
  String Function(Match) replace,
) {
  final output = StringBuffer();
  var escaped = false;
  var inClass = false;

  for (var index = 0; index < pattern.length; index += 1) {
    final code = pattern.codeUnitAt(index);
    if (escaped) {
      output.writeCharCode(code);
      escaped = false;
      continue;
    }
    if (code == _backslash) {
      output.writeCharCode(code);
      escaped = true;
      continue;
    }
    if (inClass && code == _openBracket) {
      final posix = _posixCharacterClassAt(pattern, index);
      if (posix != null) {
        // The inner POSIX close belongs to this token, not the outer class.
        output.write(pattern.substring(index, posix.endIndex + 1));
        index = posix.endIndex;
        continue;
      }
    }
    if (code == _openBracket) {
      inClass = true;
    } else if (code == _closeBracket) {
      inClass = false;
    }

    if (!inClass && code == tokenStart) {
      final match = token.matchAsPrefix(pattern, index);
      if (match != null) {
        output.write(replace(match));
        index = match.end - 1;
        continue;
      }
    }
    output.writeCharCode(code);
  }

  return output.toString();
}

String _normalizePossessiveQuantifiers(String pattern) {
  final output = StringBuffer();
  var escaped = false;
  var inClass = false;
  var previousWasQuantifier = false;

  for (var index = 0; index < pattern.length; index += 1) {
    final code = pattern.codeUnitAt(index);
    if (escaped) {
      output.writeCharCode(code);
      previousWasQuantifier = false;
      escaped = false;
      continue;
    }
    if (code == _backslash) {
      output.writeCharCode(code);
      previousWasQuantifier = false;
      escaped = true;
      continue;
    }
    if (code == _openBracket) {
      inClass = true;
      output.writeCharCode(code);
      previousWasQuantifier = false;
      continue;
    }
    if (code == _closeBracket) {
      inClass = false;
      output.writeCharCode(code);
      previousWasQuantifier = false;
      continue;
    }
    if (!inClass && code == _plus && previousWasQuantifier) {
      previousWasQuantifier = false;
      continue;
    }
    output.writeCharCode(code);
    previousWasQuantifier = !inClass && _isQuantifierCode(code);
  }

  return output.toString();
}

bool _isQuantifierCode(int value) {
  if (value == _plus ||
      value == _asterisk ||
      value == _question ||
      value == _closeBrace) {
    return true;
  }
  return false;
}

int? _parseBalanced(String input, int start, int open, int close) {
  if (!_hasCodeUnit(input, start, open)) {
    return null;
  }
  var depth = 0;
  for (var cursor = start; cursor < input.length; cursor += 1) {
    final code = input.codeUnitAt(cursor);
    if (code == open) {
      depth += 1;
    } else if (code == close) {
      depth -= 1;
      if (depth == 0) {
        return cursor + 1;
      }
    }
  }
  return null;
}

int? _parseBalancedCodeBlock(String input, int start, {RegExp? bodyToken}) {
  if (!_hasCodeUnit(input, start, _openBrace)) {
    return null;
  }
  var depth = 0;
  for (var cursor = start; cursor < input.length; cursor += 1) {
    final token = bodyToken?.matchAsPrefix(input, cursor);
    if (token != null) {
      cursor = token.end - 1;
      continue;
    }
    final code = input.codeUnitAt(cursor);
    if (code == _doubleQuote || code == _singleQuote) {
      final quotedEnd = _parseEscapedQuoted(input, cursor, code);
      if (quotedEnd == null) {
        return null;
      }
      cursor = quotedEnd - 1;
      continue;
    }
    if (code == _openBrace) {
      depth += 1;
    } else if (code == _closeBrace) {
      depth -= 1;
      if (depth == 0) {
        return cursor + 1;
      }
    }
  }
  return null;
}

int? _parseBalancedParens(String input, int start) {
  if (!_hasCodeUnit(input, start, _openParen)) {
    return null;
  }
  var depth = 0;
  for (var cursor = start; cursor < input.length; cursor += 1) {
    final code = input.codeUnitAt(cursor);
    if (code == _doubleQuote || code == _singleQuote) {
      final quotedEnd = _parseEscapedQuoted(input, cursor, code);
      if (quotedEnd == null) {
        return null;
      }
      cursor = quotedEnd - 1;
      continue;
    }
    if (code == _openParen) {
      depth += 1;
    } else if (code == _closeParen) {
      depth -= 1;
      if (depth == 0) {
        return cursor + 1;
      }
    }
  }
  return null;
}

int? _parseEscapedQuoted(String input, int start, int quote) {
  if (!_hasCodeUnit(input, start, quote)) {
    return null;
  }
  var escaped = false;
  for (var cursor = start + 1; cursor < input.length; cursor += 1) {
    final code = input.codeUnitAt(cursor);
    if (escaped) {
      escaped = false;
      continue;
    }
    if (code == _backslash) {
      escaped = true;
      continue;
    }
    if (code == quote) {
      return cursor + 1;
    }
  }
  return null;
}

int? _parseSimpleQuoted(String input, int start, int quote) {
  if (!_hasCodeUnit(input, start, quote)) {
    return null;
  }
  for (var cursor = start + 1; cursor < input.length; cursor += 1) {
    if (input.codeUnitAt(cursor) == quote) {
      return cursor + 1;
    }
  }
  return null;
}

int? _parseFluentChain(String input, int start) {
  var cursor = start;
  var sawCall = false;
  while (cursor < input.length) {
    final beforeWhitespace = cursor;
    cursor = _skipWhitespace(input, cursor);
    if (!_hasCodeUnit(input, cursor, _dot)) {
      return sawCall ? beforeWhitespace : null;
    }
    cursor += 1;
    cursor = _skipWhitespace(input, cursor);
    final nameStart = cursor;
    if (cursor >= input.length || !_isWordStartCode(input.codeUnitAt(cursor))) {
      return null;
    }
    cursor += 1;
    while (cursor < input.length && _isWordCode(input.codeUnitAt(cursor))) {
      cursor += 1;
    }
    if (cursor == nameStart) {
      return null;
    }
    final beforeArgs = cursor;
    cursor = _skipWhitespace(input, cursor);
    if (_hasCodeUnit(input, cursor, _openParen)) {
      final argsEnd = _parseBalancedParens(input, cursor);
      if (argsEnd == null) {
        return null;
      }
      cursor = argsEnd;
    } else {
      cursor = beforeArgs;
    }
    sawCall = true;
  }
  return sawCall ? cursor : null;
}

int _skipWhitespace(String input, int start) {
  var cursor = start;
  while (cursor < input.length) {
    final code = input.codeUnitAt(cursor);
    if (code != _space &&
        code != _tab &&
        code != _lineFeed &&
        code != _carriageReturn) {
      break;
    }
    cursor += 1;
  }
  return cursor;
}

int? _physicalLineMatchEnd(
  String input,
  int start, {
  bool allowComment = false,
}) {
  var cursor = start;
  while (cursor < input.length) {
    final code = input.codeUnitAt(cursor);
    if (code != _space && code != _tab) {
      break;
    }
    cursor += 1;
  }
  if (cursor == input.length || input.codeUnitAt(cursor) == _lineFeed) {
    return cursor;
  }
  if (allowComment && input.codeUnitAt(cursor) == _numberSign) {
    return cursor;
  }
  if (input.codeUnitAt(cursor) == _carriageReturn &&
      (cursor + 1 == input.length ||
          input.codeUnitAt(cursor + 1) == _lineFeed)) {
    return cursor;
  }
  return null;
}

bool _hasCodeUnit(String input, int index, int codeUnit) {
  return index >= 0 &&
      index < input.length &&
      input.codeUnitAt(index) == codeUnit;
}

bool _isDigitCode(int code) {
  return code >= _zero && code <= _nine;
}

bool _isWordStartCode(int code) {
  return (code >= _upperA && code <= _upperZ) ||
      (code >= _lowerA && code <= _lowerZ) ||
      code == _underscore;
}

bool _isWordCode(int code) {
  return _isWordStartCode(code) || _isDigitCode(code);
}

int _clampCodeUnitOffset(String input, int offset) {
  return offset.clamp(0, input.length);
}

const _lineFeed = 0x0a;
const _carriageReturn = 0x0d;
const _tab = 0x09;
const _space = 0x20;
const _numberSign = 0x23;
const _asterisk = 0x2a;
const _plus = 0x2b;
const _question = 0x3f;
const _colon = 0x3a;
const _backslash = 0x5c;
const _dollar = 0x24;
const _dot = 0x2e;
const _hyphen = 0x2d;
const _greaterThan = 0x3e;
const _doubleQuote = 0x22;
const _singleQuote = 0x27;
const _zero = 0x30;
const _nine = 0x39;
const _upperA = 0x41;
const _upperZ = 0x5a;
const _underscore = 0x5f;
const _lowerA = 0x61;
const _lowerZ = 0x7a;
const _openParen = 0x28;
const _closeParen = 0x29;
const _openBracket = 0x5b;
const _closeBracket = 0x5d;
const _openBrace = 0x7b;
const _closeBrace = 0x7d;
