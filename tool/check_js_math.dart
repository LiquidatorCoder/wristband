// Checks the seeded numbers after compiling to JavaScript, where a Dart
// integer is a double:
//
//   dart compile js tool/check_js_math.dart -o build/check_js_math.js
//   node build/check_js_math.js

import 'package:wristband/src/foundation/js_math.dart';

import '../test/js_math_known.dart';

void main() {
  if (!identical(1, 1.0)) throw StateError('Run this as JavaScript.');
  for (final (a, b, product) in knownProducts) {
    _same(imul32(a, b), product);
  }
  for (final MapEntry(key: text, value: (seed, numbers)) in knownText.entries) {
    _same(seedOf(text), seed);
    final next = seededRandom(seed);
    for (final n in numbers) {
      _same(next(), n);
    }
  }
  final next = seededRandom(0xDEADBEEF);
  var last = 0.0;
  for (var i = 0; i < 10000; i++) {
    last = next();
  }
  _same(last, knownTenThousandth);
  // ignore: avoid_print
  print('The seeded numbers are the same in JavaScript.');
}

void _same(num got, num want) {
  if (got != want) throw StateError('Expected $want, got $got.');
}
