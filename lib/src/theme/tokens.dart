import 'package:flutter/widgets.dart';

/// The four kinds of live night.
enum WbCategory {
  /// Concerts and club nights.
  music('Music', Color(0xFFFF8FCB)),

  /// Stand-up and comedy.
  comedy('Comedy', Color(0xFFFFDF75)),

  /// Festivals.
  festival('Festival', Color(0xFF8FE0C4)),

  /// Plays and musicals.
  theatre('Theatre', Color(0xFFF5826E));

  const WbCategory(this.word, this.color);

  /// The word that is always printed beside the colour.
  final String word;

  /// The colour of the band. It is the same in Day and Night.
  final Color color;
}

/// The colours that do not change between Day and Night.
abstract final class WbInk {
  /// The stage frame and the dark ink of a dithered picture.
  static const Color stage = Color(0xFF16132B);

  /// Text on [stage], and the light ink of a dithered picture.
  static const Color onStage = Color(0xFFF5EFE7);

  /// Small print on [stage].
  static const Color stageGlow = Color(0xFFB9B6FF);

  /// Print on a band.
  static const Color onBand = Color(0xFF000000);

  /// The dither on a band's tab.
  static const Color bandPrint = Color(0x33000000);

  /// The lamp of a switch that is off, and the lines on the stage frame.
  static const Color unlit = Color(0xFF6F6B80);

  /// The lamp of a switch that is on.
  static const Color led = Color(0xFF37E07F);
}

/// Distances between things, in logical pixels.
abstract final class WbSpace {
  /// Icon to label; gap inside a joined control.
  static const double s1 = 4;

  /// Between stacked bands; inside chips.
  static const double s2 = 8;

  /// Button padding; row padding.
  static const double s3 = 12;

  /// Screen margin; window padding.
  static const double s4 = 16;

  /// Between windows on a screen.
  static const double s6 = 24;

  /// Around the one big thing on a screen.
  static const double s8 = 32;
}

/// Corner radii, in logical pixels.
abstract final class WbRadius {
  /// Bands and inner boxes.
  static const double band = 2;

  /// Buttons, fields, chips and inner panels.
  static const double control = 4;

  /// Windows, the pass and the stage frame.
  static const double window = 6;
}

/// A hard shadow. It never blurs.
@immutable
class WbShadow {
  /// A shadow of [color], moved by [dx] and [dy].
  const WbShadow(this.color, this.dx, this.dy, {this.inset = false});

  /// The colour.
  final Color color;

  /// How far it moves right.
  final double dx;

  /// How far it moves down.
  final double dy;

  /// Whether it falls inside the box.
  final bool inset;

  @override
  bool operator ==(Object other) =>
      other is WbShadow &&
      other.color == color &&
      other.dx == dx &&
      other.dy == dy &&
      other.inset == inset;

  @override
  int get hashCode => Object.hash(color, dx, dy, inset);
}

/// The colours and bevels of one theme.
@immutable
class WbColors {
  const WbColors._({
    required this.canvas,
    required this.surface,
    required this.surfaceSunk,
    required this.content,
    required this.ink,
    required this.inkMuted,
    required this.outline,
    required this.bevelLight,
    required this.bevelShade,
    required this.sunkShade,
    required this.accentText,
    required this.title,
    required this.titleActive,
    required this.select,
    required this.onSelect,
    required this.dangerText,
    required this.liked,
    required this.scrim,
    required this.focusRing,
    required this.pop,
    required this.yearCell,
  });

  /// Cream and lavender, for planning.
  static const WbColors day = WbColors._(
    canvas: Color(0xFFDCD9F8),
    surface: Color(0xFFF5EFE7),
    surfaceSunk: Color(0xFFE3DBD0),
    content: Color(0xFFFDFDFD),
    ink: Color(0xFF000000),
    inkMuted: Color(0xFF5A5766),
    outline: Color(0xFF000000),
    bevelLight: Color(0xFFFFFFFF),
    bevelShade: Color(0xFFB9AFA3),
    sunkShade: Color(0xFFB9AFA3),
    accentText: Color(0xFF4238A6),
    title: Color(0xFF000000),
    titleActive: Color(0xFF4238A6),
    select: Color(0xFF000000),
    onSelect: Color(0xFFFFFFFF),
    dangerText: Color(0xFFA3142A),
    liked: Color(0xFFB8145A),
    scrim: Color(0xB316132B),
    focusRing: Color(0xFF4238A6),
    pop: Color(0x59000000),
    yearCell: Color(0xFFE3DBD0),
  );

  /// Dark, for the venue.
  static const WbColors night = WbColors._(
    canvas: Color(0xFF100E1A),
    surface: Color(0xFF2A2738),
    surfaceSunk: Color(0xFF1D1A28),
    content: Color(0xFF171522),
    ink: Color(0xFFF5EFE7),
    inkMuted: Color(0xFFB4AFC7),
    outline: Color(0xFF8F89AE),
    bevelLight: Color(0xFF4A455F),
    bevelShade: Color(0xFF15131F),
    sunkShade: Color(0xFF0B0A12),
    accentText: Color(0xFFB9B6FF),
    title: Color(0xFF423D59),
    titleActive: Color(0xFF6A63C4),
    select: Color(0xFFF5EFE7),
    onSelect: Color(0xFF100E1A),
    dangerText: Color(0xFFFF9DA8),
    liked: Color(0xFFFF8FB8),
    scrim: Color(0xB3000000),
    focusRing: Color(0xFFCECDFF),
    pop: Color(0xB3000000),
    yearCell: Color(0xFF2A2738),
  );

  /// The desktop behind every window.
  final Color canvas;

  /// Bars, tabs and buttons.
  final Color surface;

  /// Anything pushed below [surface].
  final Color surfaceSunk;

  /// The inside of a window.
  final Color content;

  /// Text and icons.
  final Color ink;

  /// Dates, venues, hints and placeholders.
  final Color inkMuted;

  /// The line around every object.
  final Color outline;

  /// Top and left bevel on [surface].
  final Color bevelLight;

  /// Bottom and right bevel on [surface].
  final Color bevelShade;

  /// Top and left shade inside a pressed object.
  final Color sunkShade;

  /// The primary button, block progress and selected switches.
  Color get accent => const Color(0xFF9896FF);

  /// Top and left bevel on [accent]; quiet bars in a chart.
  Color get accentLight => const Color(0xFFCECDFF);

  /// Bottom and right bevel on [accent].
  Color get accentShade => const Color(0xFF5B58B8);

  /// Text and icons on [accent]. Never white.
  Color get onAccent => const Color(0xFF000000);

  /// Links, and accent-coloured text.
  final Color accentText;

  /// The title bar of a window at rest.
  final Color title;

  /// Text on [title] and [titleActive].
  Color get onTitle => const Color(0xFFFFFFFF);

  /// The title bar of the one window that needs an answer.
  final Color titleActive;

  /// Fill of the selected row or chip.
  final Color select;

  /// Text on [select].
  final Color onSelect;

  /// Fill of a destructive button.
  Color get danger => const Color(0xFFF9CDD2);

  /// Text on [danger].
  Color get onDanger => const Color(0xFF5C0A16);

  /// Error text.
  final Color dangerText;

  /// The filled heart on something the person liked.
  final Color liked;

  /// The flat dark layer behind a sheet.
  final Color scrim;

  /// The keyboard focus ring.
  final Color focusRing;

  /// The colour of the hard shadow under dialogs and menus.
  final Color pop;

  /// An empty day in the year grid.
  final Color yearCell;

  /// Default buttons and tabs: a bevel and a heavy bottom edge.
  List<WbShadow> get raised => [
    WbShadow(bevelLight, 2, 2, inset: true),
    WbShadow(bevelShade, -2, -2, inset: true),
    WbShadow(outline, 0, 2),
  ];

  /// The primary button.
  List<WbShadow> get raisedAccent => [
    WbShadow(accentLight, 2, 2, inset: true),
    WbShadow(accentShade, -2, -2, inset: true),
    WbShadow(outline, 0, 2),
  ];

  /// Pressed buttons, the active tab and scroll tracks.
  List<WbShadow> get sunk => [WbShadow(sunkShade, 2, 2, inset: true)];

  /// The pressed primary button.
  List<WbShadow> get sunkAccent => [WbShadow(accentShade, 2, 2, inset: true)];

  /// Bands and chips: flat faces that can be pressed.
  List<WbShadow> get edge => [WbShadow(outline, 0, 2)];

  /// Dialogs and menus, the only things that float.
  List<WbShadow> get popShadow => [WbShadow(pop, 4, 4)];
}
