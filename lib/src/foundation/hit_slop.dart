import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets touches just outside a [HitSlop] still reach it.
///
/// In Flutter a parent drops every touch outside its own box, so a small
/// object cannot reach past it alone. The region looks for a nearby object
/// when nothing that wants touches was hit directly.
class HitSlopRegion extends SingleChildRenderObjectWidget {
  /// Watches touches over [child].
  const HitSlopRegion({required super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderHitSlopRegion();
}

/// The render object of a [HitSlopRegion].
class RenderHitSlopRegion extends RenderProxyBox {
  final Set<RenderHitSlop> _targets = {};

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final from = result.path.length;
    final hit = super.hitTest(result, position: position);
    if (!size.contains(position)) return hit;
    if (result.path.skip(from).any((e) => e.target is RenderHitSlop)) {
      return hit;
    }
    RenderHitSlop? best;
    var bestDistance = double.infinity;
    var bestLocal = Offset.zero;
    for (final t in _targets) {
      if (!t.attached || !t.hasSize || t.size.isEmpty) continue;
      final local = MatrixUtils.transformPoint(
        Matrix4.tryInvert(t.getTransformTo(this)) ?? Matrix4.zero(),
        position,
      );
      if (!t.touchRect.contains(local)) continue;
      final inside = Offset(
        local.dx.clamp(0, t.size.width - 0.01),
        local.dy.clamp(0, t.size.height - 0.01),
      );
      final distance = (inside - local).distanceSquared;
      if (distance >= bestDistance) continue;
      // Skip it when something else covers it, such as a sheet.
      final probe = BoxHitTestResult();
      super.hitTest(
        probe,
        position: MatrixUtils.transformPoint(t.getTransformTo(this), inside),
      );
      if (!probe.path.any((e) => identical(e.target, t))) continue;
      best = t;
      bestDistance = distance;
      bestLocal = inside;
    }
    if (best == null) return hit;
    result.addWithRawTransform(
      transform: Matrix4.tryInvert(best.getTransformTo(this)),
      position: position,
      hitTest: (result, _) => best!.hitTest(result, position: bestLocal),
    );
    return true;
  }
}

/// Makes the touch area of [child] at least 44 by 44 inside a
/// [HitSlopRegion], without taking more room in the layout.
class HitSlop extends SingleChildRenderObjectWidget {
  /// Grows the touch area of [child].
  const HitSlop({required super.child, this.merge = false, super.key});

  /// Speaks everything inside as one thing.
  final bool merge;

  /// The smallest touch area, in both directions.
  static const double least = 44;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderHitSlop(merge: merge);
}

/// The render object of a [HitSlop].
class RenderHitSlop extends RenderProxyBox {
  /// Speaks everything inside as one thing when [merge].
  RenderHitSlop({this.merge = false});

  /// Whether everything inside is spoken as one thing.
  final bool merge;

  final List<RenderHitSlopRegion> _regions = [];

  /// The area that takes touches, in local coordinates.
  Rect get touchRect {
    final w = size.width < HitSlop.least ? HitSlop.least - size.width : 0.0;
    final h = size.height < HitSlop.least ? HitSlop.least - size.height : 0.0;
    return Rect.fromLTRB(
      -w / 2,
      -h / 2,
      size.width + w / 2,
      size.height + h / 2,
    );
  }

  @override
  Rect get semanticBounds => touchRect;

  // The node is here, not on the child, so that a screen reader also gets the
  // whole touch area.
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = merge;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (var p = parent; p != null; p = p.parent) {
      if (p is RenderHitSlopRegion) {
        p._targets.add(this);
        _regions.add(p);
      }
    }
  }

  @override
  void detach() {
    for (final r in _regions) {
      r._targets.remove(this);
    }
    _regions.clear();
    super.detach();
  }

  @override
  bool hitTestSelf(Offset position) => true;
}
