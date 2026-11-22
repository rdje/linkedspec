import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

String fixture(String name, String extension) {
  final repositoryRoot = Directory.current.parent;
  return File.fromUri(
    repositoryRoot.uri.resolve('tests/fixtures/$name.$extension'),
  ).readAsStringSync();
}

void assertConsumers(String source, Object? expected, {String input = 'x'}) {
  final parsed = parseSpecWithStagedUserFunctionDefinitions(source);
  assertSpecConsumers(parsed, expected, input: input);
}

void assertSpecConsumers(
  SpecFile parsed,
  Object? expected, {
  String input = 'x',
}) {
  final compiled = compileSpec(parsed);
  final actual = LinkedSpecRuntimeEngine(compiled).execute(input).value;
  expect(actual, expected, reason: 'native: ${jsonEncode(actual)}');
  final restored = SpecFile.fromJson(
    (jsonDecode(jsonEncode(parsed.toJson())) as Map).cast<String, Object?>(),
  );
  expect(
    LinkedSpecRuntimeEngine(compileSpec(restored)).execute(input).value,
    expected,
  );
  expect(
    executeGeneratedParserV2(
      compiled,
      buildGeneratedRulePlan(compiled),
      input,
      'action-regex-mode-boundaries.spec',
    ),
    expected,
  );
}

SpecFile programmatic(String code, {String? source}) => SpecFile(
  sourceId: 'programmatic-division-braces.spec',
  rules: [
    Rule(
      header: parseSpec('Top::').rules.single.header,
      body: [
        BodyElement(
          kind: CodeBlockBodyElementKind(lifecycle: 'I', code: code),
          source: source ?? 'I { $code }',
          line: 1,
        ),
      ],
    ),
  ],
);

Iterable<Map<String, Object?>> nodes(Object? value) sync* {
  if (value is Map<String, Object?>) {
    if (value['kind'] is String) yield value;
    for (final child in value.values) {
      yield* nodes(child);
    }
  } else if (value is List) {
    for (final child in value) {
      yield* nodes(child);
    }
  }
}

void main() {
  test('complete grouped operands retain exact AST and source spans', () {
    final call = parseActionExpression(r'matches("abc",/(/)');
    expect(call, isA<ActionCallExpr>());
    final pattern = (call as ActionCallExpr).args[1].value;
    expect(pattern, isA<ActionRegexLiteralExpr>());
    expect((pattern as ActionRegexLiteralExpr).pattern, '(');
    expect(pattern.source, '/(/');
    expect(pattern.toJson()['source_span'], {'start': 14, 'end': 17});
    for (final expression in ['/(8,2)', '/ (8,2)']) {
      final division = parseActionExpression(expression);
      expect(division, isA<ActionCallExpr>());
      expect((division as ActionCallExpr).name, '/');
    }
  });
  test('division before brace pattern stays typed', () {
    const source = r'[/(8,2), matches("}", /}/)]';
    final parsed = parseActionExpression(source);
    expect(parsed, isA<ActionArrayLiteralExpr>());
    final items = (parsed as ActionArrayLiteralExpr).items;
    expect(items[0], isA<ActionCallExpr>());
    expect(items[1], isA<ActionCallExpr>());
    expect((items[0] as ActionCallExpr).name, '/');
    final pattern = (items[1] as ActionCallExpr).args[1].value;
    expect(pattern, isA<ActionRegexLiteralExpr>());
    final regex = pattern as ActionRegexLiteralExpr;
    expect(regex.pattern, '}');
    expect(regex.source, '/}/');
    final start = source.indexOf('/}/');
    expect(regex.toJson()['source_span'], {'start': start, 'end': start + 3});
  });
  test('division before brace pattern validates programmatic code', () {
    const code = r'return([/(8,2), matches("}", /}/)])';
    assertSpecConsumers(programmatic(code), [4, true]);
  });
  for (final (name, literal, pattern, flags)
      in <(String, String, String, String)>[
        ('grouped brace', r'/(})/', '(})', ''),
        ('brace', r'/}/', '}', ''),
        ('ordinary group', r'/(x)/', '(x)', ''),
        ('escaped delimiter', r'/(a\/b)/', r'(a\/b)', ''),
        ('class and quantifier', r'/([\/}]){2}/', r'([\/}]){2}', ''),
        ('whitespace', r'/ (}) /x', ' (}) ', 'x'),
        ('multiline', '/ (})\n /x', ' (})\n ', 'x'),
        ('comma', r'/(x),abc/', '(x),abc', ''),
        ('semicolon', r'/(8,2);x/', '(8,2);x', ''),
      ]) {
    test('standalone and nested exact regex spans: $name', () {
      final standalone = parseActionExpression(literal);
      expect(standalone, isA<ActionRegexLiteralExpr>());
      expect((standalone as ActionRegexLiteralExpr).pattern, pattern);
      expect(standalone.flags, flags);
      expect(standalone.toJson()['source_span'], {
        'start': 0,
        'end': literal.length,
      });
      const prefix = 'label = "é🦀"; ';
      final source = '${prefix}if(true) { return(matches("}", $literal)) }';
      final ast = nodes(parseActionBlock(source).toJson()).toList();
      expect(ast.where((node) => node['kind'] == 'raw_perl'), isEmpty);
      final conditional = ast.singleWhere(
        (node) => node['kind'] == 'control_if',
      );
      expect(conditional['source_span'], {
        'start': prefix.length,
        'end': source.length,
      });
      final regex = ast.singleWhere((node) => node['kind'] == 'regex');
      final start = source.indexOf(literal);
      expect(regex['source'], literal);
      expect(regex['pattern'], pattern);
      expect(regex['flags'], flags);
      expect(regex['source_span'], {
        'start': start,
        'end': start + literal.length,
      });
    });
  }
  test('quoted grouped pattern remains a string operand', () {
    const literal = '"(})"';
    expect(parseActionExpression(literal), isA<ActionStringLiteralExpr>());
    final ast = nodes(
      parseActionBlock('if(true) { return(matches("}", $literal)) }').toJson(),
    ).toList();
    expect(ast.where((node) => node['kind'] == 'regex'), isEmpty);
    expect(ast.where((node) => node['kind'] == 'raw_perl'), isEmpty);
    expect(ast.where((node) => node['kind'] == 'control_if'), hasLength(1));
  });
  test('compact division before brace pattern retains full arguments', () {
    assertConsumers(r'Top:: I.return([num_div(8,2), matches("}", "}")]) /x/', [
      4,
      true,
    ]);
    assertConsumers(r'Top:: I.return([/(8,2), matches("}", /}/)]) /x/', [
      4,
      true,
    ]);
  });
  test('when division before brace pattern retains its condition', () {
    assertConsumers(
      r'Top:: I.when(and(num_div(8,2), matches("}", "}"))) { return("yes") }.otherwise { return("no") } /x/',
      'yes',
    );
    assertConsumers(
      r'Top:: I.when(and(/(8,2), matches("}", /}/))) { return("yes") }.otherwise { return("no") } /x/',
      'yes',
    );
  });
  const compoundCode = r'return([/(8,2), matches("}", /}/)])';
  for (final (name, source, direction) in [
    ('missing close', 'I { $compoundCode', 'open'),
    ('nested missing close', 'I { if(true) { $compoundCode }', 'open'),
    ('extra close', 'I { $compoundCode } }', 'close'),
  ]) {
    test('compound authored wrapper rejects $name', () {
      expect(
        () => compileSpec(programmatic(compoundCode, source: source)),
        throwsA(
          isA<SpecValidationException>().having(
            (error) => error.message,
            'message',
            "rule 'Top' has unbalanced braces: 1 unmatched $direction",
          ),
        ),
      );
    });
  }
  final cases = <(String, String, Object?)>[
    ('invalid grouped helper', r'matches("abc",/(/)', false),
    ('invalid grouped receiver', r'"abc".matches(/(/).cat("!")', '0!'),
    ('invalid grouped split', r'split("abc",/(/)', <Object?>[]),
    ('invalid grouped filter', r'["abc"].filter_match(/(/)', <Object?>[]),
    ('grouped escaped delimiter', r'matches("a/b",/(a\/b)/)', true),
    ('grouped class punctuation', r'matches("(",/([()])/)', true),
    ('whitespace pattern parentheses', r'matches("ab",/ (a b) $/x)', true),
    (
      'division nested and continued',
      r'[/(8,2),/ (8,2),/(8,/(4,2)),/(8,2).add(1),num_div(8,2)]',
      [4, 4, 4, 5, 4],
    ),
    (
      'ordinary and quoted parentheses',
      r'[matches("(","\\("),"a.b".uppercase()]',
      [true, 'A.B'],
    ),
    (
      'division before brace pattern',
      r'[/(8,2), matches("}", /}/)]',
      [4, true],
    ),
    (
      'independent division choices retain occurrences',
      r'[/(8,2), matches("}", /}/), /(9,3), matches("}", /}/)]',
      [4, true, 3, true],
    ),
    (
      'literal comma keeps regex-first priority during division retry',
      r'[matches("x,abc", /(x),abc/), /(8,2), matches("}", /}/)]',
      [true, 4, true],
    ),
    (
      'literal semicolon keeps regex-first priority during division retry',
      r'[matches("8,2;x", /(8,2);x/), /(8,2), matches("}", /}/)]',
      [true, 4, true],
    ),
    (
      'unambiguous numeric and quoted pattern oracle',
      r'[num_div(8,2), matches("}", "}")]',
      [4, true],
    ),
  ];
  for (final (label, expression, expected) in cases) {
    test(
      label,
      () => assertConsumers('Top:: I { return($expression) }', expected),
    );
  }
  test('preceding grouped patterns retain values during a later retry', () {
    final expressions = [
      for (var index = 0; index < 32; index += 1) r'matches("x", /(x)/)',
      r'/(8,2)',
      r'matches("}", /}/)',
    ];
    assertConsumers('Top:: I { return([${expressions.join(',')}]) }', [
      for (var index = 0; index < 32; index += 1) true,
      4,
      true,
    ]);
  });
  test(
    'unsupported source retains its raw diagnostic beside grouped patterns',
    () {
      final arguments = [
        for (var index = 0; index < 32; index += 1) r'matches("x", /(x)/)',
      ].join(',');
      final source = 'unknown?([$arguments])';
      final parsed = parseActionExpression(source).toJson();
      expect(parsed['kind'], 'raw_perl');
      expect(parsed['reason'], 'unsupported_expression');
      expect(parsed['source'], source);
      expect(parsed['source_span'], {'start': 0, 'end': source.length});
    },
  );
}
