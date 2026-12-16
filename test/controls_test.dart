import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';

import 'helpers.dart';

/// Keeps one value, as an app would.
class Keep<T> extends StatefulWidget {
  const Keep(this.start, this.builder, {super.key});

  final T start;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<Keep<T>> createState() => KeepState<T>();
}

class KeepState<T> extends State<Keep<T>> {
  late T value = widget.start;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (v) => setState(() => value = v));
}

void main() {
  setUpAll(loadFonts);

  testWidgets('a button moves down 2px at once and fires on release', (
    tester,
  ) async {
    var taps = 0;
    await pumpPlain(tester, WbButton('Log', onPressed: () => taps++));
    final text = find.byType(WbText);
    final rest = tester.getTopLeft(text);
    final finger = await tester.startGesture(tester.getCenter(text));
    await tester.pump();
    expect(tester.getTopLeft(text) - rest, const Offset(0, 2));
    expect(taps, 0);
    await finger.up();
    await tester.pump();
    expect(tester.getTopLeft(text), rest);
    expect(taps, 1);
  });

  testWidgets('a button without onPressed does nothing', (tester) async {
    await pumpPlain(tester, const WbButton('Log', onPressed: null));
    final handle = tester.ensureSemantics();
    final text = find.byType(WbText);
    final rest = tester.getTopLeft(text);
    final finger = await tester.startGesture(tester.getCenter(text));
    await tester.pump();
    expect(tester.getTopLeft(text), rest);
    await finger.up();
    await tester.pump();
    final data = tester
        .getSemantics(find.bySemanticsLabel('Log'))
        .getSemanticsData();
    expect(data.flagsCollection.isEnabled, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('the small close button takes touches 22px from its centre', (
    tester,
  ) async {
    var closed = 0;
    await pumpPlain(
      tester,
      Padding(
        padding: const EdgeInsets.all(40),
        child: WbWindow(
          title: 'Log a night',
          onClose: () => closed++,
          child: const SizedBox(height: 80),
        ),
      ),
    );
    final mid = tester.getCenter(
      find.byWidgetPredicate((w) => w is WbIcon && w.icon == WbIcons.close),
    );
    for (final by in const [
      Offset.zero,
      Offset(21, 0),
      Offset(-21, 0),
      Offset(0, 21),
      Offset(0, -21),
      Offset(21, 21),
    ]) {
      closed = 0;
      await tester.tapAt(mid + by);
      expect(closed, 1, reason: '$by');
    }
    closed = 0;
    await tester.tapAt(mid + const Offset(0, 30));
    expect(closed, 0);
  });

  testWidgets('the keyboard reaches and works every control', (tester) async {
    final done = <String>[];
    await pumpPlain(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WbButton('Log', onPressed: () => done.add('button')),
          WbIconButton(
            WbIcons.heart,
            label: 'Like',
            onPressed: () => done.add('icon'),
          ),
          WbToggle(
            label: 'Weekly email',
            value: false,
            onChanged: (v) => done.add('toggle $v'),
          ),
          WbCheckbox(
            label: 'Free show',
            value: true,
            onChanged: (v) => done.add('checkbox $v'),
          ),
          WbChip('This weekend', onTap: () => done.add('chip')),
          WbListRow(title: 'Paper Lanterns', onTap: () => done.add('row')),
          WbBand(
            const WbBandData(
              act: 'Kite Season',
              venue: 'The Old Baths',
              date: '8 NOV',
              category: WbCategory.music,
              serial: '0024',
            ),
            onTap: () => done.add('band'),
          ),
        ],
      ),
    );
    for (var i = 0; i < 7; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(
        i.isEven ? LogicalKeyboardKey.enter : LogicalKeyboardKey.space,
      );
    }
    expect(done, [
      'button',
      'icon',
      'toggle true',
      'checkbox false',
      'chip',
      'row',
      'band',
    ]);
  });

  testWidgets('a star rating is an adjustable value in halves', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPlain(
      tester,
      Keep<double>(
        4,
        (v, set) => WbStarRating(value: v, size: 36, onChanged: set),
      ),
    );
    double now() =>
        tester.state<KeepState<double>>(find.byType(Keep<double>)).value;
    final node = tester.getSemantics(find.bySemanticsLabel('Your rating'));
    expect(
      node,
      matchesSemantics(
        label: 'Your rating',
        value: '4 of 5 stars',
        increasedValue: '4.5 of 5 stars',
        decreasedValue: '3.5 of 5 stars',
        isSlider: true,
        isFocusable: true,
        hasFocusAction: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    tester.semantics.increase(find.semantics.byLabel('Your rating'));
    await tester.pump();
    expect(now(), 4.5);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(now(), 4);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(now(), 5);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(now(), 5);

    final left = tester.getTopLeft(find.byType(WbStarRating));
    await tester.tapAt(left + const Offset(44 * 2 + 10, 22));
    await tester.pump();
    expect(now(), 2.5);
    await tester.tapAt(left + const Offset(44 * 2 + 34, 22));
    await tester.pump();
    expect(now(), 3);
    handle.dispose();
  });

  testWidgets('one tab stop per star rating', (tester) async {
    final after = FocusNode();
    addTearDown(after.dispose);
    await pumpPlain(
      tester,
      Column(
        children: [
          WbStarRating(value: 3, onChanged: (_) {}),
          WbButton('Next', focusNode: after, onPressed: () {}),
        ],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(after.hasPrimaryFocus, isTrue);
  });

  testWidgets('segments are one choice out of a group', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPlain(
      tester,
      Keep<String>(
        'year',
        (v, set) => WbSegmented<String>(
          label: 'Range',
          value: v,
          onChanged: set,
          options: const [WbOption('month', 'Month'), WbOption('year', 'Year')],
        ),
      ),
    );
    void chosen(String label, CheckedState state) {
      final data = tester
          .getSemantics(find.bySemanticsLabel(label))
          .getSemanticsData();
      expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(data.flagsCollection.isChecked, state, reason: label);
    }

    chosen('Year', CheckedState.isTrue);
    chosen('Month', CheckedState.isFalse);
    await tester.tap(find.bySemanticsLabel('Month'));
    await tester.pump();
    chosen('Year', CheckedState.isFalse);
    chosen('Month', CheckedState.isTrue);
    expect(
      tester.state<KeepState<String>>(find.byType(Keep<String>)).value,
      'month',
    );
    handle.dispose();
  });

  testWidgets('a year grid reads its totals and opens nights', (tester) async {
    final handle = tester.ensureSemantics();
    final opened = <String>[];
    const nights = [
      WbYearNight(11, 8, WbCategory.music, act: 'Kite'),
      WbYearNight(2, 3, WbCategory.comedy, act: 'Dev'),
      WbYearNight(12, 29, WbCategory.music, act: 'Marigold', going: true),
    ];
    await pumpPlain(
      tester,
      WbYearGrid(year: 2026, nights: nights, onNight: (n) => opened.add(n.act)),
    );
    expect(
      find.bySemanticsLabel(
        '2 nights in 2026: Music 1, Comedy 1, Festival 0, Theatre 0. Going: 1',
      ),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, ['Dev', 'Kite', 'Marigold']);
    await tester.pump();
    expect(find.semantics.byValue('Marigold, 2026-12-29'), findsOne);
    handle.dispose();
  });

  testWidgets('a scroll pane moves with the keyboard and its arrows', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await pumpPlain(
      tester,
      WbScrollPane(
        height: 160,
        label: 'Setlist',
        controller: scroll,
        child: const SizedBox(height: 600),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(scroll.offset, 48);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    expect(scroll.offset, 440);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    expect(scroll.offset, 0);
    final box = tester.getRect(find.byType(WbScrollPane));
    await tester.tapAt(box.bottomRight - const Offset(10, 10));
    await tester.pump();
    expect(scroll.offset, 48);
    await tester.dragFrom(
      box.topRight + const Offset(-10, 40),
      const Offset(0, 60),
    );
    await tester.pump();
    expect(scroll.offset, greaterThan(150));
  });
}
