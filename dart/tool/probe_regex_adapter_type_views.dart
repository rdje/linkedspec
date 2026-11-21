// @dart=3.9
// Isolated type-view feasibility probe, not the runtime migration.
// Run from dart/: bash ../tools/run_dart_project_data.sh run tool/probe_regex_adapter_type_views.dart
import 'dart:convert';

extension type RegexView(Pattern value) implements Pattern {
  bool get isUnicode => (value as RegExp).isUnicode;
  String get pattern => (value as RegExp).pattern;
  Iterable<MatchView> allMatches(String input, [int start = 0]) =>
      value.allMatches(input, start).map(MatchView.new);
  MatchView? firstMatch(String input) => allMatches(input).firstOrNull;
  MatchView? matchAsPrefix(String input, [int start = 0]) {
    final match = value.matchAsPrefix(input, start);
    return match == null ? null : MatchView(match);
  }
}

extension type MatchView(Match value) implements Match {
  RegexView get pattern => RegexView(value.pattern);
  String? namedGroup(String name) => (value as RegExpMatch).namedGroup(name);
}

final class Alternative {
  const Alternative({
    required this.index,
    required this.pattern,
    required RegExp regex,
  }) : _regex = regex;

  const Alternative.fromPattern({
    required this.index,
    required this.pattern,
    required RegexView regex,
  }) : _regex = regex;

  final int index;
  final String pattern;
  final Pattern _regex;
  RegexView get regex => RegexView(_regex);
}

void main() {
  final native = RegExp('(?<word>x)', unicode: true);
  final alternative = Alternative(
    index: 3,
    pattern: 'authored-pattern',
    regex: native,
  );
  final copy = Alternative.fromPattern(
    index: 4,
    pattern: alternative.pattern,
    regex: alternative.regex,
  );
  final match = alternative.regex.firstMatch('x')!;
  final Pattern patternInterface = alternative.regex;
  final Match matchInterface = match;
  print(
    jsonEncode({
      'native_identity': identical(alternative.regex, native),
      'pattern_identity': identical(match.pattern, alternative.regex),
      'pattern_interface_identity': identical(patternInterface, native),
      'match_interface_identity': identical(matchInterface, match),
      'copy_identity': identical(copy.regex, native),
      'boxed_control_identity': identical((pattern: native), native),
      'unicode': alternative.regex.isUnicode,
      'effective_pattern': alternative.regex.pattern,
      'named': match.namedGroup('word'),
      'group_zero': match.group(0),
    }),
  );
}
