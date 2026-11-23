import 'dart:convert';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

typedef _Case = (String, String, Object?);

// ORIGINAL_6_BEGIN
const _originalSix = <_Case>[
  ('array_small', 'slice([1, 2, 3], 1, 2)', [2, 3]),
  ('array_large_safe', 'slice([1, 2, 3], 0, 9223372036854775807)', [1, 2, 3]),
  ('array_large_overflow', 'slice([1, 2, 3], 1, 9223372036854775807)', [2, 3]),
  ('string_small', 'substr("abc", 1, 2)', 'bc'),
  ('string_large_safe', 'substr("abc", 0, 9223372036854775807)', 'abc'),
  ('string_large_overflow', 'substr("abc", 1, 9223372036854775807)', 'bc'),
];
// ORIGINAL_6_END

// ORIGINAL_TYPED_8_BEGIN
const _originalTyped = <_Case>[
  ('small', 'input_slice(1, 2)', 'ab'),
  ('large_at_zero', 'input_slice(0, 9223372036854775807)', 'xabc'),
  ('large_at_one', 'input_slice(1, 9223372036854775807)', 'abc'),
  ('large_at_end', 'input_slice(4, 9223372036854775807)', ''),
  ('zero_at_end', 'input_slice(4, 0)', ''),
  ('exact_suffix', 'input_slice(1, 3)', 'abc'),
  ('zero_width', 'input_slice(1, 0)', ''),
  ('whole_input', 'input_slice(0, 4)', 'xabc'),
];
// ORIGINAL_TYPED_8_END

const _arrayBounds = <_Case>[
  ('array_receiver', '[1,2,3].slice(1,9223372036854775807)', [2, 3]),
  ('array_at_end', 'slice([1,2,3],3,9223372036854775807)', []),
  ('array_beyond_end', 'slice([1,2,3],4,9223372036854775807)', []),
  ('array_maximum_start', 'slice([1,2,3],9223372036854775807,1)', []),
  ('array_adjacent_width', 'slice([1,2,3],2,9223372036854775806)', [3]),
  ('array_zero_width', 'slice([1,2,3],1,0)', []),
  ('array_omitted_width', 'slice([1,2,3],1)', [2, 3]),
  ('array_empty', 'slice([],0,9223372036854775807)', []),
  (
    'array_negative_start_compatibility',
    'slice([1,2,3],-1,9223372036854775807)',
    [1, 2, 3],
  ),
  ('array_negative_width_compatibility', 'slice([1,2,3],1,-1)', []),
];

const _stringBounds = <_Case>[
  ('string_receiver', '"abc".substr(1,9223372036854775807)', 'bc'),
  ('string_at_end', 'substr("abc",3,9223372036854775807)', ''),
  ('string_beyond_end', 'substr("abc",4,9223372036854775807)', ''),
  ('string_maximum_start', 'substr("abc",9223372036854775807,1)', ''),
  ('string_adjacent_width', 'substr("abc",2,9223372036854775806)', 'c'),
  ('string_zero_width', 'substr("abc",1,0)', ''),
  ('string_omitted_width', 'substr("abc",1)', 'bc'),
  ('string_null_width', 'substr("abc",1,undef)', null),
  ('string_empty', 'substr("",0,9223372036854775807)', ''),
  ('string_unicode_suffix', 'substr("a🙂é",1,9223372036854775807)', '🙂é'),
  ('string_unicode_width', 'substr("a🙂é",1,1)', '🙂'),
  ('string_negative_width_compatibility', 'substr("abc",1,-1)', ''),
];

const _typedBounds = <_Case>[
  ('typed_beyond_end', 'input_slice(5,9223372036854775807)', ''),
  (
    'typed_maximum_start',
    'input_slice(9223372036854775807,9223372036854775807)',
    '',
  ),
  ('typed_maximum_start_zero_width', 'input_slice(9223372036854775807,0)', ''),
  ('typed_adjacent_width', 'input_slice(2,9223372036854775806)', 'bc'),
  (
    'typed_negative_start_compatibility',
    'input_slice(-1,9223372036854775807)',
    'xabc',
  ),
  ('typed_negative_width_compatibility', 'input_slice(1,-1)', ''),
];

void _check(String expression, Object? expected, {String input = 'x'}) {
  final contracts = resolveActionExpressionContracts(
    parseActionExpression(expression),
  );
  expect(contracts.ok, isTrue);
  expect(contracts.diagnostics, isEmpty);
  final spec = parseSpec(
    'Top::\n -> Done { return($expression) }\n\nDone:\n /x/\n',
  );
  final restored = SpecFile.fromJson(
    jsonDecode(jsonEncode(spec.toJson())) as Map<String, Object?>,
  );
  for (final (route, candidate) in [
    ('native', spec),
    ('spec_json', restored),
  ]) {
    final result = LinkedSpecRuntimeEngine(compileSpec(candidate)).parse(input);
    expect(result.matched, isTrue, reason: route);
    expect(result.cursorCodeUnit, 1, reason: route);
    expect(result.value, expected, reason: route);
  }
}

void main() {
  test('retains six array/string and eight typed intake sources', () {
    expect(_originalSix, hasLength(6));
    expect(_originalTyped, hasLength(8));
    expect({
      ..._originalSix.map((row) => row.$1),
      ..._originalTyped.map((row) => row.$1),
    }, hasLength(14));
  });
  for (final (id, expression, expected) in [
    ..._originalSix,
    ..._arrayBounds,
    ..._stringBounds,
  ]) {
    test(id, () => _check(expression, expected));
  }
  for (final (id, expression, expected) in [
    ..._originalTyped,
    ..._typedBounds,
  ]) {
    test(id, () => _check(expression, expected, input: 'xabc'));
  }
  for (final (id, expression, expected) in const <_Case>[
    ('typed_unicode_suffix', 'input_slice(1,9223372036854775807)', '🙂éZ'),
    ('typed_unicode_width', 'input_slice(1,1)', '🙂'),
    ('typed_unicode_end', 'input_slice(4,9223372036854775807)', ''),
  ]) {
    test(id, () => _check(expression, expected, input: 'x🙂éZ'));
  }
  test('empty typed input remains empty for an oversized width', () {
    final spec = parseSpec(
      'Top:: I {return(input_slice(0,9223372036854775807))}',
    );
    for (final candidate in [
      spec,
      SpecFile.fromJson(
        jsonDecode(jsonEncode(spec.toJson())) as Map<String, Object?>,
      ),
    ]) {
      final result = LinkedSpecRuntimeEngine(
        compileSpec(candidate),
      ).execute('');
      expect(result.value, '');
      expect(result.cursorCodeUnit, 0);
    }
  });
  test('slice operands run once and preserve independent source copies', () {
    _check(
      '{seen=[];items=[{"n":[1]},{"n":[2]}];out=slice({seen+="S";return(items)},{seen+="B";return(1)},{seen+="W";return(9223372036854775807)});out[0]["n"][0]=9;return([out,items,seen])}',
      [
        [
          {
            'n': [9],
          },
        ],
        [
          {
            'n': [1],
          },
          {
            'n': [2],
          },
        ],
        ['S', 'B', 'W'],
      ],
    );
  });
  test('typed boundary operands run once without moving the cursor', () {
    _check(
      '{seen=[];out=input_slice({seen+="B";return(1)},{seen+="W";return(9223372036854775807)});return([out,seen,cursor_pos()])}',
      [
        'abc',
        ['B', 'W'],
        1,
      ],
      input: 'xabc',
    );
  });
}
