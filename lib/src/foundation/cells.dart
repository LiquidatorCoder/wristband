import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'pixel_grid.dart';

/// Collects whole-pixel rectangles and draws them in one go per colour.
///
/// Rectangles go out as triangles rather than as an image or a path, so there
/// is no smoothing on any of Flutter's renderers.
class RectBatch {
  final Map<int, List<int>> _byColor = {};

  /// Adds the rectangle from ([l], [t]) to ([r], [b]).
  void add(int l, int t, int r, int b, Color color) {
    if (r <= l || b <= t) return;
    (_byColor[color.toARGB32()] ??= []).addAll([l, t, r, b]);
  }

  /// Draws everything that was added, moved by [dx] and [dy].
  void draw(Canvas canvas, [double dx = 0, double dy = 0]) {
    const limit = 16000;
    _byColor.forEach((argb, rects) {
      final paint = Paint()
        ..color = Color(argb)
        ..isAntiAlias = false;
      final count = rects.length ~/ 4;
      for (var from = 0; from < count; from += limit) {
        final n = (count - from) < limit ? count - from : limit;
        final positions = Float32List(n * 8);
        final indices = Uint16List(n * 6);
        for (var i = 0; i < n; i++) {
          final at = (from + i) * 4;
          final l = rects[at] + dx, t = rects[at + 1] + dy;
          final r = rects[at + 2] + dx, b = rects[at + 3] + dy;
          positions.setAll(i * 8, [l, t, r, t, r, b, l, b]);
          final v = i * 4;
          indices.setAll(i * 6, [v, v + 1, v + 2, v, v + 2, v + 3]);
        }
        final vertices = ui.Vertices.raw(
          ui.VertexMode.triangles,
          positions,
          indices: indices,
        );
        canvas.drawVertices(vertices, BlendMode.srcOver, paint);
        vertices.dispose();
      }
    });
  }
}

/// The first whole pixel that belongs to [cell] when [cells] squares are
/// spread over [pixels]. A pixel belongs to the cell under its middle.
int cellEdge(int cell, int cells, int pixels) =>
    // ceil(cell * pixels / cells - 0.5), in whole numbers.
    (2 * cell * pixels - cells + 2 * cells - 1) ~/ (2 * cells);

/// Adds [columns] by [rows] squares to [batch], stretched over the box from
/// ([x], [y]) that is [width] by [height] physical pixels.
void addCells(
  RectBatch batch, {
  required int columns,
  required int rows,
  required int x,
  required int y,
  required int width,
  required int height,
  required Color? Function(int column, int row) colorAt,
}) {
  final xs = [
    for (var i = 0; i <= columns; i++) x + cellEdge(i, columns, width),
  ];
  final ys = [for (var i = 0; i <= rows; i++) y + cellEdge(i, rows, height)];
  for (var r = 0; r < rows; r++) {
    if (ys[r] == ys[r + 1]) continue;
    for (var c = 0; c < columns;) {
      final color = colorAt(c, r);
      var end = c + 1;
      while (end < columns && colorAt(end, r) == color) {
        end++;
      }
      if (color != null) batch.add(xs[c], ys[r], xs[end], ys[r + 1], color);
      c = end;
    }
  }
}

/// Draws into a box that has been placed on whole physical pixels.
@immutable
abstract class PixelArt {
  /// For subclasses.
  const PixelArt();

  /// Adds the drawing for [box], whose edges are whole physical pixels.
  /// [ratio] is the number of physical pixels in a logical one.
  void addTo(RectBatch batch, Rect box, double ratio);
}

/// Shows a [PixelArt], filling the space it is given.
class PixelArtBox extends LeafRenderObjectWidget {
  /// Shows [art] at [size], or as large as allowed when [size] is null.
  const PixelArtBox({required this.art, this.size, super.key});

  /// What to draw.
  final PixelArt art;

  /// The size in logical pixels.
  final Size? size;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPixelArt(art, size, pixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderPixelArt).update(art, size, pixelRatioOf(context));
  }
}

class _RenderPixelArt extends RenderBox {
  _RenderPixelArt(this._art, this._wanted, this._ratio);

  PixelArt _art;
  Size? _wanted;
  double _ratio;
  RectBatch? _batch;
  Size? _batchSize;

  void update(PixelArt art, Size? wanted, double ratio) {
    if (wanted != _wanted) {
      _wanted = wanted;
      markNeedsLayout();
    }
    if (art != _art || ratio != _ratio) {
      _art = art;
      _ratio = ratio;
      _batch = null;
      markNeedsPaint();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => _wanted?.width ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _wanted?.width ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) => _wanted?.height ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) => _wanted?.height ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) => _wanted != null
      ? constraints.constrain(_wanted!)
      : Size(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : constraints.minWidth,
          constraints.hasBoundedHeight
              ? constraints.maxHeight
              : constraints.minHeight,
        );

  @override
  void performLayout() => size = computeDryLayout(constraints);

  @override
  void paint(PaintingContext context, Offset offset) {
    final grid = PixelGrid.of(this, _ratio);
    final box = grid.snap(size);
    // The drawing only depends on the size, so it is kept and moved.
    if (_batch == null || _batchSize != box.size) {
      _batch = RectBatch();
      _batchSize = box.size;
      _art.addTo(_batch!, Offset.zero & box.size, _ratio);
    }
    grid.paint(
      context.canvas,
      offset,
      (canvas) => _batch!.draw(canvas, box.left, box.top),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelArt>('art', _art));
  }
}
