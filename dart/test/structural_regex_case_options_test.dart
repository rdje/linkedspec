import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

const _fixedPattern =
    r'''fn[ \t]+([A-Za-z_]\w*)\s*\(([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)?\)\s*(?<blkFN>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkFN))*+\})''';
const _variadicPattern =
    r'''fn[ \t]+([A-Za-z_]\w*)\s*\((?:([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s*,\s*)?\.\.\.([A-Za-z_]\w*)\)\s*(?<blkVFN>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkVFN))*+\})''';
const _linePattern =
    r'''(?m:^[ \t]*(I|LS|LE|LX|E|EX|IT)[ \t]*(?<blkLBL>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkLBL))*+\})[ \t]*(?=\r?$))''';
const _lifecyclePattern =
    r'''(I|LS|LE|LX|E|EX|IT)[ \t]*(?<blkLB>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkLB))*+\})''';
const _fluentPattern =
    r'''(I|LS|LE|LX|E|EX|IT)(?<chLF>(?:\s*\.\s*\w++(?<prnLF>\s*\((?:[^()"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&prnLF))*+\))?+)++)(?:\s*(?<blkLF>\{(?:[^{}"']++|"(?:\\.|[^"])*+"|'(?:\\.|[^'])*+'|(?&blkLF))*+\}))?+''';

String _helperSource(String pattern, String subject) =>
    '''
Top:: I {
  sensitive = "$subject"
  insensitive = sensitive
  regex_subst(sensitive, /$pattern/, "replaced", "")
  regex_subst(insensitive, /$pattern/, "replaced", "i")
  return([sensitive, insensitive])
}
''';

void main() {
  final cases = [
    (
      'fixed',
      _fixedPattern,
      'fn value(arg) { return(7) }',
      'FN value(arg) { return(7) }',
      ['value', 'arg', '{ return(7) }'],
      {'blkFN': '{ return(7) }'},
    ),
    (
      'variadic',
      _variadicPattern,
      'fn value(arg, ...rest) { return(7) }',
      'FN value(arg, ...rest) { return(7) }',
      ['value', 'arg', 'rest', '{ return(7) }'],
      {'blkVFN': '{ return(7) }'},
    ),
    (
      'lifecycle line',
      _linePattern,
      ' LS { return(7) }',
      ' ls { return(7) }',
      ['ls', '{ return(7) }'],
      {'blkLBL': '{ return(7) }'},
    ),
    (
      'lifecycle block',
      _lifecyclePattern,
      'LS { return(7) }',
      'ls { return(7) }',
      ['ls', '{ return(7) }'],
      {'blkLB': '{ return(7) }'},
    ),
    (
      'lifecycle fluent',
      _fluentPattern,
      'LS.trim() { return(7) }',
      'ls.trim() { return(7) }',
      ['ls', '.trim()', '{ return(7) }'],
      {'chLF': '.trim()', 'blkLF': '{ return(7) }'},
    ),
  ];

  for (final (name, pattern, original, folded, captures, named) in cases) {
    test('$name retains the default case-sensitive mode', () {
      final compiled = RuntimeRegexAlternation.compile([pattern]);
      final raw = compiled.alternatives.single.regex;
      expect(raw.isCaseSensitive, isTrue);
      expect(raw.hasMatch(original), isTrue);
      expect(raw.hasMatch(folded), isFalse);
      expect(compiled.consumeMatch(folded, 0), isNull);
    });

    test('$name applies ignore-case without changing captures or identity', () {
      final compiled = RuntimeRegexAlternation.compile([
        pattern,
        pattern,
      ], caseSensitive: false);
      final raw = compiled.alternatives.first.regex;
      expect(raw.isCaseSensitive, isFalse);
      expect(raw.hasMatch(original), isTrue);
      final match = raw.firstMatch(folded);
      expect(match, isNotNull);
      expect(match!.group(0), folded);
      expect(match.pattern, same(raw));
      for (final entry in named.entries) {
        expect(match.namedGroup(entry.key), entry.value);
      }
      expect(raw.allMatches('$folded\n$folded').length, 2);
      final consumed = compiled.consumeMatch(folded, 0)!;
      expect(consumed.alternativeIndex, 0);
      expect(consumed.pattern, pattern);
      expect(consumed.captures, captures);
      expect(consumed.named, named);
      final required = compiled.matchAlternative(
        1,
        folded,
        0,
        parseMode: LinkedSpecParseMode.consume,
      )!;
      expect(required.alternativeIndex, 1);
      expect(required.captures, captures);
    });
  }

  test(
    'case mode preserves function offsets, bounded blocks and empty slots',
    () {
      for (final (pattern, subject, captures, blockName) in [
        (
          _fixedPattern,
          'FN value() { return(7) }',
          ['value', '', '{ return(7) }'],
          'blkFN',
        ),
        (
          _variadicPattern,
          'FN value(...rest) { return(7) }',
          ['value', '', 'rest', '{ return(7) }'],
          'blkVFN',
        ),
      ]) {
        final compiled = RuntimeRegexAlternation.compile([
          pattern,
        ], caseSensitive: false);
        final input = '🙂 $subject';
        expect(compiled.consumeMatch(input, 0), isNull);
        final match = compiled.seekMatch(input, 0)!;
        expect(match.codeUnitStart, 3);
        expect(match.charStart, 2);
        expect(match.codeUnitEnd, input.length);
        expect(match.captures, captures);
        expect(match.namedCapture(blockName), '{ return(7) }');
        expect(compiled.consumeMatch(input, 3)?.toJson(), match.toJson());
        expect(
          compiled.consumeMatch(subject.substring(0, subject.length - 1), 0),
          isNull,
        );
      }
      final line = RuntimeRegexAlternation.compile([
        _linePattern,
      ], caseSensitive: false);
      expect(
        line.seekMatch('ignored\n ls { return(7) }\ntrailing', 0)?.text,
        ' ls { return(7) }',
      );
      expect(line.seekMatch(' ls { return(7) } suffix\n', 0), isNull);
      expect(RegExp('fn', caseSensitive: false).hasMatch('FN'), isTrue);
    },
  );

  final helpers = [
    (_fixedPattern, 'FN value() { return(7) }'),
    (_variadicPattern, 'FN value(...rest) { return(7) }'),
  ];
  for (var index = 0; index < helpers.length; index += 1) {
    final (pattern, subject) = helpers[index];
    test('normal helper carrier case mode $index', () {
      final spec = parseSpec(
        _helperSource(pattern, subject),
        sourceId: 'case-options-$index.spec',
      );
      final compiled = compileSpec(spec);
      final restored = SpecFile.fromJson(
        (jsonDecode(jsonEncode(spec.toJson())) as Map).cast<String, Object?>(),
      );
      final results = {
        'source': LinkedSpecRuntimeEngine(compiled).execute('').value,
        'restored': LinkedSpecRuntimeEngine(
          compileSpec(restored),
        ).execute('').value,
        'generated': executeGeneratedParserV2(
          compiled,
          buildGeneratedRulePlan(compiled),
          '',
          spec.sourceId,
        ),
      };
      expect(results, {
        for (final route in ['source', 'restored', 'generated'])
          route: [subject, 'replaced'],
      });
    });
  }

  test('fresh emitted helpers preserve requested case mode on reuse', () async {
    final root = Platform.environment['LINKEDSPEC_REPO_ROOT'];
    if (root == null || root.isEmpty) {
      throw StateError('Run this test through the project-data wrapper');
    }
    final repository = Directory(root);
    final scratchRoot = Directory.fromUri(
      repository.uri.resolve('.linkedspec-data/scratch/'),
    )..createSync(recursive: true);
    final scratch = scratchRoot.createTempSync('dart-regex-case-');
    try {
      for (var index = 0; index < helpers.length; index += 1) {
        final (pattern, subject) = helpers[index];
        final compiled = compileSpec(
          parseSpec(_helperSource(pattern, subject)),
        );
        File('${scratch.path}/case$index.dart').writeAsStringSync(
          emitDartSourceV2(compiled, 'emitted-case-$index.spec'),
        );
      }
      File('${scratch.path}/main.dart').writeAsStringSync(r'''
import 'dart:convert';
import 'case0.dart' as fixed;
import 'case1.dart' as variadic;
void main() {
  print(jsonEncode([fixed.execute(''), fixed.execute(''),
    variadic.execute(''), variadic.execute('')]));
}
''');
      final result = await Process.run(Platform.resolvedExecutable, [
        '--packages=${repository.uri.resolve('dart/.dart_tool/package_config.json').toFilePath()}',
        '${scratch.path}/main.dart',
      ]);
      expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
      expect(jsonDecode((result.stdout as String).trim()), [
        for (final (_, subject) in helpers)
          for (var repeat = 0; repeat < 2; repeat += 1) [subject, 'replaced'],
      ]);
    } finally {
      scratch.deleteSync(recursive: true);
    }
  });
}
