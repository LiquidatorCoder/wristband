import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../data/icons.g.dart';
import '../data/sprites.g.dart';
import '../theme/tokens.dart';
import 'cells.dart';
import 'js_math.dart';
import 'pixel_grid.dart';

/// A checkerboard of 2px squares, starting in the top left corner.
class CheckerArt extends PixelArt {
  /// Squares of [color] on nothing.
  const CheckerArt(this.color, {this.inner, this.edges});

  /// The ink.
  final Color color;

  /// The ink of the squares between, if any.
  final Color? inner;

  /// When set, only this many logical pixels at the left and the right edge
  /// are drawn.
  final double? edges;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final cell = math.max(1, roundHalfUp(2 * ratio));
    final l = box.left.round(), t = box.top.round();
    final w = box.width.round(), h = box.height.round();
    final edge = edges == null ? null : roundHalfUp(edges! * ratio);
    final spans = edge == null ? [(0, w)] : [(0, edge), (w - edge, w)];
    for (var y = 0, row = 0; y < h; y += cell, row++) {
      final bottom = math.min(h, y + cell);
      for (final (from, to) in spans) {
        if (inner != null) {
          batch.add(l + from, t + y, l + to, t + bottom, inner!);
        }
        for (var col = from ~/ cell; col * cell < to; col++) {
          // The first square of the first row is empty.
          if ((col + row).isEven) continue;
          batch.add(
            l + math.max(from, col * cell),
            t + y,
            l + math.min(to, (col + 1) * cell),
            t + bottom,
            color,
          );
        }
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CheckerArt &&
      other.color == color &&
      other.inner == inner &&
      other.edges == edges;

  @override
  int get hashCode => Object.hash(color, inner, edges);
}

/// Lines 1px high, every 3px.
class GrooveArt extends PixelArt {
  /// Lines of [color].
  const GrooveArt(this.color);

  /// The ink.
  final Color color;

  @override
  bool get thin => true;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final line = physicalLine(1, ratio),
        step = math.max(2, roundHalfUp(3 * ratio));
    for (var y = box.top.round(); y < box.bottom; y += step) {
      batch.add(
        box.left.round(),
        y,
        box.right.round(),
        math.min(box.bottom.round(), y + line),
        color,
      );
    }
  }

  @override
  bool operator ==(Object other) => other is GrooveArt && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

/// Dots that repeat, each pixel decided by its distance from the middle of its
/// tile.
class DotsArt extends PixelArt {
  /// [colorAt] gets the distance in logical pixels.
  const DotsArt({
    required this.tile,
    required this.colorAt,
    required this.keys,
    this.across = true,
    this.centred = false,
  });

  /// The size of one tile, in logical pixels.
  final Size tile;

  /// The colour at a distance from the middle, or null for nothing.
  final Color? Function(double distance) colorAt;

  /// What [colorAt] depends on, for comparing two drawings.
  final List<Object> keys;

  /// Whether tiles repeat to the right as well as down.
  final bool across;

  /// Whether the tiles start from the vertical middle.
  final bool centred;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final tw = roundHalfUp(tile.width * ratio);
    final th = roundHalfUp(tile.height * ratio);
    final w = box.width.round(), h = box.height.round();
    final l = box.left.round(), t = box.top.round();
    final start = centred ? roundHalfUp((h - th) / 2) % th : 0;
    // One tile as runs, then copies of it.
    final runs = <(int, int, int, Color)>[];
    for (var y = 0; y < th; y++) {
      Color? at(int x) {
        final dx = x + 0.5 - tw / 2, dy = y + 0.5 - th / 2;
        return colorAt(math.sqrt(dx * dx + dy * dy) / ratio);
      }

      for (var x = 0; x < tw;) {
        final color = at(x);
        var end = x + 1;
        while (end < tw && at(end) == color) {
          end++;
        }
        if (color != null) runs.add((x, end, y, color));
        x = end;
      }
    }
    for (var ty = start == 0 ? 0 : start - th; ty < h; ty += th) {
      for (var tx = 0; tx < w && (across || tx == 0); tx += tw) {
        for (final (x0, x1, y, color) in runs) {
          final yy = ty + y;
          if (yy < 0 || yy >= h || tx + x0 >= w) continue;
          batch.add(
            l + tx + x0,
            t + yy,
            l + math.min(w, tx + x1),
            t + yy + 1,
            color,
          );
        }
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is DotsArt &&
      other.tile == tile &&
      other.across == across &&
      other.centred == centred &&
      listEquals(other.keys, keys);

  @override
  int get hashCode => Object.hash(tile, across, centred, Object.hashAll(keys));
}

/// The punched holes at the end of a band.
DotsArt holesArt(Color hole, Color rim) => DotsArt(
  tile: const Size(24, 16),
  across: false,
  centred: true,
  keys: ['holes', hole, rim],
  colorAt: (d) => d < 3
      ? hole
      : d < 4
      ? rim
      : null,
);

/// The dots of a speaker.
DotsArt grilleArt(Color ink) => DotsArt(
  tile: const Size(6, 6),
  keys: ['grille', ink],
  colorAt: (d) {
    if (d <= 1.2) return ink;
    if (d >= 1.6) return null;
    final a = (ink.a * (1.6 - d) / 0.4 * 255).round();
    return a == 0 ? null : ink.withAlpha(a);
  },
);

/// A one-colour icon on a 24 by 24 grid.
class IconArt extends PixelArt {
  /// The icon called [name].
  const IconArt(this.name, this.color);

  /// A key of [iconRows].
  final String name;

  /// The ink.
  final Color color;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final rows = iconRows[name]!;
    addCells(
      batch,
      columns: 24,
      rows: 24,
      x: box.left.round(),
      y: box.top.round(),
      width: box.width.round(),
      height: box.height.round(),
      late: true,
      colorAt: (c, r) => rows[r] & (1 << (23 - c)) != 0 ? color : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is IconArt && other.name == name && other.color == color;

  @override
  int get hashCode => Object.hash(name, color);
}

/// A coloured object on a 16 by 16 grid.
class SpriteArt extends PixelArt {
  /// The object called [name].
  const SpriteArt(this.name);

  /// A key of [spriteRows].
  final String name;

  static final Map<String, Color> _inks = {
    for (final e in spritePalette.entries) e.key: Color(e.value),
  };

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final rows = spriteRows[name]!;
    addCells(
      batch,
      columns: 16,
      rows: 16,
      x: box.left.round(),
      y: box.top.round(),
      width: box.width.round(),
      height: box.height.round(),
      colorAt: (c, r) => _inks[rows[r][c]],
    );
  }

  @override
  bool operator ==(Object other) => other is SpriteArt && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

/// The dashed rules under each line of a note.
class RulesArt extends PixelArt {
  /// Rules of [color], one at the foot of every [step] logical pixels.
  const RulesArt(this.color, this.step);

  /// The ink.
  final Color color;

  /// The height of a line.
  final double step;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final line = physicalLine(1, ratio);
    final dash = roundHalfUp(4 * ratio), every = roundHalfUp(6 * ratio);
    final right = box.right.round();
    for (var i = 1; ; i++) {
      final y = box.top.round() + roundHalfUp(i * step * ratio);
      if (y > box.bottom.round()) break;
      for (var x = box.left.round(); x < right; x += every) {
        batch.add(x, y - line, math.min(right, x + dash), y, color);
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is RulesArt && other.color == color && other.step == step;

  @override
  int get hashCode => Object.hash(color, step);
}

/// A mirrored face on a 10 by 10 grid with an empty edge.
class FaceArt extends PixelArt {
  /// The face drawn from [seed].
  const FaceArt(this.seed);

  /// Decides every square.
  final int seed;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final random = seededRandom(seed);
    final on = [
      for (var y = 0; y < 8; y++) [for (var x = 0; x < 4; x++) random() > 0.5],
    ];
    addCells(
      batch,
      columns: 10,
      rows: 10,
      x: box.left.round(),
      y: box.top.round(),
      width: box.width.round(),
      height: box.height.round(),
      colorAt: (c, r) {
        if (c < 1 || c > 8 || r < 1 || r > 8) return null;
        return on[r - 1][c < 5 ? c - 1 : 8 - c] ? WbInk.onBand : null;
      },
    );
  }

  @override
  bool operator ==(Object other) => other is FaceArt && other.seed == seed;

  @override
  int get hashCode => seed;
}

/// The printed strip on a pass: 60 thin columns. It is a pattern, not a code.
class StripArt extends PixelArt {
  /// The strip drawn from [seed] in [color].
  const StripArt(this.seed, this.color);

  /// Decides the bars.
  final int seed;

  /// The ink.
  final Color color;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final random = seededRandom(seed);
    final on = List.filled(60, false);
    for (var x = 0; x < 60;) {
      final w = 1 + (random() * 3).floor();
      for (var i = x; i < x + w && i < 60; i++) {
        on[i] = true;
      }
      x += w + 1 + (random() * 2).floor();
    }
    addCells(
      batch,
      columns: 60,
      rows: 1,
      x: box.left.round(),
      y: box.top.round(),
      width: box.width.round(),
      height: box.height.round(),
      colorAt: (c, _) => on[c] ? color : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StripArt && other.seed == seed && other.color == color;

  @override
  int get hashCode => Object.hash(seed, color);
}
