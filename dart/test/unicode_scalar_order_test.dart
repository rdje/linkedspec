import 'package:linkedspec_dart/src/unicode_scalar_order.dart';
import 'package:test/test.dart';

void main() {
  for (final (name, left, right, order) in const [
    ('empty equality', '', '', 0),
    ('scalar equality', '\u{10000}', '\u{10000}', 0),
    ('empty prefix', '', 'a', -1),
    ('ASCII prefix', 'a', 'aa', -1),
    ('BMP order', '\uD7FF', '\uE000', -1),
    ('mixed planes', '\uE000', '\u{10000}', -1),
    ('supplementary order', '\u{10000}', '\u{10001}', -1),
    ('shared prefix', 'p\uE000', 'p\u{10000}', -1),
    ('normalization remains distinct', 'e\u0301', 'é', -1),
  ]) {
    test(name, () {
      expect(compareUnicodeScalarStrings(left, right).sign, order);
      expect(compareUnicodeScalarStrings(right, left).sign, -order);
    });
  }
}
