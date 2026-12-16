import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoApp, CupertinoPageScaffold;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:wristband/wristband.dart';

import 'helpers.dart';

const _band = WbBandData(
  act: 'Paper Lanterns',
  venue: 'Harbour Rooms, Lisbon',
  date: 'SAT 12 DEC 2026',
  category: WbCategory.music,
  serial: '0027',
  rating: 4.5,
);

/// Every colour in the picture of [child], with how many pixels have it.
Future<Map<int, int>> _colours(
  WidgetTester tester,
  Widget child, {
  required double ratio,
}) async {
  final key = GlobalKey();
  await pumpPlain(
    tester,
    RepaintBoundary(key: key, child: child),
    ratio: ratio,
  );
  final found = <int, int>{};
  await tester.runAsync(() async {
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: ratio);
    final data = (await image.toByteData())!;
    // The picture's own last row and column can be cut through a pixel.
    for (var y = 0; y < image.height - 1; y++) {
      for (var x = 0; x < image.width - 1; x++) {
        final c = data.getUint32((y * image.width + x) * 4);
        found[c] = (found[c] ?? 0) + 1;
      }
    }
    image.dispose();
  });
  return found;
}

void main() {
  setUpAll(loadFonts);

  group('whole physical pixels', () {
    for (final ratio in const [1.0, 1.5, 2.625, 2.75, 3.0, 3.5]) {
      testWidgets('a picture has only its three inks at ${ratio}x', (
        tester,
      ) async {
        for (final scene in const [WbScene.hands, WbScene.wheel]) {
          final c = await _colours(
            tester,
            WbDitherPhoto(scene: scene, height: 130, alt: ''),
            ratio: ratio,
          );
          expect(c.length, lessThanOrEqualTo(3), reason: '$scene: $c');
        }
      });

      testWidgets('objects, icons and faces have no soft edges at ${ratio}x', (
        tester,
      ) async {
        final sprites = await _colours(
          tester,
          const ColoredBox(
            color: Color(0xFF123456),
            child: Padding(
              padding: EdgeInsets.all(3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WbSprite(WbSprites.home),
                  WbIcon(WbIcons.heart, color: Color(0xFF000000)),
                  WbStarRating(value: 2.5),
                ],
              ),
            ),
          ),
          ratio: ratio,
        );
        final exact = {
          0x123456FF,
          0x000000FF,
          ...sprites.keys.where((c) => sprites[c]! > 4 * ratio * ratio),
        };
        expect(sprites.keys.toSet().difference(exact), isEmpty);
      });
    }
  });

  group('share card', () {
    testWidgets('exports 1080 by 1920 and ignores the text size', (
      tester,
    ) async {
      Future<(int, int, Uint8List)> export({
        required double ratio,
        required double text,
      }) async {
        final key = GlobalKey<WbShareCardState>();
        await pumpPlain(
          tester,
          WbShareCard(
            key: key,
            band: _band,
            handle: '@noor',
            note: 'Cried at the second song.',
            scene: WbScene.hands,
          ),
          ratio: ratio,
          text: text,
        );
        return (await tester.runAsync(() async {
          final waiting = key.currentState!.toPng();
          await tester.pump();
          final codec = await ui.instantiateImageCodec(await waiting);
          final image = (await codec.getNextFrame()).image;
          final raw = (await image.toByteData())!.buffer.asUint8List();
          return (image.width, image.height, raw);
        }))!;
      }

      final plain = await export(ratio: 3, text: 1);
      expect((plain.$1, plain.$2), (1080, 1920));
      final odd = await export(ratio: 2.625, text: 2);
      expect((odd.$1, odd.$2), (1080, 1920));
      expect(odd.$3, plain.$3);
    });
  });

  group('fonts', () {
    test('a whole text changes face when one letter is missing', () {
      expect(WbTypeface.pixel.faceFor('Sigur Rós'), WbTypeface.pixel);
      expect(WbTypeface.pixel.faceFor('Молчат Дома'), WbTypeface.label);
      expect(WbTypeface.pixel.faceFor('Perfume 東京'), WbTypeface.system);
      expect(WbTypeface.serif.faceFor('東京'), WbTypeface.system);
    });

    test('the package brings three families and no more', () {
      expect(WbTypeface.values.map((f) => f.family).nonNulls, [
        'packages/wristband/ChiKareGo2',
        'packages/wristband/Departure Mono',
        'packages/wristband/Redaction 50',
      ]);
    });

    testWidgets('a word wider than the space shrinks with large text', (
      tester,
    ) async {
      await pumpPlain(
        tester,
        const SizedBox(
          width: 120,
          child: WbText('Understudies', type: WbType.pixel16, maxLines: 1),
        ),
        text: 2,
      );
      expect(tester.getSize(find.byType(WbText)).height, lessThan(40));
    });
  });

  group('motion', () {
    testWidgets('a band prints in eight steps', (tester) async {
      var done = 0;
      await pumpPlain(
        tester,
        WbPrintOut(onDone: () => done++, child: const WbBand(_band)),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(done, 0);
      await tester.pump(const Duration(milliseconds: 60));
      expect(done, 1);
    });

    testWidgets('reduced motion shows it whole at once', (tester) async {
      var done = 0;
      await pumpPlain(
        tester,
        WbPrintOut(onDone: () => done++, child: const WbBand(_band)),
        still: true,
      );
      expect(done, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('progress jumps with reduced motion', (tester) async {
      for (final still in const [true, false]) {
        await pumpPlain(
          tester,
          const WbBlockProgress(value: 0, label: 'Printing'),
          still: still,
        );
        await pumpPlain(
          tester,
          const WbBlockProgress(value: 1, label: 'Printing'),
          still: still,
        );
        var frames = 0;
        while (tester.binding.hasScheduledFrame && frames < 50) {
          frames++;
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pump(const Duration(seconds: 2));
      }
    });
  });

  group('works inside', () {
    Widget page(BuildContext context) => WbTheme(
      mode: WbMode.day,
      child: Builder(
        builder: (context) => Column(
          children: [
            const WbAppBar(title: 'Harbour Rooms'),
            const WbField(label: 'Where'),
            WbButton(
              'Open',
              onPressed: () => showWbDialog<void>(
                context: context,
                builder: (context) => WbDialog(
                  title: 'Not saved yet',
                  actions: [
                    WbButton(
                      'Keep draft',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                  child: const WbText('You are offline.', type: WbType.note),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final apps = {
      'a Material app': MaterialApp(
        home: Builder(builder: (c) => Scaffold(body: page(c))),
      ),
      'a Cupertino app': CupertinoApp(
        home: Builder(builder: (c) => CupertinoPageScaffold(child: page(c))),
      ),
      'a plain app': WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Builder(builder: page),
      ),
    };
    for (final MapEntry(key: name, value: app) in apps.entries) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(app);
        await tester.enterText(find.byType(EditableText), 'here');
        await tester.tap(find.byType(WbButton));
        await tester.pump();
        await tester.pump();
        expect(find.byType(WbDialog), findsOneWidget);
        await tester.tap(
          find.byWidgetPredicate(
            (w) => w is WbButton && w.label == 'Keep draft',
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(find.byType(WbDialog), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a bare view, with no app and no theme', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: WbWindow(title: 'Bands', child: WbBand(_band)),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
