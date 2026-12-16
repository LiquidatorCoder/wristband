import 'package:flutter/widgets.dart';

import 'pixel_grid.dart';

/// A scroll controller that always rests on whole physical pixels.
///
/// Flutter moves a scrolled page as one picture. At a fraction of a pixel that
/// blurs every edge and dot in it, so use this for pages in this design.
class WbScrollController extends ScrollController {
  /// Scrolls in whole physical pixels.
  WbScrollController({super.initialScrollOffset, super.keepScrollOffset});

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SnappedPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
  );
}

class _SnappedPosition extends ScrollPositionWithSingleContext {
  _SnappedPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
  });

  /// What slow drags have moved but not shown yet.
  double _rest = 0;

  double _round(double v) {
    final ratio = context.devicePixelRatio;
    return roundHalfUp(v * ratio) / ratio;
  }

  @override
  double setPixels(double newPixels) => super.setPixels(_round(newPixels));

  @override
  void applyUserOffset(double delta) {
    final before = pixels;
    super.applyUserOffset(delta + _rest);
    _rest = (delta + _rest + pixels - before).clamp(-1.0, 1.0);
  }

  @override
  void beginActivity(ScrollActivity? newActivity) {
    _rest = 0;
    super.beginActivity(newActivity);
  }
}
