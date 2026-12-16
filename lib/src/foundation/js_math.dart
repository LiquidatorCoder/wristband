// The web design seeds its drawings with 32-bit JavaScript integers. These
// helpers give the same numbers on phones, where a Dart integer has 64 bits,
// and on the web, where it is a double. Every value stays below 2^53.

/// JavaScript's `Math.imul`, as an unsigned 32-bit number.
int imul32(int a, int b) {
  final al = a & 0xFFFF, ah = (a >>> 16) & 0xFFFF;
  final bl = b & 0xFFFF, bh = (b >>> 16) & 0xFFFF;
  final high = (ah * bl + al * bh) & 0xFFFF;
  return (al * bl + high * 0x10000) & 0xFFFFFFFF;
}

/// A stable 32-bit number for a piece of text (FNV-1a over UTF-16 units).
int seedOf(String text) {
  var n = 2166136261;
  for (final unit in text.codeUnits) {
    n = imul32((n ^ unit) & 0xFFFFFFFF, 16777619);
  }
  return n;
}

/// A small seeded generator. Each call returns a number from 0 up to 1.
double Function() seededRandom(int seed) {
  var n = seed & 0xFFFFFFFF;
  return () {
    n =
        (imul32((n ^ (n >>> 15)) & 0xFFFFFFFF, 2246822519) + 0x6D2B79F5) &
        0xFFFFFFFF;
    return ((n ^ (n >>> 13)) & 0xFFFFFFFF) / 4294967296;
  };
}
