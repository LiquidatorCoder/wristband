import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';
import 'package:wristband_example/main.dart';
import 'package:wristband_example/src/items.dart';

import 'fonts.dart';

void main() {
  setUpAll(loadFonts);

  for (final size in const [Size(360, 740), Size(1200, 800)]) {
    testWidgets('the gallery opens every item at $size', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const GalleryApp());
      for (final mode in const ['Night', 'Day']) {
        await tester.tap(find.bySemanticsLabel(mode));
        await tester.pump();
      }
      for (final item in galleryItems) {
        await tester.pumpWidget(
          GalleryApp(key: ValueKey(item.name), start: item.name),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: item.name);
      }
      expect(find.byType(WbAppBar), findsWidgets);
    });
  }
}
