import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';
import 'package:wristband_example/src/items.dart';

import 'fonts.dart';

Widget _stage(
  WidgetTester tester,
  GalleryItem item, {
  double text = 1,
  TextDirection direction = TextDirection.ltr,
}) => MediaQuery(
  data: MediaQueryData.fromView(tester.view)
      .copyWith(textScaler: TextScaler.linear(text)),
  child: Directionality(
    textDirection: direction,
    child: WbTheme(
      mode: WbMode.day,
      child: Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (_) => FocusScope(
              autofocus: true,
              child: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topLeft,
                  heightFactor: 1,
                  child: Builder(builder: item.build),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  setUpAll(loadFonts);
  for (final item in galleryItems) {
    group(item.name, () {
      for (final text in const [1.3, 2.0]) {
        testWidgets('fits a phone with text at ${text}x', (tester) async {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = const Size(360, 3000);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_stage(tester, item, text: text));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('fits from right to left', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(360, 3000);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _stage(tester, item, direction: TextDirection.rtl),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });

      testWidgets('has big enough, labelled, keyboard-ready controls', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(440, 3000);
        addTearDown(tester.view.reset);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_stage(tester, item));
        await tester.pump(const Duration(seconds: 1));
        final wrong = <String>[];
        void visit(SemanticsNode node, Matrix4 from) {
          final global = node.transform == null
              ? from
              : from.multiplied(node.transform!);
          final d = node.getSemanticsData();
          final name = '${d.label}|${d.value}|${d.hint}';
          final can =
              d.hasAction(SemanticsAction.tap) ||
              d.hasAction(SemanticsAction.increase);
          if (can) {
            final box = MatrixUtils.transformRect(global, node.rect);
            // A scrolling strip cuts the box a screen reader draws, not
            // the area that takes touches.
            final cut = const {
              'screen-home',
              'screen-explore',
            }.contains(item.name);
            if (!cut && (box.width < 43.99 || box.height < 43.99)) {
              wrong.add('small: $name ${box.size}');
            }
            if (name == '||') wrong.add('no label: $node');
            if (d.flagsCollection.isFocused == Tristate.none) {
              wrong.add('no keyboard: $name');
            }
          }
          node.visitChildren((n) {
            visit(n, global);
            return true;
          });
        }

        visit(
          tester
              .binding
              .renderViews
              .first
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
          Matrix4.identity(),
        );
        expect(wrong, isEmpty);
        handle.dispose();
      });
    });
  }
}
