import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';

import 'helpers.dart';

const _band = WbBandData(
  act: 'Kite Season',
  venue: 'The Old Baths',
  date: '8 NOV',
  category: WbCategory.music,
  serial: '0024',
  rating: 4,
);

/// A photo that arrives, or fails, when the test says so.
class _Late extends ImageProvider<_Late> {
  final Completer<ImageInfo> _done = Completer();

  void arrive(ui.Image image) => _done.complete(ImageInfo(image: image));

  void fail() => _done.completeError(StateError('no photo'));

  @override
  Future<_Late> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Late key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_done.future);
}

Future<ui.Image> _white() {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  return recorder.endRecording().toImage(40, 40);
}

void main() {
  setUpAll(loadFonts);

  double moved(WidgetTester tester, Finder at) => tester
      .widget<Transform>(
        find.descendant(of: at, matching: find.byType(Transform)).first,
      )
      .transform
      .getTranslation()
      .y;

  testWidgets('a band that opens something sinks under a finger', (
    tester,
  ) async {
    await pumpPlain(
      tester,
      SizedBox(width: 320, child: WbBand(_band, onTap: () {})),
    );
    expect(moved(tester, find.byType(WbBand)), 0);
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(WbBand)),
    );
    await tester.pump();
    expect(moved(tester, find.byType(WbBand)), 2);
    await finger.up();
    await tester.pump();
    expect(moved(tester, find.byType(WbBand)), 0);
  });

  testWidgets('the right mouse button presses nothing', (tester) async {
    await pumpPlain(tester, WbButton('Log', onPressed: () {}));
    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(WbButton)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pump();
    expect(moved(tester, find.byType(WbButton)), 0);
    await mouse.up();
  });

  testWidgets('a switch and a tick box look switched off when they are', (
    tester,
  ) async {
    Color? ink(String words) => tester
        .widget<WbText>(
          find.byWidgetPredicate((w) => w is WbText && w.text == words),
        )
        .color;
    await pumpPlain(
      tester,
      Column(
        children: [
          const WbToggle(label: 'Email', value: true, onChanged: null),
          const WbCheckbox(label: 'Free', value: true, onChanged: null),
          WbToggle(label: 'Push', value: true, onChanged: (_) {}),
        ],
      ),
    );
    expect(ink('Email'), WbColors.day.inkMuted);
    expect(ink('Free'), WbColors.day.inkMuted);
    expect(ink('Push'), WbColors.day.ink);
  });

  testWidgets('a finger slides over the stars, and off them to nothing', (
    tester,
  ) async {
    var value = 0.0;
    await pumpPlain(
      tester,
      Padding(
        padding: const EdgeInsets.only(left: 80),
        child: StatefulBuilder(
          builder: (context, set) => WbStarRating(
            value: value,
            onChanged: (v) => set(() => value = v),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(WbStarRating));
    final finger = await tester.startGesture(
      box.centerLeft + const Offset(4, 0),
    );
    await finger.moveTo(box.centerLeft + const Offset(40, 0));
    await finger.moveTo(box.centerLeft + const Offset(125, 0));
    await tester.pump();
    expect(value, 4);
    await finger.moveTo(box.centerLeft - const Offset(30, 0));
    await tester.pump();
    expect(value, 0);
    await finger.up();
  });

  testWidgets('the track of a scroll pane moves it by a page', (tester) async {
    final scroll = WbScrollController();
    addTearDown(scroll.dispose);
    await pumpPlain(
      tester,
      WbScrollPane(
        height: 200,
        label: 'Setlist',
        controller: scroll,
        child: const SizedBox(height: 1000),
      ),
    );
    await tester.pump();
    final box = tester.getRect(find.byType(WbScrollPane));
    await tester.tapAt(box.bottomRight - const Offset(10, 30));
    await tester.pump();
    expect(scroll.offset, 152);
    await tester.tapAt(box.topRight + const Offset(-10, 23));
    await tester.pump();
    expect(scroll.offset, 0);
  });

  group('fields', () {
    testWidgets('keep the cursor when the app tidies the text', (tester) async {
      var value = 'nor';
      await pumpPlain(
        tester,
        StatefulBuilder(
          builder: (context, set) => WbField(
            label: 'Handle',
            value: value,
            onChanged: (v) => set(() => value = '@${v.replaceAll('@', '')}'),
          ),
        ),
      );
      await tester.tap(find.byType(WbField));
      await tester.pump();
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'noor',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      await tester.pump();
      final now = tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .value;
      expect(now.text, '@noor');
      expect(now.selection, const TextSelection.collapsed(offset: 4));
    });

    testWidgets('are skipped by the keyboard when switched off', (
      tester,
    ) async {
      await pumpPlain(
        tester,
        const Column(
          children: [
            WbField(label: 'Off', enabled: false),
            WbField(label: 'On'),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final all = tester.widgetList<EditableText>(find.byType(EditableText));
      expect(all.first.focusNode.hasFocus, isFalse);
      expect(all.last.focusNode.hasFocus, isTrue);
    });
  });

  testWidgets('Escape closes a sheet, and a dialog only when allowed', (
    tester,
  ) async {
    await pumpPlain(tester, const SizedBox(width: 10, height: 10));
    final page = tester.element(find.byType(SizedBox).last);
    Widget dialog(BuildContext _) => const WbDialog(
      title: 'Not saved yet',
      actions: [],
      child: SizedBox(height: 20),
    );
    Future<void> escape() async {
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }

    unawaited(
      showWbSheet<void>(
        context: page,
        builder: (_) => const WbSheet(title: 'Pick', child: SizedBox()),
      ),
    );
    await escape();
    expect(find.byType(WbSheet), findsNothing);

    unawaited(showWbDialog<void>(context: page, builder: dialog));
    await escape();
    expect(find.byType(WbDialog), findsOneWidget);
    Navigator.of(page, rootNavigator: true).pop();
    await tester.pumpAndSettle();

    unawaited(
      showWbDialog<void>(context: page, dismissible: true, builder: dialog),
    );
    await escape();
    expect(find.byType(WbDialog), findsNothing);
  });

  testWidgets('a night card shows a photo that came without a note', (
    tester,
  ) async {
    Widget card(ImageProvider? photo) => SizedBox(
      width: 340,
      child: WbNightCard(
        name: 'Noor',
        handle: '@noor',
        when: 'last night',
        band: _band,
        onLike: () {},
        onReply: () {},
        photo: photo,
      ),
    );
    await pumpPlain(tester, card(null));
    expect(find.byType(WbDitherPhoto), findsNothing);
    await pumpPlain(tester, card(_Late()));
    expect(find.byType(WbDitherPhoto), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('a share card', () {
    Future<(bool, Uint8List)> export(
      WidgetTester tester,
      void Function(_Late) then,
    ) async {
      final photo = _Late();
      final key = GlobalKey<WbShareCardState>();
      await pumpPlain(
        tester,
        WbShareCard(key: key, band: _band, handle: '@noor', image: photo),
      );
      return (await tester.runAsync(() async {
        var done = false;
        final waiting = key.currentState!.toPng().whenComplete(
          () => done = true,
        );
        for (var i = 0; i < 5; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
          await tester.pump();
        }
        final early = done;
        then(photo);
        while (!done) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
          await tester.pump();
        }
        final codec = await ui.instantiateImageCodec(await waiting);
        final image = (await codec.getNextFrame()).image;
        final raw = (await image.toByteData())!;
        // The middle of the picture.
        final at = (500 * image.width + 540) * 4;
        return (early, raw.buffer.asUint8List(at, 3));
      }))!;
    }

    testWidgets('waits for its photo', (tester) async {
      final white = (await tester.runAsync(_white))!;
      final (early, dot) = await export(tester, (p) => p.arrive(white));
      expect(early, isFalse);
      expect(dot, [0xF5, 0xEF, 0xE7]);
    });

    testWidgets('does not wait for ever when the photo fails', (tester) async {
      final (early, _) = await export(tester, (p) => p.fail());
      expect(early, isFalse);
    });
  });
}
