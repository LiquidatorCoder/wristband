import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/layouts.dart';
import '../foundation/patterns.dart';
import '../foundation/text.dart';
import '../foundation/upright.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'pressable.dart';

/// What is printed on a band.
@immutable
class WbBandData {
  /// One night out.
  const WbBandData({
    required this.act,
    required this.venue,
    required this.date,
    required this.category,
    required this.serial,
    this.rating,
    this.going = false,
    this.goingWord = 'Going',
    this.semanticsLabel,
  });

  /// Who was on.
  final String act;

  /// Where, usually with the city.
  final String venue;

  /// When, already formatted for the reader: day and month on a small band,
  /// the full date on a large one.
  final String date;

  /// What kind of night.
  final WbCategory category;

  /// The number on the tab.
  final String serial;

  /// Stars from 0 to 5, once the night has happened.
  final double? rating;

  /// Whether the night is still to come.
  final bool going;

  /// The word on the band, in capitals, while the night is still to come.
  final String goingWord;

  /// What a screen reader says for the whole band. Null reads out its parts in
  /// English.
  final String? semanticsLabel;

  /// The same band with some parts changed.
  WbBandData copyWith({
    String? act,
    String? venue,
    String? date,
    WbCategory? category,
    String? serial,
    double? rating,
    bool? going,
    String? goingWord,
    String? semanticsLabel,
  }) => WbBandData(
    act: act ?? this.act,
    venue: venue ?? this.venue,
    date: date ?? this.date,
    category: category ?? this.category,
    serial: serial ?? this.serial,
    rating: rating ?? this.rating,
    going: going ?? this.going,
    goingWord: goingWord ?? this.goingWord,
    semanticsLabel: semanticsLabel ?? this.semanticsLabel,
  );

  /// The same band before it has been rated.
  WbBandData withoutRating() => WbBandData(
    act: act,
    venue: venue,
    date: date,
    category: category,
    serial: serial,
    going: going,
    goingWord: goingWord,
    semanticsLabel: semanticsLabel,
  );

  /// What a screen reader says.
  String get spoken =>
      semanticsLabel ??
      [
        act,
        venue,
        date,
        category.word,
        if (going) goingWord,
        if (rating != null && rating != 0)
          '${rating!.toStringAsFixed(rating! % 1 == 0 ? 0 : 1)} of 5 stars',
      ].join(', ');

  @override
  bool operator ==(Object other) =>
      other is WbBandData &&
      other.act == act &&
      other.venue == venue &&
      other.date == date &&
      other.category == category &&
      other.serial == serial &&
      other.rating == rating &&
      other.going == going &&
      other.goingWord == goingWord &&
      other.semanticsLabel == semanticsLabel;

  @override
  int get hashCode =>
      Object.hash(act, venue, date, category, serial, rating, going, goingWord);
}

/// The inks of a band, for when it is not printed on its own colour.
@immutable
class WbBandInks {
  /// Overrides some of the inks.
  const WbBandInks({this.face, this.line, this.hole, this.trailing = 8});

  /// The band itself.
  final Color? face;

  /// The line around it.
  final Color? line;

  /// What shows through the holes.
  final Color? hole;

  /// Space after the rating.
  final double trailing;
}

/// A logged night, drawn as the wristband you wore to it.
///
/// Small in feeds, stacks and lists. [large] once per screen. A night that is
/// still to come has a white face and a dashed edge.
class WbBand extends StatelessWidget {
  /// A band with [data] on it.
  const WbBand(
    this.data, {
    this.large = false,
    this.onTap,
    this.flat = false,
    this.inks = const WbBandInks(),
    super.key,
  });

  /// What is printed on it.
  final WbBandData data;

  /// The large size, for the show page, the log flow and the share card.
  final bool large;

  /// Called when the band is tapped.
  final VoidCallback? onTap;

  /// Draws no edge around it, for use inside a slip.
  final bool flat;

  /// Other inks, for the share card.
  final WbBandInks inks;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final d = data;
    final cat = d.category.color;
    final ink = d.going ? c.ink : WbInk.onBand;
    final line = inks.line ?? c.outline;
    final name = !large
        ? WbType.pixel16
        : d.act.length <= 13
        ? WbType.pixel32
        : WbType.pixel32.withLineHeight(30);
    final body = Row(
      children: [
        const SizedBox(width: 32),
        Expanded(
          child: NaturalAndRest(
            start: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WbText(d.act, type: name, color: ink, maxLines: 2),
                  SizedBox(height: large ? 8 : 2),
                  WbText(
                    d.venue,
                    type: WbType.label11,
                    color: ink,
                    maxLines: 1,
                  ),
                  WbText(
                    large ? d.date : '${d.date} · ${d.category.word}',
                    type: WbType.label11,
                    color: ink,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            end: Padding(
              padding: EdgeInsets.only(left: 8, right: inks.trailing),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (d.going)
                    WbText(
                      d.goingWord.toUpperCase(),
                      type: WbType.pixel16,
                      color: ink,
                      align: TextAlign.end,
                    )
                  else if (d.rating != null && d.rating != 0)
                    WbText(
                      d.rating!.toStringAsFixed(1),
                      type: WbType.pixel16,
                      color: ink,
                    ),
                  if (large)
                    WbText(d.category.word, type: WbType.label11, color: ink),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),
      ],
    );
    Widget box(bool down, bool focused) => WbBox(
      style: WbBoxStyle(
        color: inks.face ?? (d.going ? c.content : cat),
        lines: flat
            ? const WbLines()
            : WbLines.all(WbLine(line, dashed: d.going)),
        radius: flat
            ? BorderRadius.zero
            : const BorderRadius.all(Radius.circular(WbRadius.band)),
        shadows: flat
            ? const []
            : down
            ? [
                WbShadow(
                  d.going ? c.sunkShade : WbInk.bandPrint,
                  2,
                  2,
                  inset: true,
                ),
              ]
            : d.going
            ? const []
            : [WbShadow(line, 0, 2)],
        clip: !flat,
        focusRing: focused ? c.focusRing : null,
      ),
      child: Stack(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (large ? 104 : 74) - (flat ? 0 : 2),
            ),
            child: Center(heightFactor: 1, child: body),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 32,
            child: WbBox(
              style: WbBoxStyle(
                // Not painted twice, which would show at the round corners.
                color: d.going || inks.face != null ? cat : null,
                lines: const WbLines(right: WbLine(WbInk.onBand, dashed: true)),
                pattern: const CheckerArt(WbInk.bandPrint),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 7),
              child: WbBox(
                style: WbBoxStyle(color: cat),
                child: SidewaysText(
                  d.serial,
                  type: WbType.label11,
                  color: WbInk.onBand,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 24,
            child: WbBox(
              style: WbBoxStyle(
                lines: const WbLines(left: WbLine(Color(0x00000000))),
                pattern: holesArt(
                  inks.hole ?? c.canvas,
                  d.going ? line : WbInk.onBand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Widget printed(bool down, bool focused) => Directionality(
      textDirection: TextDirection.ltr,
      child: box(down, focused),
    );
    if (onTap != null) {
      return Pressable(
        onTap: onTap,
        label: d.spoken,
        // Inside a slip there is nothing for it to move against.
        builder: (context, down, focused) =>
            Sunk(down: down && !flat, child: printed(down, focused)),
      );
    }
    return Semantics(
      container: true,
      label: d.spoken,
      excludeSemantics: true,
      child: printed(false, false),
    );
  }
}
