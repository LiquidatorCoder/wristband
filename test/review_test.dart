import 'package:flutter/semantics.dart';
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

void main() {
  setUpAll(loadFonts);

  group('WbScrollController', () {
    testWidgets('comes to rest at an end between two pixels', (tester) async {
      for (final ratio in const [1.0, 2.625, 3.0]) {
        final scroll = WbScrollController();
        addTearDown(scroll.dispose);
        await pumpPlain(
          tester,
          SizedBox(
            height: 400,
            child: ListView(
              key: ValueKey(ratio),
              controller: scroll,
              physics: const BouncingScrollPhysics(),
              children: const [SizedBox(height: 500.3)],
            ),
          ),
          ratio: ratio,
        );
        await tester.fling(find.byType(ListView), const Offset(0, -200), 2000);
        await tester.pumpAndSettle();
        expect(scroll.position.outOfRange, isFalse);
        final physical = scroll.offset * ratio;
        expect(physical, closeTo(physical.roundToDouble(), 1e-6));
        await tester.fling(find.byType(ListView), const Offset(0, 200), 2000);
        await tester.pumpAndSettle();
        expect(scroll.offset, 0);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('jumps to whole pixels', (tester) async {
      final scroll = WbScrollController();
      addTearDown(scroll.dispose);
      await pumpPlain(
        tester,
        SingleChildScrollView(
          controller: scroll,
          child: const SizedBox(height: 3000),
        ),
        ratio: 2.625,
      );
      scroll.jumpTo(33.3);
      final physical = scroll.offset * 2.625;
      expect(physical, closeTo(physical.roundToDouble(), 1e-6));
    });
  });

  testWidgets('a text that was never laid out can change colour', (
    tester,
  ) async {
    Widget at(WbMode mode) => Directionality(
      textDirection: TextDirection.ltr,
      child: WbTheme(
        mode: mode,
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              maintainState: true,
              builder: (c) => Builder(
                builder: (c) => const WbText('below', type: WbType.pixel16),
              ),
            ),
            OverlayEntry(opaque: true, builder: (_) => const SizedBox()),
          ],
        ),
      ),
    );
    await tester.pumpWidget(at(WbMode.day));
    await tester.pumpWidget(at(WbMode.night));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a collapsed button does not break touches near it', (
    tester,
  ) async {
    await pumpPlain(
      tester,
      Padding(
        padding: const EdgeInsets.all(60),
        child: SizedBox(height: 0, child: WbButton('Log', onPressed: () {})),
      ),
    );
    await tester.tapAt(const Offset(80, 70));
    expect(tester.takeException(), isNull);
  });

  group('long words', () {
    testWidgets('a list row cuts a long value', (tester) async {
      await pumpPlain(
        tester,
        SizedBox(
          width: 320,
          child: WbListRow(title: 'Paper Lanterns', value: 'value ' * 12),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a band and rating bars keep inside a narrow space', (
      tester,
    ) async {
      for (final text in const [1.0, 2.0]) {
        await pumpPlain(
          tester,
          SizedBox(
            width: 240,
            child: Column(
              children: [
                WbBand(
                  _band.copyWith(
                    going: true,
                    goingWord: 'Ich bin ganz sicher dabei',
                  ),
                ),
                const WbRatingBars(
                  average: '4.3',
                  counts: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
                  ratingsWord: 'abgegebene Bewertungen',
                ),
              ],
            ),
          ),
          text: text,
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  testWidgets('a share card in a small space still exports whole', (
    tester,
  ) async {
    final key = GlobalKey<WbShareCardState>();
    await pumpPlain(
      tester,
      SizedBox(
        width: 320,
        height: 560,
        child: WbShareCard(key: key, band: _band, handle: '@noor'),
      ),
    );
    expect(tester.takeException(), isNull);
    final size = await tester.runAsync(() async {
      final waiting = key.currentState!.toImage();
      await tester.pump();
      final image = await waiting;
      return (image.width, image.height);
    });
    expect(size, (1080, 1920));
  });

  testWidgets('sheets and dialogs keep clear of the notch and the keyboard', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800)
      ..padding = const FakeViewPadding(top: 50, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 50, bottom: 34);
    addTearDown(tester.view.reset);
    late BuildContext inside;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Builder(
          builder: (context) {
            inside = context;
            return const SizedBox();
          },
        ),
      ),
    );
    showWbSheet<void>(
      context: inside,
      builder: (_) =>
          const WbSheet(title: 'Pick', child: SizedBox(height: 2000)),
    ).ignore();
    await tester.pump();
    await tester.pump();
    final sheet = tester.getRect(find.byType(WbWindow));
    expect(sheet.top, greaterThanOrEqualTo(50));
    expect(sheet.bottom, lessThanOrEqualTo(766));
    Navigator.of(inside).pop();
    await tester.pump();
    await tester.pump();

    showWbDialog<void>(
      context: inside,
      builder: (_) => const WbDialog(
        title: 'Name',
        actions: [],
        child: WbField(label: 'Name'),
      ),
    ).ignore();
    tester.view.viewInsets = const FakeViewPadding(bottom: 400);
    await tester.pump();
    await tester.pump();
    expect(
      tester.getRect(find.byType(WbWindow)).bottom,
      lessThanOrEqualTo(400),
    );
  });

  group('right to left', () {
    Widget rtl(Widget child) =>
        Directionality(textDirection: TextDirection.rtl, child: child);

    testWidgets('a tap sets the star under the finger', (tester) async {
      double? set;
      await pumpPlain(
        tester,
        rtl(WbStarRating(value: 1, size: 36, onChanged: (v) => set = v)),
      );
      final stars = find.descendant(
        of: find.byType(WbStarRating),
        matching: find.byType(Padding),
      );
      await tester.tapAt(tester.getCenter(stars.first) - const Offset(5, 0));
      expect(set, 0.5);
    });

    testWidgets('a window puts its close button at the end', (tester) async {
      await pumpPlain(
        tester,
        rtl(
          WbWindow(
            title: 'Bands',
            onClose: () {},
            child: const SizedBox(height: 20),
          ),
        ),
      );
      expect(tester.getCenter(find.byType(WbIcon)).dx, lessThan(40));
    });
  });

  testWidgets('every spoken word of a band can be changed', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPlain(
      tester,
      WbShareCard(
        band: _band.copyWith(semanticsLabel: 'Banda'),
        handle: '@noor',
        spokenRating: (v) => '$v estrellas',
      ),
    );
    expect(find.bySemanticsLabel('Banda'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('estrellas')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('stars')), findsNothing);
    handle.dispose();
  });

  testWidgets('progress survives a value that is not a number', (tester) async {
    await pumpPlain(tester, const WbBlockProgress(value: 0 / 0, label: 'Wait'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a chip without onTap is plain text, not a button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPlain(tester, const WbChip('This weekend'));
    final data = tester
        .getSemantics(find.bySemanticsLabel('This weekend'))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isFalse);
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('small controls take touches 21px from their centre', (
    tester,
  ) async {
    var hits = 0;
    final controls = <String, Widget>{
      'icon button': WbIconButton(
        WbIcons.heart,
        label: 'Like',
        onPressed: () => hits++,
      ),
      'chip': WbChip('A', onTap: () => hits++),
      'toggle': WbToggle(
        label: 'Mail',
        hideLabel: true,
        value: false,
        onChanged: (_) => hits++,
      ),
      'small button': WbButton('B', minHeight: 24, onPressed: () => hits++),
      'stars': WbStarRating(value: 1, size: 12, onChanged: (_) => hits++),
    };
    for (final MapEntry(key: name, value: control) in controls.entries) {
      await pumpPlain(
        tester,
        Padding(
          padding: const EdgeInsets.all(60),
          child: Align(
            alignment: Alignment.topLeft,
            child: KeyedSubtree(key: ValueKey(name), child: control),
          ),
        ),
      );
      final at = tester.getCenter(find.byKey(ValueKey(name)));
      for (final by in const [Offset(0, 21), Offset(0, -21)]) {
        hits = 0;
        await tester.tapAt(at + by);
        expect(hits, 1, reason: '$name $by');
      }
    }
  });

  testWidgets('a list row can be tapped and typed on only with onTap', (
    tester,
  ) async {
    await pumpPlain(tester, const WbListRow(title: 'Plain'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(tester.takeException(), isNull);
  });
}
