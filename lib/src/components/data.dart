import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/cells.dart';
import '../foundation/hit_slop.dart';
import '../foundation/layouts.dart';
import '../foundation/patterns.dart';
import '../foundation/pixel_grid.dart';
import '../foundation/text.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';

const List<String> _star = [
  '.....KK.....',
  '.....KK.....',
  '....K##K....',
  '....K##K....',
  'KKKKK##KKKKK',
  'K##########K',
  '.K########K.',
  '..K######K..',
  '..K######K..',
  '.K###KK###K.',
  '.K##K..K##K.',
  '.KKK....KKK.',
];

class _StarArt extends PixelArt {
  const _StarArt(this.fill, this.ink, this.full, this.empty);

  final double fill;
  final Color ink, full, empty;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) => addCells(
    batch,
    columns: 12,
    rows: 12,
    x: box.left.round(),
    y: box.top.round(),
    width: box.width.round(),
    height: box.height.round(),
    colorAt: (c, r) => switch (_star[r][c]) {
      'K' => ink,
      '#' => c < fill * 12 ? full : empty,
      _ => null,
    },
  );

  @override
  bool operator ==(Object other) =>
      other is _StarArt &&
      other.fill == fill &&
      other.ink == ink &&
      other.full == full &&
      other.empty == empty;

  @override
  int get hashCode => Object.hash(fill, ink, full, empty);
}

/// Five pixel stars in half steps.
///
/// With [onChanged] it can be set: a tap on the left half of a star gives a
/// half, a finger can slide along the stars, and arrow keys and screen readers
/// move it by halves. Sliding off the left end takes the rating away.
class WbStarRating extends StatefulWidget {
  /// Shows [value] stars out of five.
  const WbStarRating({
    required this.value,
    this.size = 24,
    this.label = 'Your rating',
    this.onChanged,
    this.inks,
    this.spoken = inWords,
    super.key,
  });

  /// From 0 to 5.
  final double value;

  /// The size of one star. Use 12, 24 or 36 so the pixels stay square.
  final double size;

  /// The spoken name, when it can be set.
  final String label;

  /// Called with the new rating. Null makes it a picture.
  final ValueChanged<double>? onChanged;

  /// The line, the filled part and the empty part, when they are not the ones
  /// of the theme.
  final (Color, Color, Color)? inks;

  /// Turns a rating into the words a screen reader says.
  final String Function(double value) spoken;

  /// The default of [spoken], such as '4.5 of 5 stars'.
  static String inWords(double value) =>
      '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)} of 5 stars';

  @override
  State<WbStarRating> createState() => _WbStarRatingState();
}

class _WbStarRatingState extends State<WbStarRating> {
  bool _ring = false;

  void _set(double v) {
    final next = v.clamp(0.0, 5.0);
    if (next != widget.value) widget.onChanged?.call(next);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowUp:
        _set(widget.value + 0.5);
      case LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowDown:
        _set(widget.value - 0.5);
      case LogicalKeyboardKey.home:
        _set(0);
      case LogicalKeyboardKey.end:
        _set(5);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// The rating at [x], or 0 left of the first star.
  double _under(double x) => (x / (widget.size + 8) * 2).floor() / 2 + 0.5;

  String _say(double v) => widget.spoken(v);

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final edit = widget.onChanged != null;
    final (ink, full, empty) =
        widget.inks ?? (c.ink, WbCategory.comedy.color, c.content);
    final v = widget.value;
    Widget stars = WbBox(
      style: WbBoxStyle(
        radius: const BorderRadius.all(Radius.circular(2)),
        focusRing: _ring ? c.focusRing : null,
      ),
      child: Row(
        // A drawing that fills up from the left.
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        spacing: edit ? 0 : 2,
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: EdgeInsets.all(edit ? 4 : 0),
              child: PixelArtBox(
                size: Size.square(widget.size),
                art: _StarArt((v - i).clamp(0.0, 1.0), ink, full, empty),
              ),
            ),
        ],
      ),
    );
    if (!edit) {
      return Semantics(
        container: true,
        image: true,
        label: _say(v),
        child: stars,
      );
    }
    stars = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapUp: (d) => _set(_under(d.localPosition.dx)),
      onHorizontalDragStart: (d) => _set(_under(d.localPosition.dx)),
      onHorizontalDragUpdate: (d) => _set(_under(d.localPosition.dx)),
      child: stars,
    );
    return HitSlop(
      child: Semantics(
        slider: true,
        label: widget.label,
        value: _say(v),
        increasedValue: _say(math.min(5, v + 0.5)),
        decreasedValue: _say(math.max(0, v - 0.5)),
        onIncrease: () => _set(v + 0.5),
        onDecrease: () => _set(v - 0.5),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _key,
          child: FocusableActionDetector(
            mouseCursor: SystemMouseCursors.click,
            onShowFocusHighlight: (on) => setState(() => _ring = on),
            child: stars,
          ),
        ),
      ),
    );
  }
}

/// How a show was rated: the average, then ten bars from half a star to five.
///
/// Hide it until a show has five ratings.
class WbRatingBars extends StatelessWidget {
  /// Shows [average] beside the bars for [counts].
  const WbRatingBars({
    required this.average,
    required this.counts,
    this.ratingsWord = 'ratings',
    this.lowLabel = 'half a star',
    this.highLabel = 'five',
    this.semanticsLabel,
    super.key,
  });

  /// The average as text.
  final String average;

  /// How often each rating was given, from half a star to five.
  final List<int> counts;

  /// The word after the total.
  final String ratingsWord;

  /// The words under the first bar.
  final String lowLabel;

  /// The words under the last bar.
  final String highLabel;

  /// What a screen reader says instead of the average and the total.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final most = counts.fold(0, math.max);
    final total = counts.fold(0, (a, b) => a + b);
    return Semantics(
      container: true,
      image: true,
      label: semanticsLabel ?? '$average average from $total $ratingsWord',
      excludeSemantics: true,
      child: NaturalAndRest(
        naturalStart: true,
        atBottom: true,
        gap: WbSpace.s4,
        start: Padding(
          padding: EdgeInsets.only(bottom: _footHeight(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WbText(average, type: WbType.pixel48, color: c.ink),
              WbText(
                '$total $ratingsWord',
                type: WbType.label14.withLineHeight(20),
                color: c.inkMuted,
              ),
            ],
          ),
        ),
        end: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 72,
              child: WbBox(
                style: WbBoxStyle(lines: WbLines(bottom: WbLine(c.outline))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 2,
                  children: [
                    for (final n in counts)
                      Expanded(
                        child: SizedBox(
                          height: most == 0
                              ? 4
                              : math.max(4, roundHalfUp(n / most * 16) * 4),
                          child: WbBox(
                            style: WbBoxStyle(
                              color: n == most && n > 0
                                  ? c.accent
                                  : c.accentLight,
                              lines: WbLines(
                                left: WbLine(c.outline),
                                top: WbLine(c.outline),
                                right: WbLine(c.outline),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: WbSpace.s1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: WbText(
                    lowLabel,
                    type: WbType.label11,
                    color: c.inkMuted,
                    maxLines: 1,
                  ),
                ),
                WbText(
                  highLabel,
                  type: WbType.label11,
                  color: c.inkMuted,
                  maxLines: 1,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _footHeight(BuildContext context) {
    final scaler = MediaQuery.maybeTextScalerOf(context);
    final size = WbType.label11.size;
    return WbSpace.s1 +
        WbType.label11.lineHeight * (scaler?.scale(size) ?? size) / size;
  }
}

/// Progress in whole blocks, for work that takes more than a second.
///
/// When [value] goes up the blocks appear one at a time. With reduced motion
/// they appear together.
class WbBlockProgress extends StatefulWidget {
  /// Shows [value], from 0 to 1.
  const WbBlockProgress({
    required this.value,
    required this.label,
    this.hideLabel = false,
    this.blocks = 20,
    super.key,
  });

  /// How far it is, from 0 to 1.
  final double value;

  /// What is happening.
  final String label;

  /// Only speaks [label] instead of showing it.
  final bool hideLabel;

  /// The number of blocks.
  final int blocks;

  @override
  State<WbBlockProgress> createState() => _WbBlockProgressState();
}

class _WbBlockProgressState extends State<WbBlockProgress> {
  late int _shown = _wanted;
  Timer? _timer;

  double get _share =>
      widget.value.isNaN ? 0 : widget.value.clamp(0.0, 1.0).toDouble();

  int get _wanted => roundHalfUp(widget.blocks * _share);

  @override
  void didUpdateWidget(WbBlockProgress old) {
    super.didUpdateWidget(old);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _timer?.cancel();
      _shown = _wanted;
    } else if (_shown > _wanted) {
      _shown = _wanted;
    } else if (_shown < _wanted && !(_timer?.isActive ?? false)) {
      _timer = Timer.periodic(const Duration(milliseconds: 50), (t) {
        if (_shown >= _wanted) return t.cancel();
        setState(() => _shown++);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    return Semantics(
      container: true,
      label: widget.label,
      value: '${roundHalfUp(_share * 100)}%',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.hideLabel) ...[
            WbText(widget.label, type: WbType.label14, color: c.ink),
            const SizedBox(height: WbSpace.s1),
          ],
          SizedBox(
            height: 24,
            child: WbBox(
              style: WbBoxStyle(
                color: c.content,
                lines: WbLines.all(WbLine(c.outline)),
                shadows: c.sunk,
              ),
              padding: const EdgeInsets.all(3),
              child: GridPaint(
                painter: _Blocks(widget.blocks, _shown, c.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Blocks extends GridPainter {
  const _Blocks(this.count, this.filled, this.color);

  final int count, filled;
  final Color color;

  @override
  double heightFor(double width) => 16;

  @override
  void paint(Canvas canvas, PixelGrid grid, Size size) {
    // The browser keeps widths in 64ths of a pixel.
    final width = ((size.width - 2 * (count - 1)) / count * 64).floor() / 64;
    final batch = RectBatch();
    for (var i = 0; i < filled; i++) {
      final r = grid.part(
        Rect.fromLTWH(i * (width + 2), 0, width, size.height),
      );
      batch.add(
        r.left.round(),
        r.top.round(),
        r.right.round(),
        r.bottom.round(),
        color,
      );
    }
    batch.draw(canvas);
  }

  @override
  bool operator ==(Object other) =>
      other is _Blocks &&
      other.count == count &&
      other.filled == filled &&
      other.color == color;

  @override
  int get hashCode => Object.hash(count, filled, color);
}

/// A person's own counts, as a number and a label. Up to three.
///
/// Use [stacked] beside a small pass; the first number is then the large one.
class WbStats extends StatelessWidget {
  /// Shows [items].
  const WbStats(this.items, {this.stacked = false, super.key});

  /// Each number with its label.
  final List<(String, String)> items;

  /// One under the other.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final all = [
      for (final (i, (number, label)) in items.indexed)
        MergeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WbText(
                number,
                type: stacked && i == 0 ? WbType.pixel48 : WbType.pixel32,
                color: c.ink,
              ),
              WbText(label, type: WbType.label14, color: c.inkMuted),
            ],
          ),
        ),
    ];
    return stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: WbSpace.s4,
            children: all,
          )
        : Wrap(spacing: WbSpace.s4, runSpacing: WbSpace.s4, children: all);
  }
}

/// A dotted speaker panel that fills the gap between two groups of controls.
///
/// Pure ornament: at most one per screen, and only where a gap already exists.
class WbGrille extends StatelessWidget {
  /// A panel, with one or two short words in it.
  const WbGrille({this.label, super.key});

  /// The words.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 72, minHeight: 44),
      child: WbBox(
        style: WbBoxStyle(
          radius: const BorderRadius.all(Radius.circular(22)),
          pattern: grilleArt(c.ink),
        ),
        child: label == null
            ? null
            : Center(
                widthFactor: 1,
                heightFactor: 1,
                child: WbBox(
                  style: WbBoxStyle(color: c.surface),
                  padding: const EdgeInsets.symmetric(
                    vertical: 1,
                    horizontal: 6,
                  ),
                  child: WbText(
                    label!,
                    type: WbType.label11,
                    color: c.ink,
                    align: TextAlign.center,
                  ),
                ),
              ),
      ),
    );
  }
}

/// One night in a [WbYearGrid].
@immutable
class WbYearNight {
  /// A night on [day] of [month].
  const WbYearNight(
    this.month,
    this.day,
    this.category, {
    this.act = '',
    this.going = false,
  });

  /// From 1 to 12.
  final int month;

  /// From 1 to 31.
  final int day;

  /// What kind of night.
  final WbCategory category;

  /// Who was on.
  final String act;

  /// Whether it is still to come.
  final bool going;

  @override
  bool operator ==(Object other) =>
      other is WbYearNight &&
      other.month == month &&
      other.day == day &&
      other.category == category &&
      other.act == act &&
      other.going == going;

  @override
  int get hashCode => Object.hash(month, day, category, act, going);
}

/// A year of nights as a disk map: one row per month, one cell per day, filled
/// where you went out.
///
/// The legend counts each category in words, and a screen reader hears the
/// same totals.
class WbYearGrid extends StatelessWidget {
  /// The map of [year].
  const WbYearGrid({
    required this.year,
    required this.nights,
    this.categories,
    this.onNight,
    this.goingWord = 'Going',
    this.monthLetters = 'JFMAMJJASOND',
    this.semanticsLabel,
    this.spokenNight = inWords,
    super.key,
  });

  /// The year.
  final int year;

  /// The nights out.
  final List<WbYearNight> nights;

  /// The kinds in the legend, in order, also when there was no such night.
  ///
  /// Null shows the four of the design, or only the kinds in [nights] when one
  /// of them is your own. Kinds that are missing here are added at the end.
  final List<WbCategory>? categories;

  /// Called with the filled cell nearest to a tap, within reach of a finger.
  ///
  /// With a keyboard the arrows go from night to night and Enter opens one.
  final ValueChanged<WbYearNight>? onNight;

  /// The word for nights that are still to come.
  final String goingWord;

  /// One letter per month.
  final String monthLetters;

  /// What a screen reader says instead of [spoken].
  final String? semanticsLabel;

  /// What a screen reader says for one night, when [onNight] is set.
  final String Function(int year, WbYearNight night) spokenNight;

  /// The default of [spokenNight], such as 'Kite Season, 2026-11-08'.
  static String inWords(int year, WbYearNight night) => [
    if (night.act.isEmpty) night.category.word else night.act,
    '$year-${'${night.month}'.padLeft(2, '0')}-'
        '${'${night.day}'.padLeft(2, '0')}',
  ].join(', ');

  Map<WbCategory, int> get _tally {
    final usual = nights.every((n) => WbCategory.defaults.contains(n.category));
    return {
      for (final k in {
        ...categories ?? (usual ? WbCategory.defaults : const <WbCategory>[]),
        for (final n in nights)
          if (!n.going) n.category,
      })
        k: nights.where((n) => !n.going && n.category == k).length,
    };
  }

  /// What a screen reader says.
  String get spoken {
    final ahead = nights.where((n) => n.going).length;
    return [
      '${nights.length - ahead} nights in $year: ',
      _tally.entries.map((e) => '${e.key.word} ${e.value}').join(', '),
      if (ahead > 0) '. $goingWord: $ahead',
    ].join();
  }

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    _YearPainter paint([WbYearNight? ring]) => _YearPainter(
      year: year,
      nights: {for (final n in nights) (n.month, n.day): n},
      colors: c,
      letters: monthLetters,
      ring: ring,
    );
    final map = onNight == null
        ? GridPaint(painter: paint())
        : _NightMap(
            nights: [...nights]
              ..sort(
                (a, b) =>
                    a.month != b.month ? a.month - b.month : a.day - b.day,
              ),
            paint: paint,
            spoken: (n) => spokenNight(year, n),
            onNight: onNight!,
          );
    Widget key(Color? fill, String word, [int? count]) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        SizedBox.square(
          dimension: 10,
          child: fill == null
              ? WbBox(
                  style: WbBoxStyle(
                    color: c.content,
                    lines: WbLines.all(WbLine(c.accentText, width: 2)),
                  ),
                )
              : Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: -1,
                      top: -1,
                      right: -1,
                      bottom: -1,
                      child: WbBox(
                        style: WbBoxStyle(
                          color: fill,
                          lines: WbLines.all(WbLine(c.outline)),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        WbText(word, type: WbType.label11, color: c.ink),
        if (count != null)
          WbText('$count', type: WbType.label11, color: c.inkMuted),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticsLabel ?? spoken,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onNight == null) ExcludeSemantics(child: map) else map,
          const SizedBox(height: WbSpace.s3),
          ExcludeSemantics(
            child: Wrap(
              spacing: WbSpace.s3,
              runSpacing: WbSpace.s1,
              children: [
                for (final e in _tally.entries)
                  key(e.key.color, e.key.word, e.value),
                key(null, goingWord),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The map when its nights can be opened: by touch, keyboard or screen reader.
class _NightMap extends StatefulWidget {
  const _NightMap({
    required this.nights,
    required this.paint,
    required this.spoken,
    required this.onNight,
  });

  final List<WbYearNight> nights;
  final _YearPainter Function([WbYearNight? ring]) paint;
  final String Function(WbYearNight night) spoken;
  final ValueChanged<WbYearNight> onNight;

  @override
  State<_NightMap> createState() => _NightMapState();
}

class _NightMapState extends State<_NightMap> {
  int _index = 0;
  bool _focused = false;

  int get _at => _index.clamp(0, widget.nights.length - 1);

  void _go(int by) =>
      setState(() => _index = (_at + by).clamp(0, widget.nights.length - 1));

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || widget.nights.isEmpty) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowDown:
        _go(1);
      case LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowUp:
        _go(-1);
      case LogicalKeyboardKey.home:
        _go(-widget.nights.length);
      case LogicalKeyboardKey.end:
        _go(widget.nights.length);
      case LogicalKeyboardKey.enter ||
          LogicalKeyboardKey.numpadEnter ||
          LogicalKeyboardKey.space:
        widget.onNight(widget.nights[_at]);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final nights = widget.nights;
    if (nights.isEmpty) return GridPaint(painter: widget.paint());
    final at = _at;
    final painter = widget.paint(_focused ? nights[at] : null);
    final before = math.max(0, at - 1);
    final after = math.min(nights.length - 1, at + 1);
    return Semantics(
      container: true,
      button: true,
      value: widget.spoken(nights[at]),
      decreasedValue: widget.spoken(nights[before]),
      increasedValue: widget.spoken(nights[after]),
      onDecrease: () => _go(-1),
      onIncrease: () => _go(1),
      onTap: () => widget.onNight(nights[at]),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _key,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              excludeFromSemantics: true,
              onTapUp: (d) {
                final night = painter.nearest(d.localPosition, box.maxWidth);
                if (night == null) return;
                _index = nights.indexOf(night);
                widget.onNight(night);
              },
              child: GridPaint(painter: painter),
            ),
          ),
        ),
      ),
    );
  }
}

class _YearPainter extends GridPainter {
  const _YearPainter({
    required this.year,
    required this.nights,
    required this.colors,
    required this.letters,
    this.ring,
  });

  final int year;
  final Map<(int, int), WbYearNight> nights;
  final WbColors colors;
  final String letters;

  /// The night with the keyboard focus.
  final WbYearNight? ring;

  static double _cell(double width) => math.max(0, (width - 16 - 31) / 31);

  static double _row(double width) => math.max(10, _cell(width));

  Rect _at(int month, int day, double width) {
    final cell = _cell(width), row = _row(width);
    return Rect.fromLTWH(
      17 + (day - 1) * (cell + 1),
      (month - 1) * (row + 1) + (row - cell) / 2,
      cell,
      cell,
    );
  }

  WbYearNight? nearest(Offset tap, double width) {
    WbYearNight? best;
    var least = HitSlop.least / 2;
    for (final e in nights.entries) {
      final d = (_at(e.key.$1, e.key.$2, width).center - tap).distance;
      if (d < least) {
        least = d;
        best = e.value;
      }
    }
    return best;
  }

  @override
  double heightFor(double width) => 12 * _row(width) + 11;

  @override
  void paint(Canvas canvas, PixelGrid grid, Size size) {
    final batch = RectBatch();
    void fill(Rect r, Color color) => batch.add(
      r.left.round(),
      r.top.round(),
      r.right.round(),
      r.bottom.round(),
      color,
    );
    final line = physicalLine(1, grid.ratio);
    final row = _row(size.width);
    final rings = <(Rect, Color)>[];
    for (var m = 1; m <= 12; m++) {
      final days = DateTime.utc(year, m + 1, 0).day;
      for (var d = 1; d <= days; d++) {
        final r = grid.part(_at(m, d, size.width));
        final night = nights[(m, d)];
        if (night == null) {
          fill(r, colors.yearCell);
        } else if (night.going) {
          fill(r, colors.accentText);
          fill(r.deflate(2.0 * line), colors.content);
        } else {
          rings.add((r, night.category.color));
        }
      }
    }
    batch.draw(canvas);
    for (final (r, color) in rings) {
      final b = RectBatch();
      final o = r.inflate(line.toDouble());
      b.add(
        o.left.round(),
        o.top.round(),
        o.right.round(),
        o.bottom.round(),
        colors.outline,
      );
      b.add(
        r.left.round(),
        r.top.round(),
        r.right.round(),
        r.bottom.round(),
        color,
      );
      b.draw(canvas);
    }
    if (ring case final night?) {
      final r = grid.part(_at(night.month, night.day, size.width));
      final b = RectBatch();
      void frame(double out, Color color) {
        final o = r.inflate(out * line);
        b.add(
          o.left.round(),
          o.top.round(),
          o.right.round(),
          o.bottom.round(),
          color,
        );
      }

      frame(4, colors.focusRing);
      frame(1, colors.outline);
      frame(0, night.going ? colors.content : night.category.color);
      b.draw(canvas);
    }
    for (var m = 0; m < 12 && m < letters.length; m++) {
      final setter = TextSetter(
        text: letters[m],
        type: WbType.label11.withLineHeight(10),
        color: colors.inkMuted,
        ratio: grid.ratio,
        scaler: TextScaler.noScaling,
        direction: TextDirection.ltr,
        locale: null,
      )..lay(double.infinity);
      setter
        ..paint(
          canvas,
          grid,
          16,
          TextAlign.left,
          top: m * (row + 1) + (row - 10) / 2,
        )
        ..dispose();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _YearPainter &&
      other.year == year &&
      identical(other.colors, colors) &&
      other.letters == letters &&
      other.ring == ring &&
      other.nights.length == nights.length &&
      nights.entries.every((e) => other.nights[e.key] == e.value);

  @override
  int get hashCode => Object.hash(year, nights.length, colors, letters);
}
