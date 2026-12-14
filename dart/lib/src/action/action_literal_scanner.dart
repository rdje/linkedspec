// Shared lexical boundaries for action operands and their enclosing rule blocks.
// Offsets are UTF-16 code units, matching String.substring and the source collector.

final _completeActionRegexLiteralPrefix = RegExp(
  r'/(?:\\.|[^/])*/[A-Za-z]*(?=\s*(?:$|[)\]},;.#]))',
  dotAll: true,
);

bool looksLikeActionRegexStart(String text, int index) {
  var prevIndex = index - 1;
  while (prevIndex >= 0 && text[prevIndex].trim().isEmpty) {
    prevIndex -= 1;
  }
  if (prevIndex >= 0 && !'([{,=:'.contains(text[prevIndex])) {
    return false;
  }
  final next = index + 1 < text.length ? text[index + 1] : '';
  if (next == '(' || next.trim().isEmpty) {
    // A complete literal owns its punctuation, including invalid regex groups.
    // Division calls /(8,2) and / (8,2) have no closing slash and stay calls.
    return _completeActionRegexLiteralPrefix.matchAsPrefix(text, index) != null;
  }
  return true;
}

/// Exclusive end of a line comment. Keep the break for statement splitting.
int actionLineCommentEnd(String text, int start) {
  var end = start;
  while (end < text.length && text[end] != '\n' && text[end] != '\r') {
    end += 1;
  }
  return end;
}

/// Yields block brace offsets, excluding comments and literal operands.
/// Scan the complete source so literal state and slash context survive newlines.
Iterable<int> actionBraceOffsets(
  String text, {
  void Function(int)? onAmbiguousRegex,
  Set<int> divisionStarts = const {},
}) sync* {
  for (var index = 0; index < text.length; index += 1) {
    final ch = text[index];
    if (ch == '"' ||
        ch == "'" ||
        (ch == '/' &&
            !divisionStarts.contains(index) &&
            looksLikeActionRegexStart(text, index))) {
      if (ch == '/' &&
          index + 1 < text.length &&
          (text[index + 1] == '(' || text[index + 1].trim().isEmpty)) {
        onAmbiguousRegex?.call(index);
      }
      index = actionLiteralEnd(text, index) - 1;
    } else if (ch == '#') {
      index = actionLineCommentEnd(text, index) - 1;
    } else if (ch == '{' || ch == '}') {
      yield index;
    }
  }
}

/// Exclusive end of a classified quote or slash literal, or EOF if unfinished.
int actionLiteralEnd(String text, int start) {
  final delimiter = text[start];
  var index = start + 1;
  while (index < text.length) {
    if (text[index] == r'\') {
      index += 2;
    } else if (text[index] == delimiter) {
      return index + 1;
    } else {
      index += 1;
    }
  }
  return text.length;
}
