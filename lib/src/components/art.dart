import 'package:flutter/widgets.dart';

import '../foundation/cells.dart';
import '../foundation/patterns.dart';
import '../theme/theme.dart';

/// The icons from Pixelarticons, for actions.
enum WbIcons {
  /// The plus icon.
  plus,

  /// The close icon.
  close,

  /// The check icon.
  check,

  /// The search icon.
  search,

  /// The home icon.
  home,

  /// The calendar icon.
  calendar,

  /// The clock icon.
  clock,

  /// The map icon.
  map,

  /// The music icon.
  music,

  /// The heart icon.
  heart,

  /// The bookmark icon.
  bookmark,

  /// The upload icon.
  upload,

  /// The camera icon.
  camera,

  /// The image icon.
  image,

  /// The edit icon.
  edit,

  /// The trash icon.
  trash,

  /// The user icon.
  user,

  /// The users icon.
  users,

  /// The user plus icon.
  userPlus,

  /// The bulletlist icon.
  bulletlist,

  /// The notification icon.
  notification,

  /// The sliders icon.
  sliders,

  /// The more horizontal icon.
  moreHorizontal,

  /// The chevron left icon.
  chevronLeft,

  /// The chevron right icon.
  chevronRight,

  /// The chevron down icon.
  chevronDown,

  /// The arrow left icon.
  arrowLeft,

  /// The arrow right icon.
  arrowRight,

  /// The external link icon.
  externalLink,

  /// The download icon.
  download,

  /// The flag icon.
  flag,

  /// The lock icon.
  lock,

  /// The message icon.
  message,

  /// The undo icon.
  undo,

  /// The cellular signal 3 icon.
  cellularSignal3,

  /// The battery full icon.
  batteryFull,

  /// The link icon.
  link,

  /// The heart full icon.
  heartFull,
}

/// The coloured objects, for places and things.
enum WbSprites {
  /// A house: Home, and venues.
  home,

  /// A magnifying glass: Explore.
  lens,

  /// A wristband.
  band,

  /// A backstage pass: You.
  pass,

  /// A record: music.
  disc,

  /// A microphone: comedy.
  mic,

  /// A tent: festivals.
  tent,

  /// A mask: theatre.
  mask,

  /// A floppy disk: something to save.
  floppy,
}

/// A one-colour pixel icon for an action.
///
/// It takes the ink of the text around it. Draw it at 24 or 48 so each pixel
/// stays square. Give it a [label] when no text sits beside it.
class WbIcon extends StatelessWidget {
  /// Shows [icon].
  const WbIcon(this.icon, {this.size = 24, this.color, this.label, super.key});

  /// Which icon.
  final WbIcons icon;

  /// Width and height.
  final double size;

  /// The ink, or null for the ink around it.
  final Color? color;

  /// The spoken name.
  final String? label;

  @override
  Widget build(BuildContext context) => spokenImage(
    label,
    PixelArtBox(
      size: Size.square(size),
      art: IconArt(icon.name, color ?? WbInkScope.of(context)),
    ),
  );
}

/// A small coloured object on a 16 by 16 grid, for places and things.
///
/// Draw it at 32, 48 or 64 so each pixel stays square.
class WbSprite extends StatelessWidget {
  /// Shows [sprite].
  const WbSprite(this.sprite, {this.size = 32, this.label, super.key});

  /// Which object.
  final WbSprites sprite;

  /// Width and height.
  final double size;

  /// The spoken name.
  final String? label;

  @override
  Widget build(BuildContext context) => spokenImage(
    label,
    PixelArtBox(size: Size.square(size), art: SpriteArt(sprite.name)),
  );
}

/// Gives a picture a spoken name, when it has one.
Widget spokenImage(String? label, Widget child) =>
    label == null ? child : Semantics(image: true, label: label, child: child);
