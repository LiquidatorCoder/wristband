import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'cells.dart';
import 'patterns.dart';
import 'pixel_grid.dart';

/// Fine lines that fill the space beside a title.
class Groove extends StatelessWidget {
  /// Lines in [color], or in the ink around it.
  const Groove({this.color, super.key});

  /// The ink.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? WbInkScope.of(context);
    return PixelArtBox(art: GrooveArt(ink.withValues(alpha: ink.a * 0.45)));
  }
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

abstract class _RenderMany extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  void place(RenderBox child, Offset at) =>
      (child.parentData! as _Slot).offset = at;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// A title with a groove on each side: an object at each end at most, the
/// title in the middle of what is left, and grooves at least 12px wide.
///
/// The children are the leading object, a groove, the title, a groove and the
/// trailing object. An empty end takes no room.
class TitleStrip extends MultiChildRenderObjectWidget {
  /// Lays out [title] between grooves.
  TitleStrip({
    required Widget title,
    required this.gap,
    Widget? leading,
    Widget? trailing,
    Color? groove,
    super.key,
  }) : _leading = leading != null,
       _trailing = trailing != null,
       super(
         children: [
           ?leading,
           SizedBox(height: 13, child: Groove(color: groove)),
           title,
           SizedBox(height: 13, child: Groove(color: groove)),
           ?trailing,
         ],
       );

  /// The space between the parts.
  final double gap;

  final bool _leading;
  final bool _trailing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStrip(gap, _leading, _trailing, rtlOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final r = renderObject as _RenderStrip;
    final rtl = rtlOf(context);
    if (r.gap == gap &&
        r.leading == _leading &&
        r.trailing == _trailing &&
        r.rtl == rtl) {
      return;
    }
    r
      ..gap = gap
      ..leading = _leading
      ..trailing = _trailing
      ..rtl = rtl
      ..markNeedsLayout();
  }
}

class _RenderStrip extends _RenderMany {
  _RenderStrip(this.gap, this.leading, this.trailing, this.rtl);

  double gap;
  bool leading, trailing, rtl;

  static const double _least = 12;

  (RenderBox?, RenderBox, RenderBox, RenderBox, RenderBox?) get _parts {
    final all = getChildrenAsList();
    final i = leading ? 1 : 0;
    return (
      leading ? all[0] : null,
      all[i],
      all[i + 1],
      all[i + 2],
      trailing ? all[i + 3] : null,
    );
  }

  double get _gaps => gap * (2 + (leading ? 1 : 0) + (trailing ? 1 : 0));

  double _width(double Function(RenderBox) of) {
    final (a, _, t, _, b) = _parts;
    return (a == null ? 0 : of(a)) +
        of(t) +
        (b == null ? 0 : of(b)) +
        _gaps +
        2 * _least;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _width((c) => c.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _width((c) => c.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints.tightFor(width: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  Size _run(BoxConstraints constraints, ChildLayouter lay, {bool put = false}) {
    final (a, g1, title, g2, b) = _parts;
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    const loose = BoxConstraints();
    final sa = a == null ? Size.zero : lay(a, loose);
    final sb = b == null ? Size.zero : lay(b, loose);
    final left = width - sa.width - sb.width - _gaps;
    final st = lay(
      title,
      BoxConstraints(maxWidth: math.max(0, left - 2 * _least)),
    );
    final groove = math.max(0.0, (left - st.width) / 2);
    final sg = lay(g1, BoxConstraints.tightFor(width: groove));
    lay(g2, BoxConstraints.tightFor(width: groove));
    final height = constraints.constrainHeight(
      math.max(math.max(sa.height, sb.height), math.max(st.height, sg.height)),
    );
    if (put) {
      void at(RenderBox child, double x, Size s) => place(
        child,
        Offset(rtl ? width - x - s.width : x, (height - s.height) / 2),
      );
      var x = 0.0;
      if (a != null) {
        at(a, 0, sa);
        x = sa.width + gap;
      }
      at(g1, x, sg);
      x += groove + gap;
      at(title, x, st);
      x += st.width + gap;
      at(g2, x, sg);
      x += groove + gap;
      if (b != null) at(b, x, sb);
    }
    return Size(constraints.constrainWidth(width), height);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _run(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() =>
      size = _run(constraints, ChildLayoutHelper.layoutChild, put: true);
}

/// Whether [context] reads from right to left.
bool rtlOf(BuildContext context) =>
    Directionality.maybeOf(context) == TextDirection.rtl;

/// Two things side by side: one as wide as it likes up to half of the room,
/// the other in what is left.
class NaturalAndRest extends MultiChildRenderObjectWidget {
  /// Gives [end] its natural width and [start] the rest, or the other way
  /// around when [naturalStart].
  NaturalAndRest({
    required Widget start,
    required Widget end,
    this.naturalStart = false,
    this.atBottom = false,
    this.gap = 0,
    super.key,
  }) : super(children: [start, end]);

  /// Which of the two is measured first.
  final bool naturalStart;

  /// Lines them up at the bottom instead of the middle.
  final bool atBottom;

  /// The space between them.
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNatural(naturalStart, atBottom, gap, rtlOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderNatural)
        ..naturalStart = naturalStart
        ..atBottom = atBottom
        ..gap = gap
        ..rtl = rtlOf(context)
        ..markNeedsLayout();
}

class _RenderNatural extends _RenderMany {
  _RenderNatural(this.naturalStart, this.atBottom, this.gap, this.rtl);

  bool naturalStart, atBottom, rtl;
  double gap;

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild!.getMinIntrinsicWidth(double.infinity) +
      gap +
      lastChild!.getMinIntrinsicWidth(double.infinity);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(double.infinity) +
      gap +
      lastChild!.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  Size _run(BoxConstraints constraints, ChildLayouter lay, {bool put = false}) {
    final a = firstChild!, b = lastChild!;
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final room = math.max(0.0, width - gap);
    final most = constraints.hasBoundedWidth ? room / 2 : double.infinity;
    final natural = lay(naturalStart ? a : b, BoxConstraints(maxWidth: most));
    final rest = lay(
      naturalStart ? b : a,
      BoxConstraints.tightFor(width: math.max(0, room - natural.width)),
    );
    final (sa, sb) = naturalStart ? (natural, rest) : (rest, natural);
    final size = constraints.constrain(
      Size(width, math.max(sa.height, sb.height)),
    );
    if (put) {
      double down(Size s) => (size.height - s.height) / (atBottom ? 1 : 2);
      final xb = width - sb.width;
      place(a, Offset(rtl ? width - sa.width : 0, down(sa)));
      place(b, Offset(rtl ? 0 : xb, down(sb)));
    }
    return size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _run(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() =>
      size = _run(constraints, ChildLayoutHelper.layoutChild, put: true);
}

/// Children next to each other that share an edge: each one starts [overlap]
/// before the end of the one before. The child at [top] is painted last.
class OverlapFlex extends MultiChildRenderObjectWidget {
  /// Joins [children].
  const OverlapFlex({
    required this.overlap,
    this.direction = Axis.horizontal,
    this.top,
    super.children,
    super.key,
  });

  /// How far neighbours overlap, in logical pixels.
  final double overlap;

  /// Which way they go.
  final Axis direction;

  /// The child painted over the others.
  final int? top;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOverlap(overlap, direction, top);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final r = renderObject as _RenderOverlap;
    if (r.overlap != overlap || r.direction != direction) {
      r
        ..overlap = overlap
        ..direction = direction
        ..markNeedsLayout();
    }
    if (r.top != top) {
      r
        ..top = top
        ..markNeedsPaint();
    }
  }
}

class _RenderOverlap extends _RenderMany {
  _RenderOverlap(this.overlap, this.direction, this.top);

  double overlap;
  Axis direction;
  int? top;

  bool get _across => direction == Axis.horizontal;

  double _sum(double Function(RenderBox) of) {
    var sum = 0.0;
    for (final c in getChildrenAsList()) {
      sum += of(c);
    }
    return math.max(0, sum - overlap * math.max(0, childCount - 1));
  }

  double _most(double Function(RenderBox) of) =>
      getChildrenAsList().fold(0, (m, c) => math.max(m, of(c)));

  @override
  double computeMinIntrinsicWidth(double height) => _across
      ? _sum((c) => c.getMinIntrinsicWidth(height))
      : _most((c) => c.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) => _across
      ? _sum((c) => c.getMaxIntrinsicWidth(height))
      : _most((c) => c.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) => _across
      ? _most((c) => c.getMinIntrinsicHeight(double.infinity))
      : _sum((c) => c.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _across
      ? _most((c) => c.getMaxIntrinsicHeight(double.infinity))
      : _sum((c) => c.getMaxIntrinsicHeight(width));

  Size _run(BoxConstraints constraints, ChildLayouter lay, {bool put = false}) {
    final all = getChildrenAsList();
    var along = 0.0, cross = 0.0;
    if (_across) {
      var widths = [
        for (final c in all) c.getMaxIntrinsicWidth(double.infinity),
      ];
      final shared = overlap * math.max(0, all.length - 1);
      final total = widths.fold(0.0, (a, b) => a + b) - shared;
      if (total > constraints.maxWidth) {
        // Too wide, for example at a large text size: share the room.
        final each = (constraints.maxWidth + shared) / all.length;
        widths = [for (final _ in all) each];
      }
      for (final (i, c) in all.indexed) {
        cross = math.max(cross, c.getMaxIntrinsicHeight(widths[i]));
      }
      for (final (i, c) in all.indexed) {
        lay(c, BoxConstraints.tight(Size(widths[i], cross)));
        if (put) place(c, Offset(along, 0));
        along += widths[i] - overlap;
      }
      return constraints.constrain(
        Size(all.isEmpty ? 0 : along + overlap, cross),
      );
    }
    for (final c in all) {
      final s = lay(c, constraints.copyWith(minHeight: 0, maxHeight: null));
      if (put) place(c, Offset(0, along));
      along += s.height - overlap;
      cross = math.max(cross, s.width);
    }
    return constraints.constrain(
      Size(cross, all.isEmpty ? 0 : along + overlap),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _run(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() =>
      size = _run(constraints, ChildLayoutHelper.layoutChild, put: true);

  @override
  void paint(PaintingContext context, Offset offset) {
    final all = getChildrenAsList();
    void one(RenderBox c) =>
        context.paintChild(c, offset + (c.parentData! as _Slot).offset);
    for (final (i, c) in all.indexed) {
      if (i != top) one(c);
    }
    if (top != null && top! < all.length) one(all[top!]);
  }
}

/// Lets its child stick out by [by] at the left and the right.
class Bleed extends SingleChildRenderObjectWidget {
  /// Makes [child] wider than the space it is in.
  const Bleed({required this.by, super.child, super.key});

  /// How far, in logical pixels.
  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBleed(by);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final r = renderObject as _RenderBleed;
    if (r.by == by) return;
    r
      ..by = by
      ..markNeedsLayout();
  }
}

class _RenderBleed extends RenderShiftedBox {
  _RenderBleed(this.by) : super(null);

  double by;

  BoxConstraints _wide(BoxConstraints c) =>
      c.copyWith(minWidth: c.minWidth + 2 * by, maxWidth: c.maxWidth + 2 * by);

  Size _own(BoxConstraints c, Size s) =>
      c.constrain(Size(math.max(0, s.width - 2 * by), s.height));

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width + 2 * by);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width + 2 * by);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _own(constraints, child!.getDryLayout(_wide(constraints)));

  @override
  void performLayout() {
    child!.layout(_wide(constraints), parentUsesSize: true);
    (child!.parentData! as BoxParentData).offset = Offset(-by, 0);
    size = _own(constraints, child!.size);
  }
}

/// Paints straight onto the pixel grid, for drawings with many parts.
class GridPaint extends LeafRenderObjectWidget {
  /// Draws with [painter].
  const GridPaint({required this.painter, super.key});

  /// The drawing.
  final GridPainter painter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGridPaint(painter, pixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final r = renderObject as _RenderGridPaint;
    final ratio = pixelRatioOf(context);
    if (r.painter == painter && r.ratio == ratio) return;
    r
      ..painter = painter
      ..ratio = ratio
      ..markNeedsLayout()
      ..markNeedsPaint();
  }
}

/// The drawing of a [GridPaint].
@immutable
abstract class GridPainter {
  /// For subclasses.
  const GridPainter();

  /// The height for a [width].
  double heightFor(double width);

  /// Draws in physical pixels. Use [grid] to place each part.
  void paint(Canvas canvas, PixelGrid grid, Size size);
}

class _RenderGridPaint extends RenderBox {
  _RenderGridPaint(this.painter, this.ratio);

  GridPainter painter;
  double ratio;

  @override
  double computeMinIntrinsicHeight(double width) => painter.heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => painter.heightFor(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(constraints.maxWidth, painter.heightFor(constraints.maxWidth)),
  );

  @override
  void performLayout() => size = computeDryLayout(constraints);

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final grid = PixelGrid.of(this, ratio);
    grid.paint(context.canvas, offset, (c) => painter.paint(c, grid, size));
  }
}
