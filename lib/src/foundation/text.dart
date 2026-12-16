import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import '../theme/type.dart';
import 'pixel_grid.dart';

/// How a text chooses where to break its lines.
enum WbWrap {
  /// Fill each line before starting the next.
  greedy,

  /// Make the lines about equally long.
  balance,

  /// Like [greedy], but do not leave a short word alone on the last line.
  pretty,
}

/// Text on the pixel grid.
///
/// Use this instead of [Text] inside the design. It puts each baseline on a
/// whole physical pixel, spreads the line height evenly, chooses the face for
/// the letters in [text] and grows with the phone's text size.
///
/// When the phone's text is large, [maxLines] grows with it, so that the words
/// stay readable, and a word that is wider than the space gets smaller again,
/// but never smaller than its own size, instead of being broken in two.
class WbText extends StatelessWidget {
  /// Shows [text] in [type].
  const WbText(
    this.text, {
    required this.type,
    this.color,
    this.align = TextAlign.start,
    this.maxLines,
    this.growLines = true,
    this.wrap = WbWrap.greedy,
    this.semanticsLabel,
    super.key,
  });

  /// The words.
  final String text;

  /// The face, size and line height.
  final WbType type;

  /// The colour, or null for the ink around it.
  final Color? color;

  /// Where lines sit when there is room to spare.
  final TextAlign align;

  /// Cut the text with an ellipsis after this many lines.
  final int? maxLines;

  /// Whether large phone text may take more than [maxLines].
  final bool growLines;

  /// How to break lines.
  final WbWrap wrap;

  /// What a screen reader says instead of [text].
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => _RawText(
    text: text,
    type: type,
    color: color ?? WbInkScope.of(context),
    align: align,
    maxLines: maxLines,
    growLines: growLines,
    wrap: wrap,
    semanticsLabel: semanticsLabel,
  );
}

class _RawText extends LeafRenderObjectWidget {
  const _RawText({
    required this.text,
    required this.type,
    required this.color,
    required this.align,
    required this.maxLines,
    required this.growLines,
    required this.wrap,
    required this.semanticsLabel,
  });

  final String text;
  final WbType type;
  final Color color;
  final TextAlign align;
  final int? maxLines;
  final bool growLines;
  final WbWrap wrap;
  final String? semanticsLabel;

  TextSetter _setter(BuildContext context) {
    final scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final lines = maxLines;
    final grown = scaler.scale(type.size) / type.size;
    return TextSetter(
      text: text,
      type: type,
      color: color,
      ratio: pixelRatioOf(context),
      scaler: scaler,
      direction: Directionality.maybeOf(context) ?? TextDirection.ltr,
      locale: Localizations.maybeLocaleOf(context),
      maxLines: lines == null || !growLines
          ? lines
          : math.max(lines, (lines * grown).round()),
      wrap: wrap,
    );
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderWbText(_setter(context), align, semanticsLabel);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as RenderWbText).update(
        _setter(context),
        align,
        semanticsLabel,
      );
}

/// One line of a [TextSetter].
class _Line {
  _Line(this.painter, this.width, this.ascent);

  final TextPainter painter;
  final double width;

  /// From the top of the painter to its baseline.
  final double ascent;
}

/// Breaks a text into lines and knows where each baseline goes.
class TextSetter {
  /// Prepares [text]. Nothing is measured until [lay] is called.
  TextSetter({
    required this.text,
    required this.type,
    required this.color,
    required this.ratio,
    required this.scaler,
    required this.direction,
    required this.locale,
    this.maxLines,
    this.wrap = WbWrap.greedy,
  }) : face = type.face.faceFor(text);

  /// The words.
  final String text;

  /// The style asked for.
  final WbType type;

  /// The face the text is set in.
  final WbTypeface face;

  /// The ink.
  final Color color;

  /// Physical pixels per logical pixel.
  final double ratio;

  /// The phone's text size.
  final TextScaler scaler;

  /// Left to right or right to left.
  final TextDirection direction;

  /// The language, for shaping and line breaks.
  final Locale? locale;

  /// The most lines to show.
  final int? maxLines;

  /// How to break lines.
  final WbWrap wrap;

  List<_Line> _lines = const [];
  double? _laidFor;
  double? _maxWidth;
  double? _minWidth;

  /// The font size after the phone's text size is applied.
  late double fontSize = _asked;

  late final double _asked = scaler.scale(type.size);

  /// The height of one line.
  double get lineHeight => type.lineHeight * fontSize / type.size;

  /// Whether [other] would take the same space.
  bool sameShape(TextSetter other) =>
      other.text == text &&
      other.type == type &&
      other.ratio == ratio &&
      other.scaler == scaler &&
      other.direction == direction &&
      other.locale == locale &&
      other.maxLines == maxLines &&
      other.wrap == wrap;

  TextPainter _painter(String text, {int? maxLines, String? ellipsis}) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: type.textStyle(color, face: face, size: fontSize),
        ),
        textDirection: direction,
        locale: locale,
        maxLines: maxLines,
        ellipsis: ellipsis,
      );

  /// Rounds a width up to a 64th of a pixel, as the browser does.
  double _up(double width) => (width * 64 - 0.01).ceil() / 64;

  void _measure() {
    if (_maxWidth != null) return;
    final now = fontSize;
    fontSize = _asked;
    final p = _painter(text)..layout();
    _maxWidth = math.max(0, _up(p.maxIntrinsicWidth));
    _minWidth = math.min(_maxWidth!, _up(p.minIntrinsicWidth));
    p.dispose();
    fontSize = now;
  }

  /// The width on a single line.
  double get maxWidth {
    _measure();
    return _maxWidth!;
  }

  /// The width of the longest word.
  double get minWidth {
    _measure();
    return _minWidth!;
  }

  /// From the top of a line to its baseline, in logical pixels. The space
  /// around the letters is split evenly and the odd pixel goes below.
  double get baseline {
    final up = roundHalfUp(fontSize * face.ascent);
    final down = roundHalfUp(fontSize * face.descent);
    return ((lineHeight - up - down) / 2 + 1e-6).floorToDouble() + up;
  }

  /// The number of lines after [lay].
  int get lineCount => _lines.length;

  /// Breaks the text to fit [width] and returns the size it needs.
  Size lay(double width) {
    if (_laidFor != width) {
      _release();
      _laidFor = width;
      if (text.isEmpty) return Size(0, lineHeight);
      fontSize = _asked > type.size && minWidth > width + 0.01
          ? math.max(type.size, (_asked * width / minWidth).floorToDouble())
          : _asked;
      final wide = maxWidth * fontSize / _asked;
      final single = !text.contains('\n') && width + 0.01 >= wide;
      _lines = single ? [_line(text, double.infinity, false)] : _break(width);
    }
    var wide = 0.0;
    for (final l in _lines) {
      wide = math.max(wide, l.width);
    }
    return Size(
      _lines.length > 1 && width.isFinite ? width : wide,
      lineHeight * math.max(1, _lines.length),
    );
  }

  _Line _line(String text, double width, bool cut) {
    final p = cut
        ? _painter(text, maxLines: 1, ellipsis: '…')
        : _painter(text, maxLines: 1);
    p.layout(maxWidth: cut ? width + 0.01 : double.infinity);
    final m = p.computeLineMetrics();
    return _Line(
      p,
      _up(m.isEmpty ? 0 : m.first.width),
      // Flutter rounds the ascent before it draws, but reports it unrounded.
      m.isEmpty ? 0 : m.first.ascent.roundToDouble(),
    );
  }

  List<_Line> _break(double width) {
    var ranges = _greedy(width);
    if (wrap != WbWrap.greedy && ranges.length > 1 && !text.contains('\n')) {
      ranges = wrap == WbWrap.balance
          ? _balanced(width, ranges)
          : _pretty(width, ranges);
    }
    final limit = maxLines;
    final cut = limit != null && ranges.length > limit;
    if (cut) ranges = ranges.sublist(0, limit);
    return [
      for (final (i, r) in ranges.indexed)
        cut && i == ranges.length - 1
            ? _line(text.substring(r.start).replaceAll('\n', ' '), width, true)
            : _line(text.substring(r.start, r.end).trimRight(), width, false),
    ];
  }

  List<TextRange> _greedy(double width) {
    final p = _painter(text)..layout(maxWidth: width + 0.01);
    final ranges = <TextRange>[];
    var at = 0;
    while (at < text.length) {
      final r = p.getLineBoundary(TextPosition(offset: at));
      var end = math.max(r.end, at + 1);
      ranges.add(TextRange(start: at, end: end));
      if (end < text.length && text[end] == '\n') end++;
      at = end;
    }
    p.dispose();
    return ranges;
  }

  List<TextRange> _balanced(double width, List<TextRange> greedy) {
    var low = minWidth, high = width;
    while (high - low > 0.5 / ratio) {
      final mid = (low + high) / 2;
      if (_greedy(mid).length > greedy.length) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return _greedy(high);
  }

  double _widthOf(int start, int end) {
    final p = _painter(text.substring(start, end).trimRight())..layout();
    final w = p.maxIntrinsicWidth;
    p.dispose();
    return w;
  }

  /// Only acts when the last line is one word that is shorter than a third of
  /// the space. Then it looks for the breaks over the last four lines that
  /// leave the least uneven edge and more than one word at the end.
  List<TextRange> _pretty(double width, List<TextRange> greedy) {
    final last = greedy.last;
    if (text.substring(last.start, last.end).trim().contains(' ') ||
        _widthOf(last.start, last.end) >= width / 3) {
      return greedy;
    }
    final keep = math.max(0, greedy.length - 4);
    final start = greedy[keep].start;
    final stops = [
      start,
      for (final m in RegExp(' +').allMatches(text, start))
        if (m.end < text.length) m.end,
      text.length,
    ];
    final n = stops.length;
    final cost = List.filled(n, double.infinity)..[0] = 0;
    final from = List.filled(n, 0);
    for (var to = 1; to < n; to++) {
      for (var i = to - 1; i >= 0; i--) {
        final w = _widthOf(stops[i], stops[to]);
        if (w > width + 0.01) break;
        final slack = width - w;
        final c = to < n - 1
            ? slack * slack
            : (i == n - 2 ? width * width * 4 : 0);
        if (cost[i] + c < cost[to]) {
          cost[to] = cost[i] + c;
          from[to] = i;
        }
      }
    }
    if (cost[n - 1].isInfinite) return greedy;
    final tail = <TextRange>[];
    for (var i = n - 1; i > 0; i = from[i]) {
      tail.insert(0, TextRange(start: stops[from[i]], end: stops[i]));
    }
    return [...greedy.take(keep), ...tail];
  }

  /// Paints the lines in a box on [grid] that is [width] wide. The canvas must
  /// be in physical pixels. [top] moves the text down, in logical pixels.
  void paint(
    Canvas canvas,
    PixelGrid grid,
    double width,
    TextAlign align, {
    double top = 0,
  }) {
    final rtl = direction == TextDirection.rtl;
    final toRight = switch (align) {
      TextAlign.right => 1.0,
      TextAlign.center => 0.5,
      TextAlign.end => rtl ? 0.0 : 1.0,
      TextAlign.left => 0.0,
      TextAlign.start || TextAlign.justify => rtl ? 1.0 : 0.0,
    };
    for (final (i, l) in _lines.indexed) {
      final base = grid.snapY(top + i * lineHeight + baseline);
      canvas
        ..save()
        ..translate(grid.x + (width - l.width) * toRight * ratio, base)
        ..scale(ratio);
      l.painter.paint(canvas, Offset(0, -l.ascent));
      canvas.restore();
    }
  }

  /// Paints the first line with its baseline starting at the canvas origin.
  void paintAt(Canvas canvas) {
    if (_lines.isEmpty) return;
    canvas.scale(ratio);
    _lines.first.painter.paint(canvas, Offset(0, -_lines.first.ascent));
  }

  void _release() {
    for (final l in _lines) {
      l.painter.dispose();
    }
    _lines = const [];
    _laidFor = null;
  }

  /// Frees the laid out text.
  void dispose() => _release();
}

/// Draws a [WbText].
class RenderWbText extends RenderBox {
  /// Draws the text in [_setter].
  RenderWbText(this._setter, this._align, this._label);

  TextSetter _setter;
  TextAlign _align;
  String? _label;

  /// The words on screen.
  String get text => _setter.text;

  /// Changes what is drawn.
  void update(TextSetter setter, TextAlign align, String? label) {
    if (label != _label || setter.text != _setter.text) {
      _label = label;
      markNeedsSemanticsUpdate();
    }
    if (align != _align) {
      _align = align;
      markNeedsPaint();
    }
    if (setter.sameShape(_setter) && setter.color == _setter.color) return;
    _setter.dispose();
    final same = setter.sameShape(_setter);
    _setter = setter;
    if (same && hasSize) {
      _setter.lay(constraints.maxWidth);
      markNeedsPaint();
    } else {
      markNeedsLayout();
    }
  }

  @override
  void dispose() {
    _setter.dispose();
    super.dispose();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _setter.minWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _setter.maxWidth;

  double _heightFor(double width) {
    final height = _setter.lay(width).height;
    // Asking for a size must not change what is painted.
    if (hasSize) _setter.lay(constraints.maxWidth);
    return height;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final s = _setter.lay(constraints.maxWidth);
    if (hasSize) _setter.lay(this.constraints.maxWidth);
    return constraints.constrain(s);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _setter.baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _setter.baseline;

  @override
  void performLayout() =>
      size = constraints.constrain(_setter.lay(constraints.maxWidth));

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final grid = PixelGrid.of(this, _setter.ratio);
    grid.paint(
      context.canvas,
      offset,
      (c) => _setter.paint(c, grid, size.width, _align),
    );
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = false
      ..label = _label ?? _setter.text
      ..textDirection = _setter.direction;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}
