import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_dart/src/runtime/matching.dart' as internal;
import 'package:test/test.dart';

const _square = r'(\[(?:[^\[\]]++|(?R))+\])';
const _array =
    r'->\s*\K(?&array_structure)(?(DEFINE)(?<array_structure>\[(?&content)\])(?<object_structure>\{(?&content)\})(?<content>(?:[^{}\[\]]*|(?&array_structure)|(?&object_structure))*))';
const _object =
    r'->\s*\K(?&object_structure)(?(DEFINE)(?<array_structure>\[(?&content)\])(?<object_structure>\{(?&content)\})(?<content>(?:[^{}\[\]]*|(?&array_structure)|(?&object_structure))*))';
const _standaloneLine =
    r'''(?m:^[ \t]*(?<blkSLB>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkSLB))*+\})[ \t]*(?=\r?$))''';
const _helperSource =
    '''
Top:: I {
  text = "a[x [y]]b"
  regex_subst(text, /$_square/, "-", "g")
  return([text, ["[x [y]]", "x"].filter_match(/$_square/), split("a[x [y]]b", /$_square/)])
}
''';

void main() {
  test(
    'SDK input construction and owned copies preserve identity and members',
    () {
      final supplied = RegExp('(?<word>x)', unicode: true);
      final alternative = RuntimeRegexAlternative(
        index: 3,
        pattern: 'authored-pattern',
        regex: supplied,
      );
      final RuntimeRegexPattern regex = alternative.regex;
      final RuntimeRegexPatternMatch match = regex.firstMatch('🙂x')!;
      final Pattern asPattern = regex;
      final Match asMatch = match;
      final copy = RuntimeRegexAlternative.fromPattern(
        index: 4,
        pattern: alternative.pattern,
        regex: regex,
      );
      expect(regex, same(supplied));
      expect(asPattern, same(supplied));
      expect(asMatch, same(match));
      expect(match.pattern, same(regex));
      expect(copy.regex, same(supplied));
      expect([alternative.index, copy.index], [3, 4]);
      expect(copy.pattern, 'authored-pattern');
      expect(regex.pattern, '(?<word>x)');
      expect(regex.isUnicode, isTrue);
      expect(match.input, '🙂x');
      expect([match.start, match.end, match.groupCount], [2, 3, 1]);
      expect(match[0], 'x');
      expect(match.groups([0, 1]), ['x', 'x']);
      expect(match.groupNames, ['word']);
      expect(match.namedGroup('word'), 'x');
      expect('axa'.replaceAll(regex, '-'), 'a-a');
      expect('axa'.split(asPattern), ['a', 'a']);
    },
  );

  test(
    'normalization, options and nullable captures retain exact metadata',
    () {
      const pattern = r'(?ims)(?P<left>a)?(?P<right>b)';
      final compiled = RuntimeRegexAlternation.compile([
        pattern,
      ], unicode: true);
      final regex = compiled.alternatives.single.regex;
      expect(compiled.alternatives.single.pattern, pattern);
      expect(regex.pattern, '(?<left>a)?(?<right>b)');
      expect(
        [
          regex.isCaseSensitive,
          regex.isMultiLine,
          regex.isUnicode,
          regex.isDotAll,
        ],
        [false, true, true, true],
      );
      final match = regex.firstMatch('B')!;
      expect(match.groups([0, 1, 2]), ['B', null, 'B']);
      expect(match.groupNames.toSet(), {'left', 'right'});
      expect(match.namedGroup('left'), isNull);
      expect(match.namedGroup('right'), 'B');
      final projected = compiled.consumeMatch('B', 0)!;
      expect(projected.groups, ['B', '', 'B']);
      expect(projected.captures, ['B']);
      expect(projected.named, {'right': 'B'});
      expect(internal.stagedCaptureCodeUnitSpan(projected, 0), (
        start: 0,
        end: 1,
      ));
    },
  );

  final canonical = parseSpec(File('../specs/spec.spec').readAsStringSync());
  String rulePattern(String label) => canonical
      .findRule(label)!
      .body
      .map((element) => element.kind)
      .whereType<RegexBodyElementKind>()
      .single
      .pattern;
  test('bare fluent patterns reserve lifecycle labels at physical starts', () {
    final bare = RuntimeRegexAlternation.compile([
      rulePattern('bare_edge_fluent'),
    ]);
    for (final marker in ['I', 'LS', 'LE', 'LX', 'E', 'EX', 'IT']) {
      for (final indent in ['', ' ', '\t']) {
        expect(bare.consumeMatch('$indent$marker .return("value")', 0), isNull);
      }
    }
    for (final target in ['IChild', 'ITeam', 'I綿']) {
      final match = bare.consumeMatch('  $target.return("value")', 0);
      expect(match?.namedCapture('target'), target);
      expect(match?.namedCapture('chain'), '.return("value")');
    }
    final indexed = bare.consumeMatch('  I[second].return("value")', 0);
    expect(indexed?.namedCapture('target'), 'I');
    expect(indexed?.namedCapture('selector'), 'second');
  });
  test('function patterns consume complete regex literals before braces', () {
    for (final (label, params, capture) in [
      ('function_definition', 'value', 'blkFN'),
      ('variadic_function_definition', 'value, ...rest', 'blkVFN'),
    ]) {
      final function = RuntimeRegexAlternation.compile([rulePattern(label)]);
      const body = r'{ return(if(1) { return(matches(value, /\/[}]/i)) }) }';
      final definition = 'fn probe($params) $body';
      final match = function.consumeMatch('$definition\nNext: /x/', 0);
      expect(match?.namedCapture(capture), body);
      expect(match?.codeUnitEnd, definition.length);

      final unclosed = 'fn probe($params) { return(matches(value, /}/))';
      expect(function.consumeMatch('$unclosed\nNext: /x/', 0), isNull);
    }
  });
  test('a division call cannot borrow a later pattern delimiter', () {
    final function = RuntimeRegexAlternation.compile([
      rulePattern('function_definition'),
    ]);
    for (final (body, following) in [
      (r'{ return([/(8, 2), matches(value, /word}/)]) }', '\nNext: /x/'),
      (r'{ return([/(num_add(4, 4), 2), matches(value, /]}/)]) }', ''),
      (r'{ return(matches(value, /(a,b),c}/)) }', ''),
      (r'{ pattern = /(})/ }', ' /x/'),
    ]) {
      final definition = 'fn probe(value) $body';
      final match = function.consumeMatch('$definition$following', 0);
      expect(match?.namedCapture('blkFN'), body);
      expect(match?.codeUnitEnd, definition.length);
    }
  });
  const block = '{ return(7) }';
  final families = <(String, String, String, String, Map<String, String>)>[
    ('square', _square, '[x [y]]', '[x [y]]', {}),
    (
      'scalar return',
      r'''->\s*\K(?:\$\d+|"[^"]*"|'[^']*')''',
      '-> "value"',
      '"value"',
      {},
    ),
    ('array return', _array, '-> [x {y}]', '[x {y}]', {}),
    ('object return', _object, '-> {x [y]}', '{x [y]}', {}),
    ('standalone line', _standaloneLine, block, block, {'blkSLB': block}),
    for (final (label, subject, named) in [
      ('action_block', '-> Child $block', {'blkAB': block}),
      (
        'action_fluent',
        '-> Child.trim() $block',
        {'chAF': '.trim()', 'blkAF': block},
      ),
      ('blind_block', '=> Child $block', {'blkBB': block}),
      (
        'blind_fluent',
        '=> Child.trim() $block',
        {'chBF': '.trim()', 'blkBF': block},
      ),
      ('bare_edge_block', 'Child $block', {'targets': 'Child', 'blkBE': block}),
      (
        'bare_edge_fluent',
        'Child.trim() $block',
        {'target': 'Child', 'chain': '.trim()', 'blkBEF': block},
      ),
      ('lifecycle_block_line', 'LS $block', {'blkLBL': block}),
      ('lifecycle_block', 'LS $block', {'blkLB': block}),
      (
        'lifecycle_fluent',
        'LS.trim() $block',
        {'chLF': '.trim()', 'blkLF': block},
      ),
      ('standalone_lifecycle_block', block, {'blkSLB': block}),
      (
        'function_definition',
        'fn value(arg) $block',
        {'params': 'arg', 'blkFN': block},
      ),
      (
        'variadic_function_definition',
        'fn value(arg, ...rest) $block',
        {'params': 'arg', 'rest_param': 'rest', 'blkVFN': block},
      ),
    ])
      (label, rulePattern(label), subject, subject, named),
  ];
  for (final (name, pattern, subject, expected, named) in families) {
    test('owned views retain bounded family $name', () {
      final compiled = RuntimeRegexAlternation.compile(
        [pattern],
        caseSensitive: false,
        multiLine: true,
        unicode: true,
        dotAll: true,
      );
      final RuntimeRegexPattern regex = compiled.alternatives.single.regex;
      final Pattern asPattern = regex;
      final raw = regex.firstMatch(subject)!;
      final Match asMatch = raw;
      expect(raw.pattern, same(regex));
      expect(asMatch.pattern, same(asPattern));
      expect(raw.group(0), expected);
      expect(regex.stringMatch(subject), expected);
      expect(regex.hasMatch(subject), isTrue);
      expect(regex.hasMatch('!'), isFalse);
      expect(regex.matchAsPrefix(subject)?.group(0), expected);
      expect(regex.allMatches(subject).map((match) => match[0]), [expected]);
      expect(asPattern.allMatches(subject).single.group(0), expected);
      expect(
        [
          regex.isCaseSensitive,
          regex.isMultiLine,
          regex.isUnicode,
          regex.isDotAll,
        ],
        [false, true, true, true],
      );
      expect(raw.groupNames.toSet(), named.keys.toSet());
      for (final entry in named.entries) {
        expect(raw.namedGroup(entry.key), entry.value);
      }
      if (name == 'bare_edge_fluent') {
        expect(raw.groups([1, 2, 3, 4, 5]), [
          null,
          'Child',
          null,
          '.trim()',
          block,
        ]);
      }
      expect(compiled.seekMatch(subject, 0)!.named, named);
      final copy = RuntimeRegexAlternative.fromPattern(
        index: 8,
        pattern: pattern,
        regex: regex,
      );
      expect(copy.regex, same(regex));
      expect(copy.regex.firstMatch(subject)?.group(0), expected);
    });
  }

  test(
    'capture instrumentation preserves options and distinct equal spans',
    () {
      final equal = RuntimeRegexAlternation.compile(
        ['(a)(a)'],
        caseSensitive: false,
        unicode: true,
      ).seekMatch('🙂AA', 0)!;
      expect(equal.captures, ['A', 'A']);
      expect(internal.stagedCaptureCodeUnitSpan(equal, 0), (start: 2, end: 3));
      expect(internal.stagedCaptureCodeUnitSpan(equal, 1), (start: 3, end: 4));
      final options = RuntimeRegexAlternation.compile(
        ['^a(.)'],
        caseSensitive: false,
        multiLine: true,
        unicode: true,
        dotAll: true,
      ).seekMatch('🙂\nA\n', 0)!;
      expect(options.captures, ['\n']);
      expect(internal.stagedCaptureCodeUnitSpan(options, 0), (
        start: 4,
        end: 5,
      ));
    },
  );

  test('zero progress and unsupported recursion retain their boundaries', () {
    final compiled = RuntimeRegexAlternation.compile([r'(?<empty>)']);
    final regex = compiled.alternatives.single.regex;
    expect(regex.allMatches('xx').map((match) => match.start), [0, 1, 2]);
    final empty = compiled.consumeMatch('xx', 1)!;
    expect(empty.isZeroWidth, isTrue);
    expect(empty.isZeroProgressFrom(1), isTrue);
    expect(empty.namedCapture('empty'), '');
    expect(
      () => RuntimeRegexAlternation.compile(['(?R)']),
      throwsFormatException,
    );
  });

  test('normal source helpers retain structural Pattern behavior', () {
    final spec = parseSpec(_helperSource);
    final compiled = compileSpec(spec);
    final restored = SpecFile.fromJson(
      (jsonDecode(jsonEncode(spec.toJson())) as Map).cast<String, Object?>(),
    );
    final expected = [
      'a-b',
      ['[x [y]]'],
      ['a', 'b'],
    ];
    expect(LinkedSpecRuntimeEngine(compiled).execute('').value, expected);
    expect(
      LinkedSpecRuntimeEngine(compileSpec(restored)).execute('').value,
      expected,
    );
    expect(
      executeGeneratedParserV2(
        compiled,
        buildGeneratedRulePlan(compiled),
        '',
        'regex-views.spec',
      ),
      expected,
    );
  });

  test(
    'isolated public caller retains views and fresh emitted helpers',
    () async {
      final root = Platform.environment['LINKEDSPEC_REPO_ROOT'];
      if (root == null || root.isEmpty) {
        throw StateError('Run this test through the project-data wrapper');
      }
      final scratchRoot = Directory('$root/.linkedspec-data/scratch')
        ..createSync(recursive: true);
      final scratch = scratchRoot.createTempSync('dart-regex-api-');
      try {
        Directory('${scratch.path}/bin').createSync();
        Directory('${scratch.path}/lib').createSync();
        File('${scratch.path}/pubspec.yaml').writeAsStringSync('''
name: linkedspec_regex_api_probe
publish_to: none
environment:
  sdk: ">=3.9.0 <4.0.0"
dependencies:
  linkedspec_dart:
    path: ../../../dart
''');
        File('${scratch.path}/profiles.json').writeAsStringSync(
          jsonEncode([
            for (final (name, pattern, subject, _, _) in families)
              {'name': name, 'pattern': pattern, 'subject': subject},
          ]),
        );
        File('${scratch.path}/lib/generated.dart').writeAsStringSync(
          emitDartSourceV2(
            compileSpec(parseSpec(_helperSource)),
            'regex-views/isolated-helper.spec',
          ),
        );
        File('${scratch.path}/bin/main.dart').writeAsStringSync(r'''
import 'dart:convert';
import 'dart:io';
import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:linkedspec_regex_api_probe/generated.dart' as generated;

void main(List<String> args) {
  final supplied = RegExp('(?<word>x)', unicode: true);
  final alternative = RuntimeRegexAlternative(
    index: 3, pattern: 'authored-pattern', regex: supplied,
  );
  final RuntimeRegexPattern sdk = alternative.regex;
  final RuntimeRegexPatternMatch sdkMatch = sdk.firstMatch('🙂x')!;
  final Pattern sdkPattern = sdk;
  final Match asMatch = sdkMatch;
  final sdkCopy = RuntimeRegexAlternative.fromPattern(
    index: 4, pattern: alternative.pattern, regex: sdk,
  );
  final rows = <Object?>[];
  for (final row in jsonDecode(File(args.single).readAsStringSync()) as List) {
    final compiled = RuntimeRegexAlternation.compile(
      [row['pattern'] as String],
      caseSensitive: false, multiLine: true, unicode: true, dotAll: true,
    );
    final RuntimeRegexPattern regex = compiled.alternatives.single.regex;
    final RuntimeRegexPatternMatch match = regex.firstMatch(row['subject'])!;
    final Pattern patternView = regex;
    final Match matchView = match;
    final copy = RuntimeRegexAlternative.fromPattern(
      index: 8, pattern: compiled.alternatives.single.pattern, regex: regex,
    );
    rows.add({
      'name': row['name'],
      'pattern': regex.pattern,
      'authored': compiled.alternatives.single.pattern,
      'whole': match.group(0),
      'named': {for (final name in match.groupNames) name: match.namedGroup(name)},
      'operations': [
        regex.stringMatch(row['subject']),
        regex.matchAsPrefix(row['subject'])?.group(0),
        patternView.allMatches(row['subject']).map((value) => value[0]).toList(),
        regex.hasMatch(row['subject']), regex.hasMatch('!'),
      ],
      'options': [regex.isCaseSensitive, regex.isMultiLine,
        regex.isUnicode, regex.isDotAll],
      'identity': [identical(match.pattern, regex), identical(copy.regex, regex),
        identical(matchView.pattern, patternView)],
    });
  }
  final nullable = RuntimeRegexAlternation.compile(
    [r'(?ims)(?P<left>a)?(?P<right>b)'], unicode: true,
  ).seekMatch('🙂B', 0)!;
  final empty = RuntimeRegexAlternation.compile([r'(?<empty>)']);
  var recursionRejected = false;
  try {
    RuntimeRegexAlternation.compile(['(?R)']);
  } on FormatException {
    recursionRejected = true;
  }
  print(jsonEncode({
    'sdk': {
      'identity': [identical(sdk, supplied), identical(sdkCopy.regex, supplied),
        identical(sdkMatch.pattern, sdk), identical(asMatch, sdkMatch)],
      'groups': sdkMatch.groups([0, 1]),
      'named': sdkMatch.namedGroup('word'),
      'range': [asMatch.start, asMatch.end],
      'split': 'axa'.split(sdkPattern),
      'replace': 'axa'.replaceAll(sdk, '-'),
    },
    'families': rows,
    'nullable': {
      'groups': nullable.groups, 'captures': nullable.captures,
      'named': nullable.named,
      'range': [nullable.codeUnitStart, nullable.codeUnitEnd,
        nullable.charStart, nullable.charEnd],
    },
    'zero_width': empty.alternatives.single.regex.allMatches('xx')
      .map((match) => match.start).toList(),
    'recursion_rejected': recursionRejected,
    'emitted': [generated.execute(''), generated.execute('')],
  }));
}
''');
        final environment = {
          ...Platform.environment,
          'PUB_CACHE': '${scratch.path}/pub-cache',
        };
        Future<ProcessResult> run(List<String> arguments) async {
          final result = await Process.run(
            Platform.resolvedExecutable,
            arguments,
            workingDirectory: scratch.path,
            environment: environment,
          );
          expect(
            result.exitCode,
            0,
            reason: '$arguments\n${result.stdout}\n${result.stderr}',
          );
          return result;
        }

        await run(['pub', 'get', '--offline']);
        await run(['analyze', '--fatal-infos', '--fatal-warnings']);
        final result = await run(['run', 'bin/main.dart', 'profiles.json']);
        expect(jsonDecode((result.stdout as String).trim()), {
          'sdk': {
            'identity': [true, true, true, true],
            'groups': ['x', 'x'],
            'named': 'x',
            'range': [2, 3],
            'split': ['a', 'a'],
            'replace': 'a-a',
          },
          'families': [
            for (final (name, pattern, _, expected, named) in families)
              {
                'name': name,
                'pattern': pattern,
                'authored': pattern,
                'whole': expected,
                'named': named,
                'operations': [
                  expected,
                  expected,
                  [expected],
                  true,
                  false,
                ],
                'options': [false, true, true, true],
                'identity': [true, true, true],
              },
          ],
          'nullable': {
            'groups': ['B', '', 'B'],
            'captures': ['B'],
            'named': {'right': 'B'},
            'range': [2, 3, 1, 2],
          },
          'zero_width': [0, 1, 2],
          'recursion_rejected': true,
          'emitted': [
            for (var repeat = 0; repeat < 2; repeat += 1)
              [
                'a-b',
                ['[x [y]]'],
                ['a', 'b'],
              ],
          ],
        });
        File('${scratch.path}/bin/legacy_result.dart').writeAsStringSync(r'''
import 'package:linkedspec_dart/linkedspec_dart.dart';
void main() {
  final alternative = RuntimeRegexAlternative(
    index: 0, pattern: 'x', regex: RegExp('x'),
  );
  final RegExp legacy = alternative.regex;
  print(legacy.pattern);
}
''');
        final legacy = await Process.run(
          Platform.resolvedExecutable,
          [
            'analyze',
            '--fatal-infos',
            '--fatal-warnings',
            'bin/legacy_result.dart',
          ],
          workingDirectory: scratch.path,
          environment: environment,
        );
        expect(legacy.exitCode, isNot(0));
        expect(legacy.stdout, contains('invalid_assignment'));
        expect(legacy.stdout, contains('RuntimeRegexPattern'));
        expect(legacy.stdout, contains('RegExp'));
      } finally {
        scratch.deleteSync(recursive: true);
      }
      expect(scratch.existsSync(), isFalse);
    },
  );
}
