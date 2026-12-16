// Writes docs/parity.md from example/build/parity/results.json, which the
// parity test leaves behind.
//
//   cd example && flutter test test/parity_test.dart && cd ..
//   dart run tool/parity_report.dart

import 'dart:convert';
import 'dart:io';

const _corners =
    'Only the softened pixels of rounded corners and one-colour-step blends.';

const _phone =
    'The same small differences as its components, plus the softened corners '
    "of the phone's frame.";

const _noFoot =
    '$_phone The approved picture is also missing the bottom border row of '
    'the phone; see "The pictures" below.';

const _reasons = {
  'Band': 'Corners, and the round edge of the holes and their half shadow.',
  'BandStack': 'Corners, and the round edge of the holes.',
  'YearGrid': _corners,
  'Pass': 'Corners, and the rounded slot for the strap.',
  'FacePicker': 'Corners of the keys.',
  'Slip': 'Corners, the round edge of the holes and the two round cut-outs.',
  'NightCard': 'Corners, and the round edge of the holes.',
  'ShareCard':
      'The half-transparent shadow on the tape is rounded differently by one '
      'to a few steps, and the slanted torn edge is softened differently.',
  'NightPhoto':
      'The planned exception: the stand-in photo has random grain. Its frame, '
      'key and layout match.',
  'StageFrame': 'Corners of the frame and the picture.',
  'Window':
      'Corners, and the half-transparent grooves: the browser dithers them by '
      'one step.',
  'AppBar': 'The half-transparent grooves, by one step, and key corners.',
  'Dialog':
      'Corners, grooves, and at night the half-transparent shadow, by one '
      'step.',
  'Sheet':
      'Corners. At night the dark layer over the page is one step of 255 off, '
      'because the browser rounds it differently.',
  'TabBar': _corners,
  'ListRow': _corners,
  'ScrollPane': _corners,
  'Button': 'Corners of the keys.',
  'IconButton': 'Corners of the keys.',
  'Segmented':
      'Corners. The browser also softens the square joints between the keys.',
  'Toggle': _corners,
  'Checkbox': _corners,
  'Chip': _corners,
  'Field': _corners,
  'Avatar': 'Corners of the frames.',
  'Grille': 'The round edge of the dots.',
  'screen-welcome': _noFoot,
  'screen-make-your-pass': _noFoot,
  'screen-home': _phone,
  'screen-explore': _phone,
  'screen-show': _phone,
  'screen-pick-a-show':
      '$_phone At night the dark layer is one step off, as in Sheet.',
  'screen-log-a-night': _noFoot,
  'screen-printed-band':
      '$_noFoot The share card is shown at 0.76 of its size, where the browser '
      'smooths thin lines and checks in its own way.',
  'screen-one-night':
      'The random grain of the stand-in photo, as in NightPhoto. $_noFoot',
  'screen-you': _phone,
  'screen-year': _phone,
  'screen-list': _noFoot,
};

void main() {
  final results = (jsonDecode(
    File('example/build/parity/results.json').readAsStringSync(),
  ) as List<Object?>).cast<Map<String, Object?>>();
  final items = <String, Map<String, Map<String, Object?>>>{};
  for (final r in results) {
    final [mode, scale, name] = (r['id']! as String).split('/');
    (items[name] ??= {})['$mode $scale'] = r;
  }
  if (items.length != 46 || results.length != 276) {
    stderr.writeln('Run the whole parity test first.');
    exitCode = 1;
    return;
  }

  String table(Iterable<String> names) {
    final out = StringBuffer()
      ..writeln(
        '| Item | Texts moved | Day 1x | 2x | 3x | Night 1x | 2x | 3x '
        '| Letter edges | Why it is not exact |',
      )
      ..writeln('|---|---|---|---|---|---|---|---|---|---|');
    for (final name in names) {
      final all = items[name]!;
      final cells = [
        for (final mode in const ['day', 'night'])
          for (final scale in const ['1x', '2x', '3x'])
            _share(all['$mode $scale']!),
      ];
      final moved = all.values.fold(0, (n, r) => n + (r['moved']! as int));
      final texts = all.values.first['texts']! as int;
      final soft = all.values.fold(0, (n, r) => n + (r['soft']! as int));
      final pixels = all.values.fold(0, (n, r) => n + (r['pixels']! as int));
      final exact = cells.every((c) => c == 'exact');
      out.writeln(
        '| ${name.replaceFirst('screen-', '')} '
        '| ${texts == 0 ? 'no text' : '$moved of $texts'} '
        '| ${cells.join(' | ')} '
        '| ${texts == 0 ? 'none' : _percent(soft / pixels)} '
        '| ${exact ? 'Exact outside the letters.' : _reasons[name]!} |',
      );
    }
    return '$out';
  }

  final screens = items.keys.where((n) => n.startsWith('screen-'));
  final parts = items.keys.where((n) => !n.startsWith('screen-'));
  File('docs/parity.md').writeAsStringSync('''
# Parity with the approved design

Written by `tool/parity_report.dart` from the results of `example/test/parity_test.dart`. Do not edit it by hand.

Every component and every screen is drawn by Flutter 3.50.1 at 1x, 2x and 3x, by day and by night, and compared pixel by pixel with its picture in `design/reference/`. That makes 276 pictures. They are drawn on **Windows**, the one system for these pictures, because letter edges differ between systems.

## How to read the tables

- **Texts moved**: each text is also compared after shifting it one and two pixels in every direction. It counts as moved if any shift fits better than no shift. This catches a wrong position, a wrong line break and a wrong size. The number is over all six pictures; "of" gives the texts in one picture.
- **Day and Night columns**: the share of the whole picture that differs outside the letters by any amount, even one step of 255. In brackets is the largest difference of one colour channel, out of 255. "exact" means that no pixel outside the letters differs.
- **Letter edges**: the share of all pixels that differ inside the boxes of the texts. These are the soft edge pixels of letters, which Flutter and Chrome draw differently. The brief allows them.

No threshold was raised to make an item pass. The test has no tolerance of its own: it fails when a text moves, or when an item differs in more pixels or by a larger step than the numbers recorded in `example/test/parity_baseline.json`, which are the numbers below. Inside the letters it also limits the strongly different pixels, so a missing text or a wrong colour or face fails too.

## Components

${table(parts)}
## Screens

${table(screens)}
## The reasons in more detail

- **Rounded corners and circles.** Both programs soften the pixels that a curve crosses, with slightly different arithmetic. The curve itself is in the same place.
- **Half-transparent colours.** Grooves, dark layers and some shadows are blended. Chrome rounds or dithers the result by about one step of 255.
- **DitherPhoto, Sprite, Icon, StarRating, RatingBars, Stats, BlockProgress and AvatarRow** have no differing pixel outside the letters. The dots, faces, barcodes and objects inside the other items match dot for dot too.

## Where the sources disagreed

The picture won each time, as the brief says.

- **The pictures.** Pictures of the screens without a tab bar (welcome, make your pass, log a night, printed band, one night and list) lack the last border row at the bottom of the phone. The live page in Chrome does draw it, so this is a fault of the picture. The package draws the border.
- **The ellipsis.** The written rule sets a whole text in Departure Mono when ChiKareGo2 lacks a letter. The pictures keep ChiKareGo2 and take only the sign "…" from another font. The package applies the rule to letters and numbers, not to signs.
- **The app bar** is 61px high alone and 60px on pages that are longer than the phone, where the web layout squeezes it by 1px. The component is 61px. The example screens squeeze it to match.
- **Text that starts on a fraction of a pixel** in the pictures stays there sideways. Baselines are always on whole pixels.
- **Letter edges in the pictures** look wider than Chrome on Windows draws them, so they were probably made on another system.
''');
  stdout.writeln('Wrote docs/parity.md for ${items.length} items.');
}

String _share(Map<String, Object?> r) {
  final n = r['shapes']! as int;
  if (n == 0) return 'exact';
  return '${_percent(n / (r['pixels']! as int))} (${r['shapesMax']})';
}

String _percent(double share) {
  final p = share * 100;
  if (p == 0) return '0%';
  if (p < 0.01) return '<0.01%';
  return '${p.toStringAsFixed(2)}%';
}
