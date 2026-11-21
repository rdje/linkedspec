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
      ('bare_edge_block', 'Child $block', {'blkBE': block}),
      ('bare_edge_fluent', 'Child.trim() $block', {'blkBEF': block}),
      ('lifecycle_block_line', 'LS $block', {'blkLBL': block}),
      ('lifecycle_block', 'LS $block', {'blkLB': block}),
      (
        'lifecycle_fluent',
        'LS.trim() $block',
        {'chLF': '.trim()', 'blkLF': block},
      ),
      ('standalone_lifecycle_block', block, {'blkSLB': block}),
      ('function_definition', 'fn value(arg) $block', {'blkFN': block}),
      (
        'variadic_function_definition',
        'fn value(arg, ...rest) $block',
        {'blkVFN': block},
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
        expect(raw.groups([1, 2, 3, 4]), ['Child', null, '.trim()', block]);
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
    final source =
        '''
Top:: I {
  text = "a[x [y]]b"
  regex_subst(text, /$_square/, "-", "g")
  return([text, ["[x [y]]", "x"].filter_match(/$_square/), split("a[x [y]]b", /$_square/)])
}
''';
    final spec = parseSpec(source);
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
}
