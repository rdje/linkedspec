import 'dart:convert';

import '../dart/lib/linkedspec_dart.dart';

void main() {
  for (final row in [
    ['named_literal', r'^[(?P<word>)]$', 'P'],
    ['escaped_possessive_text', r'^\++$', '+++'],
    ['literal_posix_text', r'^\[:alpha:\]$', '[:alpha:]'],
  ]) {
    final result = <String, Object?>{
      'id': row[0],
      'pattern': row[1],
      'input': row[2],
    };
    try {
      result['host_match'] = RegExp(row[1]).hasMatch(row[2]);
      final regex = RuntimeRegexAlternation.compile([row[1]])
          .alternatives
          .single
          .regex;
      result['bridge_pattern'] = regex.pattern;
      result['bridge_match'] = regex.hasMatch(row[2]);
    } catch (error) {
      result['error'] = error.toString();
    }
    print(jsonEncode(result));
  }
}
