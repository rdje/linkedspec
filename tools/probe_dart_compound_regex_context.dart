import 'dart:convert';

import '../dart/lib/linkedspec_dart.dart';

void main() {
  for (final row in [
    [r'^[[:digit:](?P<word>)]$', r'^[0-9(?P<word>)]$', 'P'],
    [r'^[[:digit:](?P<word>)]$', r'^[0-9(?P<word>)]$', '3'],
    [r'^(?P<word>[[:digit:]])$', r'^(?<word>[0-9])$', '3'],
  ]) {
    final alternative = RuntimeRegexAlternation.compile([row[0]])
        .alternatives
        .single;
    print(
      jsonEncode({
        'pattern': row[0],
        'input': row[2],
        'oracle_pattern': row[1],
        'oracle': RegExp(row[1]).hasMatch(row[2]),
        'compiled': alternative.regex.pattern,
        'match': alternative.regex.hasMatch(row[2]),
      }),
    );
  }
  for (final row in <List<Object>>[
    [
      'compound_inline_literal',
      r'^[[:digit:](?i)]$',
      r'^[0-9(?i)]$',
      'i',
      true,
    ],
    ['real_inline_control', r'(?i)^[[:digit:]]a$', r'^[0-9]a$', '3A', false],
  ]) {
    final pattern = row[1] as String;
    final input = row[3] as String;
    final target = row[2] as String;
    final caseSensitive = row[4] as bool;
    final regex = RuntimeRegexAlternation.compile([pattern])
        .alternatives
        .single
        .regex;
    print(
      jsonEncode({
        'id': row[0],
        'pattern': pattern,
        'input': input,
        'oracle_pattern': target,
        'oracle': RegExp(target, caseSensitive: caseSensitive).hasMatch(input),
        'compiled': regex.pattern,
        'match': regex.hasMatch(input),
        'expected_case_sensitive': caseSensitive,
        'case_sensitive': regex.isCaseSensitive,
      }),
    );
  }
}
