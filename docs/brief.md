# Brief: the wristband Flutter package

Build `wristband`, a Flutter design system package that can be published on pub.dev. It is a pixel-exact port of the approved web design in `design/`. It will be used by an app called "So I went to", a diary for live nights, but the app itself is not part of this repo.

## Decided by the owner

- Package name `wristband`, at the root of this repo. The repo is private until release.
- Flutter **3.50.1** (Dart 3.14.0), pinned for development and CI. Newer patch releases exist; do not move to them. The package's own lower bound is Flutter 3.50.1.
- All 34 components listed below are in the package. App wording such as "So I went to" and "wristband" on the share card are parameters with those defaults.
- Exactly three font families: ChiKareGo2, Departure Mono, Redaction 50. Never add a fourth.
- ChiKareGo2 ships in the package with credit to Giles Booth. Its gallery page says "Creative Commons Attribution" and gives no version. Say exactly that, and link https://www.pentacom.jp/pentacom/bitfontmaker2/gallery/?id=3780. Do not claim a version.
- Nobody but the owner publishes to pub.dev or merges. Prepare, run `flutter pub publish --dry-run`, and stop there.

## Where the truth is

| Path | What it is |
|---|---|
| `design/reference/{day,night}/{1x,2x,3x}/*.png` | The approved result. 34 components and 12 whole phone screens |
| `design/reference/layout.json` | Every element's box in logical pixels, plus font, line height and colour of text. Day theme. Coordinates are relative to the picture's top left |
| `design/test-*.html` | The live pages those pictures came from. `a` is bands and pictures, `b` windows, `c` controls, data and pixel art, `scr` the screens. Open them to inspect states such as pressed, focus and hover. They load React from a CDN |
| `design/project/tokens.json` | Colours for Day and Night, shadows, spacing, radius, type |
| `design/project/README.md` | The written design rules |
| `design/project/components/*/README.md` | What each component is for, its props and its limits |
| `design/project/components/index.d.ts` | The props |
| `design/src/bundle.src.js`, `design/project/components/bundle.css` | How each component is drawn |
| `design/src/sprites.mjs`, `design/up/*.svg` | Pixel objects and icons |
| `design/src/previews.mjs` | The exact sample data in every picture |

If two of these disagree, the reference picture wins. Report the disagreement.

`design/` is reference material: do not edit it, and keep it out of the published package with `.pubignore`.

Components: Band, BandStack, NightCard, Slip, ShareCard, Pass, FacePicker, Stats, YearGrid, DitherPhoto, NightPhoto, StageFrame, Window, Sheet, AppBar, TabBar, Dialog, ListRow, ScrollPane, Button, IconButton, Segmented, Toggle, Checkbox, Chip, Field, StarRating, RatingBars, BlockProgress, Avatar, AvatarRow, Grille, Sprite, Icon.

## Defaults, change them only with a reason

- Prefix public classes with `Wb` (`WbButton`, `WbBand`), because `Icon`, `AppBar`, `Dialog`, `Checkbox` and others clash with Flutter's names.
- Build on `package:flutter/widgets.dart`, not restyled Material. The package must work inside a Material, Cupertino or plain app.
- A `WbTheme` carries Day and Night values. Bands, the stage frame and dithered pictures look the same in both.
- No runtime dependency beyond Flutter unless one clearly earns its place. Icons and objects can be drawn from path or grid data.
- Components take data and callbacks. No networking, no storage, no state management package.

## What "pixel exact" means here

1. Build an `example/` gallery app with every component and the 12 screens, using the sample data from `previews.mjs`.
2. Write a comparison tool that renders each item in Flutter at 1x, 2x and 3x, in Day and Night, and compares it with the matching reference picture.
3. Boxes, positions, borders, bevels and colours must match exactly. Flat areas must have the exact colour values.
4. Text must wrap at the same words and sit on the same pixels. Small differences are allowed only in the soft edge pixels of letters, because Flutter and Chrome draw glyph edges differently.
5. DitherPhoto scenes, avatar faces, barcodes, sprites and icons are deterministic, so they must match dot for dot.
6. Write the result for every item to `docs/parity.md`: share of differing pixels, and a reason for anything that is not exact. Never raise a threshold to make an item pass without saying so there.

The only planned exception is the stand-in "real photo" in NightPhoto, which has random grain. Compare its layout only.

## Traps

- Flutter does not place text in a line the way CSS does. Set the line height with even leading and check baselines against the pictures.
- The fonts are drawn on grids: ChiKareGo2 at 16, 32, 48; Departure Mono at 11 and 14; Redaction 50 at 20 and 40. Text that starts on a fraction of a pixel looks blurred, so snap it.
- Some Android phones have scale factors such as 2.625. Edges, dither dots and sprites must still snap to whole physical pixels with no seams and no smoothing.
- The seeded random and hash functions in `bundle.src.js` use 32-bit JavaScript integers. Dart integers are 64-bit on phones and doubles on the web. Make both give the same result, and test it.
- Some CSS text uses balanced wrapping, which Flutter does not have.
- Fonts in a package are addressed as `packages/wristband/<family>`. Widget tests draw boxes instead of letters until the fonts are loaded.
- This repo is developed on Windows and checked on Linux. Letter edges can differ between them, so pick one system for golden pictures and say which.

## Behaviour and accessibility

- Touch targets at least 44 by 44, even where the drawn object is smaller, such as the window close button.
- Presses are instant: move down 2px and swap the bevel. Motion runs in steps, not smooth curves. Respect the system's reduced motion setting.
- Keyboard focus shows the focus ring. Every control works with a keyboard and has a spoken label; the star rating is an adjustable value, and the year grid reads its totals by category.
- App text follows the phone's text size without overflowing at 200%. Text printed on the share card does not scale.
- ChiKareGo2 covers Western European letters only. If a string has a letter it lacks, set the whole string in Departure Mono, and if that lacks it too, in the phone's own font. Never mix inside a word.
- ShareCard can be exported to a PNG.

## Finished means

- All 34 components and the 12 example screens are built, and `docs/parity.md` covers every one.
- `dart format`, `flutter analyze` and `flutter test` pass on Flutter 3.50.1. GitHub Actions runs them on each pull request.
- Every public class and member has a doc comment. README has pictures, install steps and a short usage example. CHANGELOG, LICENSE and the third-party licence texts are in place.
- `flutter pub publish --dry-run` has no warnings, and `pana` results are reported.
- The work is in a pull request, left open for the owner.
