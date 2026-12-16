import 'package:flutter/widgets.dart';

import '../data/coverage.g.dart';

/// The three faces, and the phone's own font for letters none of them has.
enum WbTypeface {
  /// ChiKareGo2: the machine talking. Buttons, titles, act names, numbers.
  pixel('ChiKareGo2', 0.75, 0.1875),

  /// Departure Mono: facts. Venues, dates, labels, small print.
  label('Departure Mono', 1, 150 / 550),

  /// Redaction 50: the person talking. Names, typed answers, notes.
  serif('Redaction 50', 0.9, 0.3),

  /// The phone's own font.
  system(null, 0.95, 0.25);

  const WbTypeface(this._family, this.ascent, this.descent);

  final String? _family;

  /// The height above the baseline, as a share of the font size.
  final double ascent;

  /// The depth below the baseline, as a share of the font size.
  final double descent;

  /// The family name to use in a [TextStyle], or null for the phone's font.
  String? get family => _family == null ? null : 'packages/wristband/$_family';

  /// The face to set the whole of [text] in, when this face was asked for.
  ///
  /// ChiKareGo2 covers Western European letters only. One letter it lacks
  /// moves the whole text to Departure Mono, and one letter that lacks moves
  /// it to the phone's own font, so faces never mix inside a word. Signs such
  /// as an ellipsis are not letters and may come from the next face.
  WbTypeface faceFor(String text) {
    switch (this) {
      case WbTypeface.pixel:
        if (_hasLetters(pixelCoverage, text)) return this;
        return WbTypeface.label.faceFor(text);
      case WbTypeface.label:
        return _hasLetters(labelCoverage, text) ? this : WbTypeface.system;
      case WbTypeface.serif:
        return _hasLetters(serifCoverage, text) ? this : WbTypeface.system;
      case WbTypeface.system:
        return this;
    }
  }
}

final RegExp _letter = RegExp(r'[\p{L}\p{M}\p{N}]', unicode: true);

bool _hasLetters(List<int> coverage, String text) {
  for (final rune in text.runes) {
    if (rune < 0x7F || _covers(coverage, rune)) continue;
    if (_letter.hasMatch(String.fromCharCode(rune))) return false;
  }
  return true;
}

bool _covers(List<int> coverage, int rune) {
  var low = 0, high = coverage.length ~/ 2 - 1;
  while (low <= high) {
    final mid = (low + high) ~/ 2;
    if (rune < coverage[mid * 2]) {
      high = mid - 1;
    } else if (rune > coverage[mid * 2 + 1]) {
      low = mid + 1;
    } else {
      return true;
    }
  }
  return false;
}

/// A face, a size and a line height. The fonts are drawn on grids, so use the
/// named styles and nothing between them.
@immutable
class WbType {
  /// A type style. Prefer the named ones.
  const WbType(this.face, this.size, this.lineHeight);

  /// One big number on a screen.
  static const WbType pixel48 = WbType(WbTypeface.pixel, 48, 48);

  /// The act on a large band and on its show page.
  static const WbType pixel32 = WbType(WbTypeface.pixel, 32, 32);

  /// Buttons, title bars, row titles and small bands.
  static const WbType pixel16 = WbType(WbTypeface.pixel, 16, 20);

  /// Row subtitles, field labels, chips and hints.
  static const WbType label14 = WbType(WbTypeface.label, 14, 18);

  /// Venue and date on a band, tab labels and small print.
  static const WbType label11 = WbType(WbTypeface.label, 11, 16);

  /// The wordmark, the name on a pass and the line on a share card.
  static const WbType wordmark = WbType(WbTypeface.serif, 40, 40);

  /// What a person wrote about a night.
  static const WbType note = WbType(WbTypeface.serif, 20, 28);

  /// The title of a screen.
  static const WbType title = WbType(WbTypeface.serif, 20, 24);

  /// What a person typed into a form line.
  static const WbType value = WbType(WbTypeface.serif, 20, 24);

  /// The face.
  final WbTypeface face;

  /// The font size in logical pixels.
  final double size;

  /// The height of one line in logical pixels.
  final double lineHeight;

  /// The same face and size on lines that are [lineHeight] high.
  WbType withLineHeight(double lineHeight) => WbType(face, size, lineHeight);

  /// A Flutter text style, for use with [Text] or an editor.
  ///
  /// With a [size], the style has that size and no line height.
  TextStyle textStyle(Color color, {WbTypeface? face, double? size}) {
    final f = face ?? this.face;
    return TextStyle(
      fontFamily: f.family,
      fontFamilyFallback: [
        if (f == WbTypeface.pixel || f == WbTypeface.serif)
          WbTypeface.label.family!,
      ],
      fontSize: size ?? this.size,
      height: size == null ? lineHeight / this.size : null,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      wordSpacing: 0,
      color: color,
      decoration: TextDecoration.none,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WbType &&
      other.face == face &&
      other.size == size &&
      other.lineHeight == lineHeight;

  @override
  int get hashCode => Object.hash(face, size, lineHeight);
}
