import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';

/// Loads the three fonts. Widget tests draw boxes without them.
Future<void> loadFonts() async {
  for (final (family, file) in const [
    ('ChiKareGo2', 'ChiKareGo2.ttf'),
    ('Departure Mono', 'DepartureMono.otf'),
    ('Redaction 50', 'Redaction50-Regular.ttf'),
  ]) {
    final bytes = File('lib/fonts/$file').readAsBytesSync();
    await (FontLoader(
      'packages/wristband/$family',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// Pumps [child] in a plain app: no Material and no Cupertino.
Future<void> pumpPlain(
  WidgetTester tester,
  Widget child, {
  double ratio = 1,
  double text = 1,
  bool still = false,
  WbMode mode = WbMode.day,
}) async {
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = const Size(400, 800) * ratio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(text),
            disableAnimations: still,
          ),
          child: WbTheme(
            mode: mode,
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
