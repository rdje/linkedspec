import 'dart:convert';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

const _prefix = 'fn unused(value) { return(value) }\n\n';

Map<String, Object?> _request(String detail) => {
  'contract': 'linkedspec-semantic-query-v1',
  'operation': 'list',
  'subjects': <Object?>[],
  'record_kinds': <Object?>[],
  'relation_kinds': <Object?>[],
  'direction': 'outgoing',
  'page': {'after_id': null, 'limit': 100},
  'budget': {'max_records': 1000, 'max_relations': 2000, 'max_depth': 4},
  'source': {'detail': detail, 'include_content_digest': false},
};

SemanticIndex _index(
  String source, [
  SemanticSourceDetail ceiling = SemanticSourceDetail.text,
]) => SemanticIndex.fromSource(
  source,
  options: SemanticIndexOptions(
    logicalName: 'action-source.spec',
    sourceDetailCeiling: ceiling,
  ),
);

List<Map<String, Object?>> _records(
  Map<String, Object?> response,
  String kind,
) => (response['records']! as List<Object?>)
    .cast<Map<String, Object?>>()
    .where((record) => record['kind'] == kind)
    .toList();

void _expectSource(
  String source,
  Map<String, Object?> record,
  String excerpt,
  int start,
) {
  final ref = record['source']! as Map<String, Object?>;
  final span = ref['span']! as Map<String, Object?>;
  expect(ref['excerpt'], excerpt);
  expect(ref['logical_name'], 'action-source.spec');
  expect(span['start_byte'], utf8.encode(source.substring(0, start)).length);
  expect(
    span['end_byte'],
    utf8.encode(source.substring(0, start + excerpt.length)).length,
  );
  final before = source.substring(0, start);
  final end = source.substring(0, start + excerpt.length);
  expect(span['start_line'], '\n'.allMatches(before).length + 1);
  expect(span['end_line'], '\n'.allMatches(end).length + 1);
  expect(
    span['start_column'],
    before.substring(before.lastIndexOf('\n') + 1).runes.length + 1,
  );
  expect(
    span['end_column'],
    end.substring(end.lastIndexOf('\n') + 1).runes.length + 1,
  );
  final bytes = utf8.encode(source);
  expect(
    utf8.decode(
      bytes.sublist(span['start_byte']! as int, span['end_byte']! as int),
    ),
    excerpt,
  );
}

void main() {
  final matchers = <String>[
    'x',
    'trim(x)',
    'trim(" x ")',
    r'[{}]trim(x)',
    r'trim(x)\/trim(y)',
    r'trim\(x\)|trim(y)',
    'é🙂trim(x)',
    'trim(trim(x))',
    'return(value)trim(x)',
  ];
  for (final matcher in matchers) {
    test('authored action owns calls after matcher $matcher', () {
      const body = 'value = trim(" x "); return(value)';
      final source =
          '$_prefix'
          'Top::\n /$matcher/ -> Top { $body }\n';
      final bodyStart = source.length - ' }\n'.length - body.length;
      final response = _index(source).queryNeutral(_request('text')).toJson();
      expect(response['ok'], true);
      final calls = _records(response, 'call');
      expect(calls.map((r) => r['id']), [
        'call:edge:rule:Top:0:0',
        'call:edge:rule:Top:0:1',
      ]);
      _expectSource(
        source,
        calls[0],
        'trim(" x ")',
        bodyStart + 'value = '.length,
      );
      _expectSource(
        source,
        calls[1],
        'return(value)',
        bodyStart + 'value = trim(" x "); '.length,
      );
      final bindings = _records(response, 'binding');
      expect(bindings, hasLength(1));
      _expectSource(
        source,
        bindings.single,
        'trim(" x ")',
        bodyStart + 'value = '.length,
      );
    });
  }

  for (final prefix in ['slot = /trim(x)/ -> Top', '/trim(x)/\n -> Top']) {
    test('parsed matcher ownership for $prefix', () {
      const body = 'value = trim(" x "); return(value)';
      final source = '${_prefix}Top::\n $prefix { $body }\n';
      final start = source.length - ' }\n'.length - body.length;
      final calls = _records(
        _index(source).queryNeutral(_request('text')).toJson(),
        'call',
      );
      expect(calls, hasLength(2));
      _expectSource(
        source,
        calls.first,
        'trim(" x ")',
        start + 'value = '.length,
      );
    });
  }

  // Inline owner boundary controls.
  for (final prefix in [
    'Top:: /x/ -> Top',
    'Top::/trim(x)/ -> Top',
    'Top:: slot  =  /trim(x)/ -> Top',
    'Töp:: OR /trim(x)/ -> Töp',
  ]) {
    test('inline parsed matcher ownership for $prefix', () {
      const body = 'value = trim(" x "); return(value)';
      final source = '$_prefix$prefix { $body }\n';
      final start = source.length - ' }\n'.length - body.length;
      final calls = _records(
        _index(source).queryNeutral(_request('text')).toJson(),
        'call',
      );
      expect(calls, hasLength(2));
      _expectSource(
        source,
        calls.first,
        'trim(" x ")',
        start + 'value = '.length,
      );
    });
  }

  test(
    'nested and repeated calls retain preorder and distinct source positions',
    () {
      const body =
          'label = "trim(x)"; value = trim(trim("é🙂")); value = trim(" z "); return(value)';
      final source =
          '$_prefix'
          'Top::\n /trim(trim(x))/ -> Top { $body }\n';
      final start = source.length - ' }\n'.length - body.length;
      final calls = _records(
        _index(source).queryNeutral(_request('text')).toJson(),
        'call',
      );
      final expected = <(String, int)>[
        ('trim(trim("é🙂"))', body.indexOf('trim(trim(')),
        ('trim("é🙂")', body.indexOf('trim("é🙂")')),
        ('trim(" z ")', body.indexOf('trim(" z ")')),
        ('return(value)', body.indexOf('return(value)')),
      ];
      expect(calls, hasLength(expected.length));
      for (var i = 0; i < expected.length; i++) {
        expect(calls[i]['id'], 'call:edge:rule:Top:0:$i');
        _expectSource(source, calls[i], expected[i].$1, start + expected[i].$2);
      }
    },
  );

  test('multiline CRLF action retains physical Unicode coordinates', () {
    const body =
        '\r\n   label = "é🙂";\r\n   value = trim(\r\n     " x "\r\n   );\r\n   return(value)\r\n ';
    final source =
        '${_prefix.replaceAll('\n', '\r\n')}Top::\r\n /trim(x)/ -> Top {$body}\r\n';
    final start = source.indexOf(body) + body.indexOf('trim(');
    const excerpt = 'trim(\r\n     " x "\r\n   )';
    final calls = _records(
      _index(source).queryNeutral(_request('text')).toJson(),
      'call',
    );
    expect(calls, hasLength(2));
    _expectSource(source, calls.first, excerpt, start);
  });

  for (final ceiling in SemanticSourceDetail.values) {
    test('matcher exclusion preserves ${ceiling.wireName} source ceiling', () {
      const source =
          '${_prefix}Top::\n /trim(x)/ -> Top { value = trim(" x "); return(value) }\n';
      final response = _index(
        source,
        ceiling,
      ).queryNeutral(_request(ceiling.wireName)).toJson();
      expect(response['ok'], true);
      final calls = _records(response, 'call');
      expect(calls, hasLength(2));
      if (ceiling == SemanticSourceDetail.none) {
        expect(calls.every((r) => r['source'] == null), true);
      } else {
        final ref = calls.first['source']! as Map<String, Object?>;
        expect(
          ref['excerpt'],
          ceiling == SemanticSourceDetail.text ? 'trim(" x ")' : null,
        );
        expect(
          ref['span'],
          ceiling == SemanticSourceDetail.span ||
                  ceiling == SemanticSourceDetail.text
              ? isNotNull
              : isNull,
        );
      }
      if (ceiling != SemanticSourceDetail.text) {
        final denied = _index(
          source,
          ceiling,
        ).queryNeutral(_request('text')).toJson();
        expect(denied['ok'], false);
        expect(
          (denied['diagnostics']! as List<Object?>).first,
          containsPair('code', 'semantic_query_source_detail_forbidden'),
        );
      }
    });
  }
}
