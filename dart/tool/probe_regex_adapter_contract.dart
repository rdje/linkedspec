// Authored characterization of the current public regex adapter boundary.
// Run from dart/: bash ../tools/run_dart_project_data.sh run tool/probe_regex_adapter_contract.dart
// These observations are not a replacement portability/admission oracle.
import 'dart:convert';

import 'package:linkedspec_dart/linkedspec_dart.dart';

Object? observe(Object? Function() action) {
  try {
    return {'value': action()};
  } on Object catch (error) {
    return {'error_type': error.runtimeType.toString()};
  }
}

void main() {
  final supplied = RegExp('(?<word>x)', unicode: true);
  final direct = RuntimeRegexAlternative(
    index: 3,
    pattern: 'authored-pattern',
    regex: supplied,
  );
  // Owned result annotations compile through the package umbrella; SDK inputs remain valid.
  final RuntimeRegexPattern publicRegex = direct.regex;
  final RuntimeRegexPatternMatch publicMatch = publicRegex.firstMatch('x')!;
  print(
    jsonEncode({
      'case': 'public_constructor',
      'same_regex_object': identical(publicRegex, supplied),
      'same_match_pattern': identical(publicMatch.pattern, publicRegex),
      'alternative_index': direct.index,
      'authored_pattern': direct.pattern,
      'effective_pattern': publicRegex.pattern,
      'unicode': publicRegex.isUnicode,
      'named': publicMatch.namedGroup('word'),
    }),
  );

  const squarePattern = r'(\[(?:[^\[\]]++|(?R))+\])';
  for (final row in [
    ('ordinary', r'(?P<word>[a-z]+)-(\d+)', 'e🙂 abc-42'),
    ('structural', squarePattern, '[x [y] z]'),
  ]) {
    final alternation = RuntimeRegexAlternation.compile([row.$2]);
    final RuntimeRegexPattern regex = alternation.alternatives.single.regex;
    final RuntimeRegexPatternMatch raw = regex.firstMatch(row.$3)!;
    final projected = alternation.seekMatch(row.$3, 0)!;
    print(
      jsonEncode({
        'case': row.$1,
        'authored_pattern': row.$2,
        'effective_pattern': regex.pattern,
        'sdk_recompile_effective': observe(() => RegExp(regex.pattern).pattern),
        'options': [
          regex.isCaseSensitive,
          regex.isMultiLine,
          regex.isUnicode,
          regex.isDotAll,
        ],
        'raw_match': [raw.start, raw.end, raw.group(0), raw.groupCount],
        'same_match_pattern': identical(raw.pattern, regex),
        'group_names': raw.groupNames.toList(),
        'projected': projected.toJson(),
        'unknown_group': observe(() => raw.namedGroup('notDeclared')),
        'negative_start': observe(() => regex.allMatches(row.$3, -1).length),
        'past_end': observe(
          () => regex.matchAsPrefix(row.$3, row.$3.length + 1)?.group(0),
        ),
      }),
    );
  }

  const functionPattern =
      r'''fn[ \t]+([A-Za-z_]\w*)\s*\(([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)?\)\s*(?<blkFN>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkFN))*+\})''';
  for (final caseSensitive in [true, false]) {
    final matcher = RuntimeRegexAlternation.compile([
      functionPattern,
    ], caseSensitive: caseSensitive);
    print(
      jsonEncode({
        'case': 'structural_function_case_option',
        'case_sensitive': caseSensitive,
        'advertised_case_sensitive':
            matcher.alternatives.single.regex.isCaseSensitive,
        'lowercase': matcher.consumeMatch('fn value() { return(7) }', 0)?.text,
        'lowercase_named': matcher.alternatives.single.regex
            .firstMatch('fn value() { return(7) }')
            ?.namedGroup('blkFN'),
        'uppercase': matcher.consumeMatch('FN value() { return(7) }', 0)?.text,
        'sdk_prefix_uppercase': RegExp(
          'fn',
          caseSensitive: caseSensitive,
        ).hasMatch('FN'),
      }),
    );
  }
}
