import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Rounds half up, the way the web design does. Dart rounds away from zero.
int roundHalfUp(double v) => (v + 0.5).floor();

/// The number of physical pixels in one logical pixel around [context].
double pixelRatioOf(BuildContext context) =>
    MediaQuery.maybeDevicePixelRatioOf(context) ??
    View.of(context).devicePixelRatio;

/// A line width in whole physical pixels: never zero, never blurred.
int physicalLine(double width, double ratio) {
  if (width <= 0) return 0;
  final w = (width * ratio + 1e-6).floor();
  return w < 1 ? 1 : w;
}

/// Where a render object sits on the grid of physical pixels.
///
/// Like the browser, edges go to a whole logical pixel first and from there to
/// a whole physical one, so a layout looks the same at every scale. Scrolling
/// is kept apart and moves by physical pixels. A scale or a rotation starts a
/// new grid, so art inside it is drawn square and then transformed as a whole.
@immutable
class PixelGrid {
  const PixelGrid._(
    this.ratio,
    this._position,
    this._local,
    this._base, {
    required this.scaled,
  });

  /// Finds the grid position of [box]. Call it while painting.
  factory PixelGrid.of(RenderBox box, double ratio) {
    var position = Offset.zero;
    var step = Offset.zero;
    Offset? local;
    var baseX = 0, baseY = 0;
    var scaled = false;
    void close() {
      if (local == null) {
        local = step;
      } else {
        baseX += roundHalfUp(roundHalfUp(step.dx) * ratio);
        baseY += roundHalfUp(roundHalfUp(step.dy) * ratio);
      }
      step = Offset.zero;
    }

    RenderObject child = box;
    final m = Matrix4.identity();
    for (var parent = child.parent; parent != null; parent = child.parent) {
      if (parent is RenderView) break;
      if (child is RenderPixelRoot && child.active) break;
      m.setIdentity();
      parent.applyPaintTransform(child, m);
      final s = m.storage;
      final moveOnly =
          s[0] == 1 &&
          s[5] == 1 &&
          s[1] == 0 &&
          s[4] == 0 &&
          s[3] == 0 &&
          s[7] == 0 &&
          s[15] == 1;
      if (!moveOnly) {
        scaled = true;
        break;
      }
      final by = Offset(s[12], s[13]);
      position += by;
      if (parent is RenderAbstractViewport || parent is RenderSliver) {
        close();
        baseX += roundHalfUp(by.dx * ratio);
        baseY += roundHalfUp(by.dy * ratio);
      } else {
        step += by;
      }
      child = parent;
    }
    close();
    return PixelGrid._(
      ratio,
      position,
      local!,
      Offset(baseX.toDouble(), baseY.toDouble()),
      scaled: scaled,
    );
  }

  /// Physical pixels per logical pixel.
  final double ratio;

  /// Whether the object is inside a scale or a rotation. Thin lines are then
  /// smoothed, because they would get lost between the pixels of the screen.
  final bool scaled;

  final Offset _position;
  final Offset _local;
  final Offset _base;

  /// The left edge in physical pixels, not rounded.
  double get x => _base.dx + _local.dx * ratio;

  /// The top edge in physical pixels, not rounded.
  double get y => _base.dy + _local.dy * ratio;

  double _snapX(double by) =>
      _base.dx + roundHalfUp(roundHalfUp(_local.dx + by) * ratio);

  double _snapY(double by) =>
      _base.dy + roundHalfUp(roundHalfUp(_local.dy + by) * ratio);

  /// A distance from the top edge, on a whole physical pixel.
  double snapY(double by) => _snapY(by);

  /// A part of the object, given in logical pixels, on whole physical pixels.
  Rect part(Rect r) => Rect.fromLTRB(
    _snapX(r.left),
    _snapY(r.top),
    _snapX(r.right),
    _snapY(r.bottom),
  );

  /// The box of an object of this [size], on whole physical pixels.
  Rect snap(Size size) => Rect.fromLTRB(
    _snapX(0),
    _snapY(0),
    _snapX(size.width),
    _snapY(size.height),
  );

  /// Runs [paint] with the canvas set so that one unit is one physical pixel.
  ///
  /// [offset] is the offset the render object was asked to paint at.
  void paint(Canvas canvas, Offset offset, void Function(Canvas) paint) {
    canvas
      ..save()
      ..translate(offset.dx - _position.dx, offset.dy - _position.dy)
      ..scale(1 / ratio);
    paint(canvas);
    canvas.restore();
  }

  /// Moves a physical rectangle into the coordinates [offset] is in.
  Rect toLocal(Rect physical, Offset offset) => Rect.fromLTRB(
    physical.left / ratio + offset.dx - _position.dx,
    physical.top / ratio + offset.dy - _position.dy,
    physical.right / ratio + offset.dx - _position.dx,
    physical.bottom / ratio + offset.dy - _position.dy,
  );
}

/// Starts a new grid at its own corner while [active], and can be turned into
/// a picture.
class PixelRoot extends SingleChildRenderObjectWidget {
  /// Wraps [child].
  const PixelRoot({required this.active, super.child, super.key});

  /// Whether the grid starts here.
  final bool active;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderPixelRoot(active);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as RenderPixelRoot).active = active;
}

/// The render object of a [PixelRoot].
class RenderPixelRoot extends RenderRepaintBoundary {
  /// Starts a grid when [_active].
  RenderPixelRoot(this._active);

  bool _active;

  /// Whether the grid starts here.
  bool get active => _active;

  set active(bool value) {
    if (value == _active) return;
    _active = value;
    markNeedsPaint();
  }
}
