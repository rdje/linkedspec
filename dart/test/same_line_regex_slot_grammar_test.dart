import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

void main() {
  final source = File('../specs/spec.spec').readAsStringSync();
  final parsed = parseSpec(source);
  final pattern = parsed
      .findRule('standalone_lifecycle_block')!
      .body
      .map((element) => element.kind)
      .whereType<RegexBodyElementKind>()
      .single
      .pattern;

  test('current grammar matches complete members before line comments', () {
    final members = {
      'bare_edge_plain': 'Child[slot]',
      'bare_edge_block': 'Child { return("#") }',
      'bare_edge_fluent': 'Child.return("#")',
      'lifecycle_block_line': 'I { return("#") }',
    };
    for (final entry in members.entries) {
      final pattern = parsed
          .findRule(entry.key)!
          .body
          .map((element) => element.kind)
          .whereType<RegexBodyElementKind>()
          .single
          .pattern;
      final matcher = RuntimeRegexAlternation.compile([pattern]);
      final member = ' ${entry.value} \t';
      for (final tail in ['', '\r\n', '# comment\r\n']) {
        final match = matcher.consumeMatch('$member$tail', 0);
        expect(match?.text, member, reason: entry.key);
        expect(match?.codeUnitEnd, member.length, reason: entry.key);
      }
      expect(matcher.consumeMatch('${member}other', 0), isNull);
    }
  });

  test('current bare-member grammar preserves cursor, captures and suffix', () {
    final matcher = RuntimeRegexAlternation.compile([pattern]);
    const prefix = 'Part:';
    const block = '{fake=/x/; text="}"; if(1) { value=2 }}';
    for (final whitespace in ['', ' ', '\t', '\r\n ', '\f']) {
      final input = '$prefix$whitespace${block}first=/a/';
      for (final mode in LinkedSpecParseMode.values) {
        final match = matcher.match(input, prefix.length, parseMode: mode)!;
        expect(match.codeUnitStart, prefix.length);
        expect(
          match.codeUnitEnd,
          prefix.length + whitespace.length + block.length,
        );
        expect(match.text, '$whitespace$block');
        expect(match.captures, [block]);
        expect(match.namedCapture('blkSLB'), block);
        expect(input.substring(match.codeUnitEnd), 'first=/a/');
      }
    }
    expect(matcher.consumeMatch('Part: {unclosed', prefix.length), isNull);
  });

  test('cursor alternative does not drift to an unrelated later brace', () {
    final matcher = RuntimeRegexAlternation.compile([pattern]);
    const blocked = 'Part: unknown {wrong=1}';
    expect(matcher.seekMatch(blocked, 5), isNull);
    expect(matcher.consumeMatch(blocked, 5), isNull);

    final input = '$blocked\r\n {right=2}next=/x/';
    final match = matcher.seekMatch(input, 5)!;
    expect(match.codeUnitStart, blocked.length + 2);
    expect(match.text, ' {right=2}');
    expect(match.captures, ['{right=2}']);
    expect(matcher.consumeMatch(input, 5), isNull);

    final raw = matcher.alternatives.single.regex;
    expect(
      raw
          .allMatches('Part: {a=1}{b=2} junk {wrong=3}\n {c=4}', 5)
          .map((match) => match.namedGroup('blkSLB')),
      ['{a=1}', '{b=2}', '{c=4}'],
    );
  });

  test(
    'current bare edge tokens are bounded by the cursor or a line start',
    () {
      final cases = [
        (
          rule: 'bare_edge_plain',
          source: 'Ié[second]',
          reserved: 'I',
          fields: {'target': 'Ié', 'selector': 'second'},
        ),
        (
          rule: 'bare_edge_block',
          source: 'Child[second] | Other[0] { return("}") }',
          reserved: 'I { return("entry") }',
          fields: {
            'targets': 'Child[second] | Other[0]',
            'blkBE': '{ return("}") }',
          },
        ),
        (
          rule: 'bare_edge_fluent',
          source: 'Child[second].return(match_text())',
          reserved: 'I.return("entry")',
          fields: {
            'target': 'Child',
            'selector': 'second',
            'chain': '.return(match_text())',
          },
        ),
      ];
      for (final item in cases) {
        final pattern = parsed
            .findRule(item.rule)!
            .body
            .map((element) => element.kind)
            .whereType<RegexBodyElementKind>()
            .single
            .pattern;
        final matcher = RuntimeRegexAlternation.compile([pattern]);
        const header = 'Top::';
        final direct = '$header\t${item.source}';
        for (final mode in LinkedSpecParseMode.values) {
          final match = matcher.match(direct, header.length, parseMode: mode)!;
          expect(match.codeUnitStart, header.length);
          expect(match.text, '\t${item.source}');
          expect(match.namedCapture('inline_bare'), '');
          for (final field in item.fields.entries) {
            expect(match.namedCapture(field.key), field.value);
          }
        }
        expect(matcher.seekMatch('$header ?', header.length), isNull);
        expect(
          matcher.seekMatch('$header ? ${item.source}', header.length),
          isNull,
        );
        expect(
          matcher.consumeMatch('$header ${item.reserved}', header.length),
          isNull,
        );

        final laterLine = '$header ? \r\n \t${item.source}\r\n';
        final match = matcher.seekMatch(laterLine, header.length)!;
        expect(match.codeUnitStart, header.length + 5);
        expect(match.namedCapture('inline_bare'), isNull);
        for (final field in item.fields.entries) {
          expect(match.namedCapture(field.key), field.value);
        }
      }
    },
  );

  test(
    'the authored parser retains bare edges only at legal member starts',
    () {
      final engine = LinkedSpecRuntimeEngine(compileSpec(parsed));
      const rules = '\nChild:\n /a/\n second=/b/\n';
      const member = 'Child[second].return(match_text())';
      const expected = {
        'type': 'bare_edge',
        'source_form': 'bare',
        'target': 'Child',
        'index': 'second',
        'fluent': '.return(match_text())',
      };
      for (final prefix in ['Top:: ', 'Top::\n ', 'Top:: /x/\n ']) {
        final paragraphs = engine.execute('$prefix$member$rules').value as List;
        expect((paragraphs.first as List).last, expected);
      }
      final earlier = engine.execute('Top:: /x/ $member$rules').value as List;
      expect((earlier.first as List).map((record) => record['type']), [
        'rule',
        'regex',
      ]);
    },
  );

  test(
    'current grammar retains exact same-line ASTs through Dart carriers',
    () {
      final manifest =
          jsonDecode(
                File(
                  '../docs/checkpoints/SESSION-STARTUP-READING.86.5.3-cli.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final compiled = compileSpec(parsed);
      final native = LinkedSpecRuntimeEngine(compiled);
      final reconstructed = LinkedSpecRuntimeEngine(
        compileSpec(
          SpecFile.fromJson(
            Map<String, Object?>.from(
              jsonDecode(jsonEncode(parsed.toJson())) as Map,
            ),
          ),
        ),
      );
      final plan = buildGeneratedRulePlan(compiled);
      for (final row in manifest['cases'] as List<dynamic>) {
        final input = (row['args'] as List<dynamic>).last as String;
        final expected = jsonDecode(row['expect']['stdout']['text'] as String);
        for (final text in [input, input.replaceAll('\n', '\r\n')]) {
          expect(
            native.execute(text).value,
            expected,
            reason: row['id'] as String,
          );
          expect(
            reconstructed.execute(text).value,
            expected,
            reason: row['id'] as String,
          );
          expect(
            executeGeneratedParserV2(
              compiled,
              plan,
              text,
              'same-line-grammar.spec',
            ),
            expected,
            reason: row['id'] as String,
          );
        }
      }
    },
  );
}
