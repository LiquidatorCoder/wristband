import 'package:flutter/widgets.dart';
import 'package:wristband/wristband.dart';

import 'demo.dart';
import 'samples.dart';

void _nothing() {}

/// One entry of the gallery. The name is also the name of its picture.
class GalleryItem {
  const GalleryItem(this.name, this.group, this.build);

  final String name;
  final String group;
  final WidgetBuilder build;
}

/// Every component with the sample data of the approved design.
final List<GalleryItem> galleryItems = [
  GalleryItem(
    'Band',
    'The band',
    (_) => demoGrid([
      WbBand(Samples.lanternsFull, large: true),
      WbBand(Samples.dev.copyWith(date: 'THU 3 DEC 2026'), large: true),
      const WbBand(Samples.salt),
      const WbBand(Samples.understudies),
      const WbBand(Samples.marigold),
      const WbBand(Samples.kite),
    ]),
  ),
  GalleryItem(
    'DitherPhoto',
    'Pictures',
    (_) => demoGrid([
      for (final (scene, alt) in const [
        (WbScene.stage, 'Band on stage under light beams'),
        (WbScene.booth, 'Someone behind the decks'),
        (WbScene.amps, 'A guitar against a wall of amplifiers'),
        (WbScene.hands, 'Hands up under confetti'),
        (WbScene.mic, 'Microphone in a spotlight'),
        (WbScene.stool, 'A stool with a glass of water'),
        (WbScene.tables, 'A small room with lamps on the tables'),
        (WbScene.field, 'Tents at sunset'),
        (WbScene.wheel, 'A big wheel at dusk'),
        (WbScene.mainstage, 'The main stage from the crowd'),
        (WbScene.curtain, 'Two actors in a spotlight'),
        (WbScene.masks, 'Two masks on a curtain'),
        (WbScene.seats, 'The stage from the back row'),
      ])
        WbDitherPhoto(
          height: 130,
          category: scene.category,
          scene: scene,
          seed: scene.name,
          alt: alt,
        ),
    ]),
  ),
  GalleryItem(
    'Button',
    'Controls',
    (_) => demoRow(const [
      WbButton(
        'Log last night',
        variant: WbButtonVariant.primary,
        icon: WbIcons.plus,
        onPressed: _nothing,
      ),
      WbButton('Share', icon: WbIcons.upload, onPressed: _nothing),
      WbButton('Pressed', pressed: true, onPressed: _nothing),
      WbButton(
        'Delete band',
        variant: WbButtonVariant.danger,
        icon: WbIcons.trash,
        onPressed: _nothing,
      ),
      WbButton('Pick a show first', onPressed: null),
    ]),
  ),
  GalleryItem(
    'Icon',
    'Pixel art',
    (_) => demoRow([for (final i in WbIcons.values) WbIcon(i, label: i.name)]),
  ),
  GalleryItem(
    'Sprite',
    'Pixel art',
    (_) => demoRow([
      for (final s in WbSprites.values) WbSprite(s, size: 48, label: s.name),
    ]),
  ),
];
