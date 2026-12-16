# wristband

A small late-nineties desktop for Flutter, in cream and lavender, with collectable wristbands as the only loud thing on it. 34 components, two modes, three pixel-friendly fonts, and every dot on a whole physical pixel.

![Three screens by day: a feed of nights, a show page and a year of nights](screenshots/screens-day.png)

![Three screens by night: explore, a profile and logging a night](screenshots/screens-night.png)

![Wristbands, buttons, chips, stars and pixel objects](screenshots/components.png)

## Install

You need Flutter 3.50.1 or newer.

```sh
flutter pub add wristband
```

There is nothing else to set up: the fonts come with the package.

## Use

Put a `WbTheme` near the top of your app. It works inside a Material, Cupertino or plain app.

```dart
import 'package:flutter/widgets.dart';
import 'package:wristband/wristband.dart';

void main() => runApp(
  WidgetsApp(
    color: WbColors.day.accent,
    builder: (context, _) => WbTheme.system(child: const HomePage()),
  ),
);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: WbTheme.of(context).canvas,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const WbAppBar(title: 'Last night'),
          const Padding(
            padding: EdgeInsets.all(WbSpace.s4),
            child: WbBand(
              WbBandData(
                act: 'Paper Lanterns',
                venue: 'Harbour Rooms, Lisbon',
                date: '12 DEC',
                category: WbCategory.music,
                serial: '0027',
                rating: 4.5,
              ),
            ),
          ),
          Center(
            child: WbButton(
              'Log a night',
              variant: WbButtonVariant.primary,
              icon: WbIcons.plus,
              onPressed: () {},
            ),
          ),
        ],
      ),
    ),
  );
}
```

Use `WbTheme(mode: WbMode.night, child: …)` to choose a mode yourself.

Text fields and `showWbDialog` need what any Flutter text field and dialog need: an `Overlay` and a `Navigator`, which an app with a `home` or routes has.

### Save a share card as a picture

```dart
final card = GlobalKey<WbShareCardState>();

WbShareCard(key: card, band: band, handle: '@noor', note: 'Would cry again.');

// While the card is on screen. A PNG of 1080 by 1920.
final png = await card.currentState!.toPng();
```

## What is inside

| Group | Components |
|---|---|
| The band | `WbBand` `WbBandStack` `WbNightCard` `WbSlip` `WbShareCard` `WbPass` `WbFacePicker` `WbStats` `WbYearGrid` |
| Pictures | `WbDitherPhoto` `WbNightPhoto` `WbStageFrame` |
| Windows | `WbWindow` `WbSheet` `WbAppBar` `WbTabBar` `WbDialog` `WbListRow` `WbScrollPane` |
| Controls | `WbButton` `WbIconButton` `WbSegmented` `WbToggle` `WbCheckbox` `WbChip` `WbField` `WbStarRating` |
| Data | `WbRatingBars` `WbBlockProgress` `WbAvatar` `WbAvatarRow` |
| Pixel art | `WbGrille` `WbSprite` `WbIcon` |

The [example](example/) shows all of them, with twelve whole screens.

## Good to know

- **Pixels.** Edges, dots and baselines snap to whole physical pixels, also at scales such as 2.625. Use `WbText` instead of `Text`, and `WbScrollController` for your own scrolling pages, to keep it that way.
- **Letters.** ChiKareGo2 has Western European letters only. A text with a letter it lacks is set in Departure Mono as a whole, and if that lacks it too, in the phone's own font.
- **Large text.** Text follows the phone's text size. Only the text printed on the share card, the serial on a band's edge and the words on a switch stay as they are.
- **Words.** Every word a component shows or speaks can be changed with a parameter.
- **Kinds of night.** Music, comedy, festival and theatre are ready to use. `WbCategory.music.named('Música')` translates one, and `WbCategory('Film', color: Color(0xFF9FC5FF))` makes your own. Choose light colours, because black text is printed on them.
- **Right to left.** Layouts mirror. Bands, stars, switches, segmented keys and the share card are drawn like printed objects and stay as they are.
- **Touch, keyboard, speech.** Touch areas are at least 44 by 44 under a `WbTheme`. Every control works with a keyboard and has a spoken label.

## Credits

- **ChiKareGo2** by Giles Booth. Its [gallery page](https://www.pentacom.jp/pentacom/bitfontmaker2/gallery/?id=3780) says "Creative Commons Attribution" and gives no version. **If you use this package, name the font and its author in your app too.**
- **Departure Mono** by Helena Zhang, SIL Open Font License 1.1.
- **Redaction 50** by the Redaction Project Authors, SIL Open Font License 1.1.
- **Pixelarticons** by Gerrit Halfmann, MIT.

The texts are in [licenses](licenses/), and Flutter adds them to the licence page of your app. The code of this package is under the [MIT licence](LICENSE).

## Working on this repo

Use Flutter 3.50.1, as set in `.fvmrc`. The approved design is in `design/`, and [docs/parity.md](https://github.com/LiquidatorCoder/wristband/blob/main/docs/parity.md) says how close each item is.

```sh
flutter test                              # behaviour
cd example && flutter test                # large text, labels, and on Windows the pictures
```
