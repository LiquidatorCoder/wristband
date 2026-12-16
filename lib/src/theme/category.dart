import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../foundation/js_math.dart';

/// The pictures that are painted when there is no photo.
enum WbScene {
  /// A band under light beams.
  stage,

  /// Someone behind the decks.
  booth,

  /// A guitar against a wall of amplifiers.
  amps,

  /// Hands up under confetti.
  hands,

  /// A microphone in a spotlight.
  mic,

  /// A stool with a glass of water.
  stool,

  /// A small room with lamps on the tables.
  tables,

  /// Tents at sunset.
  field,

  /// A big wheel at dusk.
  wheel,

  /// The main stage from the crowd.
  mainstage,

  /// Two actors in a spotlight.
  curtain,

  /// Two masks on a curtain.
  masks,

  /// The stage from the back row.
  seats,
}

/// A kind of night: a word and the colour that goes with it.
///
/// There are four to start with, in [defaults]. Translate one with [named], or
/// make your own. Two categories are the same when all their parts are, so use
/// the same one for all nights of a kind.
@immutable
class WbCategory {
  /// A kind of night called [word].
  ///
  /// Black text is printed on [color], so choose a light one.
  const WbCategory(
    this.word, {
    required this.color,
    this.scenes = WbScene.values,
  });

  /// Concerts and club nights.
  static const WbCategory music = WbCategory(
    'Music',
    color: Color(0xFFFF8FCB),
    scenes: [WbScene.stage, WbScene.booth, WbScene.amps, WbScene.hands],
  );

  /// Stand-up and comedy.
  static const WbCategory comedy = WbCategory(
    'Comedy',
    color: Color(0xFFFFDF75),
    scenes: [WbScene.mic, WbScene.stool, WbScene.tables],
  );

  /// Festivals.
  static const WbCategory festival = WbCategory(
    'Festival',
    color: Color(0xFF8FE0C4),
    scenes: [WbScene.field, WbScene.wheel, WbScene.mainstage],
  );

  /// Plays and musicals.
  static const WbCategory theatre = WbCategory(
    'Theatre',
    color: Color(0xFFF5826E),
    scenes: [WbScene.curtain, WbScene.masks, WbScene.seats],
  );

  /// The four kinds of the design.
  static const List<WbCategory> defaults = [music, comedy, festival, theatre];

  /// The word that is always printed beside the colour.
  final String word;

  /// The colour of the band. It is the same in Day and Night.
  final Color color;

  /// The scenes that can stand in for a photo. An empty list means all.
  final List<WbScene> scenes;

  /// The same kind with another [word], such as a translation.
  WbCategory named(String word) =>
      WbCategory(word, color: color, scenes: scenes);

  /// The scene for a show. The same [seed] always gives the same one.
  WbScene sceneFor(String seed) {
    final all = scenes.isEmpty ? WbScene.values : scenes;
    return all[seedOf(seed) % all.length];
  }

  @override
  bool operator ==(Object other) =>
      other is WbCategory &&
      other.word == word &&
      other.color == color &&
      listEquals(other.scenes, scenes);

  @override
  int get hashCode => Object.hash(word, color);
}
