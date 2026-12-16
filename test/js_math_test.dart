import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/src/foundation/js_math.dart';

import 'js_math_known.dart';

void main() {
  test('imul32 is Math.imul, unsigned', () {
    for (final (a, b, product) in knownProducts) {
      expect(imul32(a, b), product);
    }
  });

  for (final MapEntry(key: text, value: (seed, numbers)) in knownText.entries) {
    final name = text.length > 20 ? '${text.length} letters' : '"$text"';
    test('$name gives the seed and numbers of the web design', () {
      expect(seedOf(text), seed);
      final next = seededRandom(seed);
      expect([for (var i = 0; i < numbers.length; i++) next()], numbers);
    });
  }

  test('the numbers still agree after ten thousand steps', () {
    final next = seededRandom(0xDEADBEEF);
    var last = 0.0;
    for (var i = 0; i < 10000; i++) {
      last = next();
    }
    expect(last, knownTenThousandth);
  });
}
