import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';
import 'cells.dart';
import 'pixel_grid.dart';

/// One side of a [WbBox].
@immutable
class WbLine {
  /// A line of [color].
  const WbLine(this.color, {this.width = 1, this.dashed = false});

  /// The colour.
  final Color color;

  /// The width in logical pixels.
  final double width;

  /// Dashes instead of a whole line.
  final bool dashed;

  @override
  bool operator ==(Object other) =>
      other is WbLine &&
      other.color == color &&
      other.width == width &&
      other.dashed == dashed;

  @override
  int get hashCode => Object.hash(color, width, dashed);
}

/// The lines around a [WbBox]. They take up room, like padding.
@immutable
class WbLines {
  /// Lines on the given sides.
  const WbLines({this.left, this.top, this.right, this.bottom});

  /// The same line on all four sides.
  const WbLines.all(WbLine line)
    : left = line,
      top = line,
      right = line,
      bottom = line;

  /// The same line above and below.
  const WbLines.horizontal(WbLine line)
    : left = null,
      top = line,
      right = null,
      bottom = line;

  /// A line on the side where reading starts.
  const WbLines.start(WbLine line, TextDirection direction)
    : left = direction == TextDirection.ltr ? line : null,
      top = null,
      right = direction == TextDirection.rtl ? line : null,
      bottom = null;

  /// The left side.
  final WbLine? left;

  /// The top side.
  final WbLine? top;

  /// The right side.
  final WbLine? right;

  /// The bottom side.
  final WbLine? bottom;

  /// Whether all four sides have the same line.
  bool get uniform =>
      left != null && left == top && left == right && left == bottom;

  @override
  bool operator ==(Object other) =>
      other is WbLines &&
      other.left == left &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);
}

/// How a [WbBox] looks.
@immutable
class WbBoxStyle {
  /// A flat box. Everything is optional.
  const WbBoxStyle({
    this.color,
    this.lines = const WbLines(),
    this.radius = BorderRadius.zero,
    this.shadows = const [],
    this.pattern,
    this.clip = false,
    this.focusRing,
    this.focusGap = 2,
  });

  /// The fill.
  final Color? color;

  /// The lines around it.
  final WbLines lines;

  /// The outer corner radii, in logical pixels.
  final BorderRadius radius;

  /// Hard shadows, the topmost first.
  final List<WbShadow> shadows;

  /// A drawing over the fill, inside the lines.
  final PixelArt? pattern;

  /// Whether the content is cut off at the inner corners.
  final bool clip;

  /// The colour of the keyboard focus ring, when it shows.
  final Color? focusRing;

  /// The space between the box and the focus ring. Negative goes inside.
  final double focusGap;

  @override
  bool operator ==(Object other) =>
      other is WbBoxStyle &&
      other.color == color &&
      other.lines == lines &&
      other.radius == radius &&
      listEquals(other.shadows, shadows) &&
      other.pattern == pattern &&
      other.clip == clip &&
      other.focusRing == focusRing &&
      other.focusGap == focusGap;

  @override
  int get hashCode => Object.hash(
    color,
    lines,
    radius,
    Object.hashAll(shadows),
    pattern,
    clip,
    focusRing,
    focusGap,
  );
}

/// A box with hard edges that always sit on whole physical pixels.
///
/// This is what every object in the design is made of. Use it for your own
/// objects so they match, also on phones with a scale factor such as 2.625.
class WbBox extends SingleChildRenderObjectWidget {
  /// Draws [style] around [child].
  const WbBox({
    this.style = const WbBoxStyle(),
    this.padding = EdgeInsets.zero,
    super.child,
    super.key,
  });

  /// How it looks.
  final WbBoxStyle style;

  /// Space between the lines and [child].
  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderWbBox(style, padding, pixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as RenderWbBox).update(
        style,
        padding,
        pixelRatioOf(context),
      );
}

/// Draws a [WbBox].
class RenderWbBox extends RenderShiftedBox {
  /// Draws [_style].
  RenderWbBox(this._style, this._padding, this._ratio) : super(null);

  WbBoxStyle _style;
  EdgeInsets _padding;
  double _ratio;

  /// Changes how it looks.
  void update(WbBoxStyle style, EdgeInsets padding, double ratio) {
    if (style == _style && padding == _padding && ratio == _ratio) return;
    final before = _insets;
    _style = style;
    _padding = padding;
    _ratio = ratio;
    if (_insets != before) markNeedsLayout();
    markNeedsPaint();
  }

  EdgeInsets get _physicalLines => EdgeInsets.fromLTRB(
    physicalLine(_style.lines.left?.width ?? 0, _ratio).toDouble(),
    physicalLine(_style.lines.top?.width ?? 0, _ratio).toDouble(),
    physicalLine(_style.lines.right?.width ?? 0, _ratio).toDouble(),
    physicalLine(_style.lines.bottom?.width ?? 0, _ratio).toDouble(),
  );

  EdgeInsets get _insets => _padding + _physicalLines / _ratio;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _insets.horizontal +
      (child?.getMinIntrinsicWidth(math.max(0, height - _insets.vertical)) ??
          0);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _insets.horizontal +
      (child?.getMaxIntrinsicWidth(math.max(0, height - _insets.vertical)) ??
          0);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _insets.vertical +
      (child?.getMinIntrinsicHeight(math.max(0, width - _insets.horizontal)) ??
          0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _insets.vertical +
      (child?.getMaxIntrinsicHeight(math.max(0, width - _insets.horizontal)) ??
          0);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _insets.inflateSize(
      child?.getDryLayout(constraints.deflate(_insets)) ?? Size.zero,
    ),
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final b = child?.getDryBaseline(constraints.deflate(_insets), baseline);
    return b == null ? null : b + _insets.top;
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.constrain(_insets.collapsedSize);
      return;
    }
    c.layout(constraints.deflate(_insets), parentUsesSize: true);
    (c.parentData! as BoxParentData).offset = _insets.topLeft;
    size = constraints.constrain(_insets.inflateSize(c.size));
  }

  @override
  bool hitTestSelf(Offset position) => _style.color != null;

  RRect _rrect(Rect r, double by) {
    // Corners grow with the box and never become smaller than a square one.
    Radius at(Radius v) {
      if (v.x == 0) return Radius.zero;
      return Radius.circular(math.max(0, v.x * _ratio + by));
    }

    final q = _style.radius;
    return RRect.fromRectAndCorners(
      r.inflate(by),
      topLeft: at(q.topLeft),
      topRight: at(q.topRight),
      bottomLeft: at(q.bottomLeft),
      bottomRight: at(q.bottomRight),
    ).scaleRadii();
  }

  RRect _inner(Rect r, EdgeInsets w) {
    Radius at(Radius v, double x, double y) => v.x == 0
        ? Radius.zero
        : Radius.elliptical(
            math.max(0, v.x * _ratio - x),
            math.max(0, v.y * _ratio - y),
          );
    final q = _style.radius;
    return RRect.fromRectAndCorners(
      w.deflateRect(r),
      topLeft: at(q.topLeft, w.left, w.top),
      topRight: at(q.topRight, w.right, w.top),
      bottomLeft: at(q.bottomLeft, w.left, w.bottom),
      bottomRight: at(q.bottomRight, w.right, w.bottom),
    ).scaleRadii();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final grid = PixelGrid.of(this, _ratio);
    final box = grid.snap(size);
    final lines = _physicalLines;
    grid.paint(
      context.canvas,
      offset,
      (c) => _paintBox(c, box, lines, grid.scaled),
    );
    final child = this.child;
    if (child != null) {
      final at = offset + (child.parentData! as BoxParentData).offset;
      if (_style.clip) {
        final inner = _inner(box, lines);
        final local = grid.toLocal(inner.outerRect, offset);
        Radius scale(Radius r) => r / _ratio;
        final clip = RRect.fromRectAndCorners(
          local.shift(-offset),
          topLeft: scale(inner.tlRadius),
          topRight: scale(inner.trRadius),
          bottomLeft: scale(inner.blRadius),
          bottomRight: scale(inner.brRadius),
        );
        layer = context.pushClipRRect(
          needsCompositing,
          offset,
          clip.outerRect,
          clip,
          (context, offset) => context.paintChild(
            child,
            offset + (child.parentData! as BoxParentData).offset,
          ),
          oldLayer: layer as ClipRRectLayer?,
        );
      } else {
        layer = null;
        context.paintChild(child, at);
      }
    }
    final ring = _style.focusRing;
    if (ring != null) {
      grid.paint(context.canvas, offset, (c) {
        final gap = roundHalfUp(_style.focusGap * _ratio).toDouble();
        final w = physicalLine(2, _ratio);
        c.drawDRRect(
          _rrect(box, gap + w),
          _rrect(box, gap),
          Paint()..color = ring,
        );
      });
    }
  }

  void _paintBox(Canvas c, Rect box, EdgeInsets w, bool scaled) {
    if (box.isEmpty) return;
    final s = _style;
    final round = s.radius != BorderRadius.zero || scaled;
    final outer = _rrect(box, 0);
    final inner = _inner(box, w);
    double move(double v) => roundHalfUp(v * _ratio).toDouble();

    final opaque = s.color != null && s.color!.a == 1;
    for (final shadow in s.shadows.reversed) {
      if (shadow.inset) continue;
      final to = Offset(move(shadow.dx), move(shadow.dy));
      c.save();
      // The fill covers the middle, so the cut can stay clear of its edge.
      final hole = opaque ? _rrect(box, -1) : outer;
      c.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(outer.outerRect.inflate(to.distance + 2))
          ..addRRect(hole),
        doAntiAlias: round,
      );
      c.drawRRect(
        outer.shift(to),
        Paint()
          ..color = shadow.color
          ..isAntiAlias = round,
      );
      c.restore();
    }

    final solid = s.lines.uniform && !s.lines.left!.dashed;
    if (s.color != null) {
      final paint = Paint()
        ..color = s.color!
        ..isAntiAlias = round;
      if (round) {
        // Under a solid line the fill stops halfway, so that it does not show
        // at the outside of the corners.
        final under = solid && s.lines.left!.color.a == 1;
        c.drawRRect(under ? _inner(box, w / 2) : outer, paint);
      } else {
        c.drawRect(box, paint);
      }
    }

    if (s.pattern != null) {
      // The pattern starts inside the lines but shows between dashes.
      final b = inner.outerRect;
      final area = Rect.fromLTRB(
        b.left,
        b.top,
        s.lines.right?.dashed ?? false ? box.right : b.right,
        s.lines.bottom?.dashed ?? false ? box.bottom : b.bottom,
      );
      final batch = RectBatch();
      s.pattern!.addTo(batch, area, _ratio);
      c.save();
      if (round) c.clipRRect(inner);
      c.clipRect(area, doAntiAlias: false);
      batch.draw(c, smooth: scaled);
      c.restore();
    }

    for (final shadow in s.shadows.reversed) {
      if (!shadow.inset) continue;
      final to = Offset(move(shadow.dx), move(shadow.dy));
      final paint = Paint()
        ..color = shadow.color
        ..isAntiAlias = round;
      c.save();
      if (round) {
        c.clipRRect(inner);
      } else {
        c.clipRect(inner.outerRect, doAntiAlias: false);
      }
      c.drawDRRect(
        RRect.fromRectAndRadius(
          inner.outerRect.inflate(to.distance + 2),
          Radius.zero,
        ),
        inner.shift(to),
        paint,
      );
      c.restore();
    }

    _paintLines(c, box, w, outer, inner, scaled);
  }

  void _paintLines(
    Canvas c,
    Rect b,
    EdgeInsets w,
    RRect outer,
    RRect inner,
    bool scaled,
  ) {
    final lines = _style.lines;
    final round = _style.radius != BorderRadius.zero;
    if (lines.uniform && !lines.left!.dashed) {
      c.drawDRRect(
        outer,
        inner,
        Paint()
          ..color = lines.left!.color
          ..isAntiAlias = round || scaled,
      );
      return;
    }
    if (lines.uniform && round) {
      _paintRoundDashes(c, lines.left!, w.left, outer, inner);
      return;
    }
    void side(WbLine? line, Rect r, bool across) {
      if (line == null) return;
      paintLine(c, r, line, across: across, smooth: scaled);
    }

    side(lines.top, Rect.fromLTWH(b.left, b.top, b.width, w.top), true);
    side(
      lines.right,
      Rect.fromLTWH(b.right - w.right, b.top, w.right, b.height),
      false,
    );
    side(
      lines.bottom,
      Rect.fromLTWH(b.left, b.bottom - w.bottom, b.width, w.bottom),
      true,
    );
    side(lines.left, Rect.fromLTWH(b.left, b.top, w.left, b.height), false);
  }

  void _paintRoundDashes(
    Canvas c,
    WbLine line,
    double width,
    RRect outer,
    RRect inner,
  ) {
    // The dashes run along the outside edge, from the top left corner, and
    // the half that falls outside the line is cut off.
    final r = outer.outerRect;
    final path = Path()
      ..moveTo(r.left + outer.tlRadiusX, r.top)
      ..lineTo(r.right - outer.trRadiusX, r.top)
      ..arcToPoint(
        Offset(r.right, r.top + outer.trRadiusY),
        radius: outer.trRadius,
      )
      ..lineTo(r.right, r.bottom - outer.brRadiusY)
      ..arcToPoint(
        Offset(r.right - outer.brRadiusX, r.bottom),
        radius: outer.brRadius,
      )
      ..lineTo(r.left + outer.blRadiusX, r.bottom)
      ..arcToPoint(
        Offset(r.left, r.bottom - outer.blRadiusY),
        radius: outer.blRadius,
      )
      ..lineTo(r.left, r.top + outer.tlRadiusY)
      ..arcToPoint(
        Offset(r.left + outer.tlRadiusX, r.top),
        radius: outer.tlRadius,
      )
      ..close();
    final metric = path.computeMetrics().first;
    // The gap is fitted so that the last one ends where the first dash starts.
    // The browser measures the edge in whole line widths, a little short.
    final dash = width * 3;
    final corners =
        outer.tlRadiusX + outer.trRadiusX + outer.blRadiusX + outer.brRadiusX;
    final around = 2 * (r.width + r.height) - (2 - math.pi / 2) * corners;
    final length = (around / width - 0.85).floorToDouble() * width;
    final fewer = (length / (width * 5)).floor();
    double gapFor(int n) => (length - n * dash) / n;
    final few = gapFor(fewer), many = gapFor(fewer + 1);
    final gap = many <= 0 || (few - width * 2).abs() < (many - width * 2).abs()
        ? few
        : many;
    final dashes = Path();
    for (var at = 0.0; at < metric.length; at += dash + gap) {
      dashes.addPath(metric.extractPath(at, at + dash), Offset.zero);
    }
    c
      ..save()
      ..clipRRect(outer)
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(outer.outerRect.inflate(1))
          ..addRRect(inner),
      )
      ..drawPath(
        dashes,
        Paint()
          ..color = line.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 2.2,
      )
      ..restore();
  }
}

/// The dash and the gap that fill a straight [length] evenly, for a line
/// [width] thick. All in physical pixels. These are the browser's proportions.
(double, double) dashesFor(double length, double width) {
  final dash = width * 3, gap = width * 2;
  if (length <= dash * 2) return (length, 0);
  final two = 2 * dash + gap;
  if (length <= two) return (dash * length / two, gap * length / two);
  final few = ((length + gap) / (dash + gap)).floorToDouble();
  final fewGap = (length - few * dash) / (few - 1);
  final manyGap = (length - (few + 1) * dash) / few;
  return manyGap <= 0 || (fewGap - gap).abs() < (manyGap - gap).abs()
      ? (dash, fewGap)
      : (dash, manyGap);
}

/// Fills [r] with [line]. [across] is true for a horizontal line.
/// Everything is in physical pixels.
void paintLine(
  Canvas c,
  Rect r,
  WbLine line, {
  required bool across,
  bool smooth = false,
}) {
  if (r.isEmpty) return;
  final paint = Paint()..color = line.color;
  if (!line.dashed) {
    c.drawRect(r, paint..isAntiAlias = smooth);
    return;
  }
  final length = across ? r.width : r.height;
  final (dash, gap) = dashesFor(length, across ? r.height : r.width);
  for (var at = 0.0; at < length; at += dash + gap) {
    final end = math.min(at + dash, length);
    c.drawRect(
      across
          ? Rect.fromLTRB(r.left + at, r.top, r.left + end, r.bottom)
          : Rect.fromLTRB(r.left, r.top + at, r.right, r.top + end),
      paint,
    );
  }
}
