import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/type.dart';
import 'pixel_grid.dart';
import 'text.dart';

/// A short code printed sideways, reading from bottom to top, in the middle of
/// the space it is given.
class SidewaysText extends LeafRenderObjectWidget {
  /// Prints [text] in [type].
  const SidewaysText(
    this.text, {
    required this.type,
    required this.color,
    super.key,
  });

  /// The code.
  final String text;

  /// The face and size. The phone's text size does not apply.
  final WbType type;

  /// The ink.
  final Color color;

  TextSetter _setter(BuildContext context) => TextSetter(
    text: text,
    type: type,
    color: color,
    ratio: pixelRatioOf(context),
    scaler: TextScaler.noScaling,
    direction: TextDirection.ltr,
    locale: null,
  );

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSideways(_setter(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSideways).setter = _setter(context);
}

class _RenderSideways extends RenderBox {
  _RenderSideways(this._setter);

  TextSetter _setter;

  set setter(TextSetter value) {
    if (value.sameShape(_setter) && value.color == _setter.color) return;
    _setter.dispose();
    _setter = value;
    markNeedsLayout();
    markNeedsPaint();
  }

  @override
  void dispose() {
    _setter.dispose();
    super.dispose();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _setter.lineHeight;

  @override
  double computeMaxIntrinsicWidth(double height) => _setter.lineHeight;

  @override
  double computeMinIntrinsicHeight(double width) => _setter.maxWidth;

  @override
  double computeMaxIntrinsicHeight(double width) => _setter.maxWidth;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size(_setter.lineHeight, _setter.maxWidth));

  @override
  void performLayout() => size = computeDryLayout(constraints);

  @override
  void paint(PaintingContext context, Offset offset) {
    final grid = PixelGrid.of(this, _setter.ratio);
    final r = _setter.ratio;
    final line = _setter.lay(double.infinity);
    final up = roundHalfUp(_setter.fontSize * _setter.face.ascent);
    final down = roundHalfUp(_setter.fontSize * _setter.face.descent);
    final base = grid.x + (size.width + up - down) * r / 2;
    final foot = grid.y + (size.height + line.width) * r / 2;
    grid.paint(context.canvas, offset, (c) {
      c
        ..translate(base, foot)
        ..rotate(-math.pi / 2);
      _setter.paintAt(c);
    });
  }
}
