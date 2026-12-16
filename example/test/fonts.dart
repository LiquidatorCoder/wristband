import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the package's three fonts. Widget tests draw boxes without them.
Future<void> loadFonts() async {
  for (final (family, file) in const [
    ('ChiKareGo2', 'ChiKareGo2.ttf'),
    ('Departure Mono', 'DepartureMono.otf'),
    ('Redaction 50', 'Redaction50-Regular.ttf'),
  ]) {
    final bytes = File('../lib/fonts/$file').readAsBytesSync();
    await (FontLoader(
      'packages/wristband/$family',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}
