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

  /// The nearest whole pixel. An end can lie between two pixels; then the one
  /// inside counts, because past the end a scroll would never come to rest.
  double _round(double v) {
    final ratio = context.devicePixelRatio;
    final snapped = roundHalfUp(v * ratio) / ratio;
    if (!hasContentDimensions) return snapped;
    final half = 0.5 / ratio;
    if (snapped > maxScrollExtent && v < maxScrollExtent + half) {
      final inside = (maxScrollExtent * ratio + 1e-6).floorToDouble() / ratio;
      return inside < minScrollExtent ? minScrollExtent : inside;
    }
    if (snapped < minScrollExtent && v > minScrollExtent - half) {
      final inside = (minScrollExtent * ratio - 1e-6).ceilToDouble() / ratio;
      return inside > maxScrollExtent ? maxScrollExtent : inside;
    }
    return snapped;
  }

  @override
  double setPixels(double newPixels) => super.setPixels(_round(newPixels));

  @override
  void jumpTo(double value) => super.jumpTo(_round(value));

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

/// A scroll view that rests on whole pixels and keeps its own controller.
class SnappedScrollView extends StatefulWidget {
  /// Scrolls [child] when it does not fit.
  const SnappedScrollView({required this.child, super.key});

  /// What scrolls.
  final Widget child;

  @override
  State<SnappedScrollView> createState() => _SnappedScrollViewState();
}

class _SnappedScrollViewState extends State<SnappedScrollView> {
  final WbScrollController _scroll = WbScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SingleChildScrollView(controller: _scroll, child: widget.child);
}
