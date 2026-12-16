import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('a field takes a tap anywhere in its box, then typing', (
    tester,
  ) async {
    final said = <String>[];
    await pumpPlain(
      tester,
      WbField(
        label: 'Where',
        placeholder: 'Optional',
        onChanged: said.add,
        onSubmitted: (v) => said.add('done $v'),
      ),
    );
    final box = tester.getRect(find.byType(EditableText));
    await tester.tapAt(box.centerRight + const Offset(-4, 10));
    await tester.pump();
    tester.testTextInput.enterText('Vale Street');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(said, ['Vale Street', 'done Vale Street']);
  });

  testWidgets('a field is one node with its label, value and error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPlain(
      tester,
      const WbField(
        label: 'Date',
        value: '32 December',
        error: 'That day does not exist.',
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Date'));
    final data = node.getSemanticsData();
    expect(data.value, '32 December');
    expect(data.flagsCollection.isTextField, isTrue);
    expect(node.rect.height, greaterThanOrEqualTo(44));
    expect(find.bySemanticsLabel('That day does not exist.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a long press shows the menu, and it works', (tester) async {
    final text = TextEditingController(text: 'paper lanterns');
    addTearDown(text.dispose);
    final clip = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') clip.add(call.arguments);
        if (call.method == 'Clipboard.hasStrings') return {'value': true};
        return null;
      },
    );
    await pumpPlain(
      tester,
      Padding(
        padding: const EdgeInsets.only(top: 200),
        child: WbField(
          label: 'Search',
          style: WbFieldStyle.box,
          controller: text,
        ),
      ),
    );
    final at = tester.getRect(find.byType(EditableText)).centerLeft;
    await tester.longPressAt(at + const Offset(20, 0));
    await tester.pumpAndSettle();
    final copy = find.byWidgetPredicate(
      (w) => w is WbButton && w.label == 'Copy',
    );
    expect(copy, findsOneWidget);
    await tester.tap(copy);
    await tester.pump();
    expect(clip, [
      {'text': 'paper'},
    ]);
  });

  testWidgets('a field that is off cannot be changed', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpPlain(
      tester,
      WbField(label: 'Where', value: 'x', enabled: false, focusNode: node),
    );
    await tester.tap(find.byType(WbField), warnIfMissed: false);
    await tester.pump();
    expect(node.hasFocus, isFalse);
  });
}
