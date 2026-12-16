@Timeout(Duration(minutes: 30))
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';
import 'package:wristband_example/src/items.dart';

const _only = String.fromEnvironment('items');
const _root = '../design/reference';
const _out = 'build/parity';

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

class Pixels {
  Pixels(this.data, this.width, this.height);

  final Uint8List data;
  final int width, height;

  static Future<Pixels> of(ui.Image image) async {
    final d = await image.toByteData();
    return Pixels(d!.buffer.asUint8List(), image.width, image.height);
  }

  static Future<Pixels> file(String path) async {
    final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
    return of((await codec.getNextFrame()).image);
  }
}

void main() {
  setUpAll(loadFonts);
  final items = [
    for (final i in galleryItems)
      if (_only.isEmpty || _only.split(',').contains(i.name)) i,
  ];
  final results = <Map<String, Object?>>[];
  for (final item in items) {
    for (final mode in WbMode.values) {
      for (final scale in const [1, 2, 3]) {
        final id = '${mode.name}/${scale}x/${item.name}';
        testWidgets(id, (tester) async {
          final want = (await tester.runAsync(
            () => Pixels.file('$_root/$id.png'),
          ))!;
          tester.view
            ..devicePixelRatio = scale.toDouble()
            ..physicalSize = Size(
              want.width.toDouble(),
              want.height.toDouble(),
            );
          addTearDown(tester.view.reset);
          final key = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: MediaQuery.fromView(
                view: tester.view,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: WbTheme(
                    mode: mode,
                    child: ColoredBox(
                      color: mode == WbMode.day
                          ? WbColors.day.canvas
                          : WbColors.night.canvas,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Builder(builder: item.build),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final text = <Rect>[];
          void visit(RenderObject o) {
            final type = o.runtimeType.toString();
            if (o is RenderBox &&
                (type == 'RenderWbText' ||
                    type == '_RenderSideways' ||
                    o is RenderEditable)) {
              final r = MatrixUtils.transformRect(
                o.getTransformTo(boundary),
                Offset.zero & o.size,
              );
              text.add(
                Rect.fromLTRB(
                  r.left * scale,
                  r.top * scale,
                  r.right * scale,
                  r.bottom * scale,
                ).inflate(1),
              );
            }
            o.visitChildren(visit);
          }

          visit(boundary);
          final got = (await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: scale.toDouble());
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File('$_out/$id.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(png!.buffer.asUint8List());
            return Pixels.of(image);
          }))!;
          final r = compare(want, got, text);
          results.add({'id': id, ...r});
          // ignore: avoid_print
          print('$id ${jsonEncode(r)}');
        });
      }
    }
  }
  tearDownAll(() {
    File('$_out/results.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(results));
  });
}

Map<String, Object?> compare(Pixels a, Pixels b, List<Rect> text) {
  if (a.width != b.width || a.height != b.height) {
    return {'size': '${a.width}x${a.height} ${b.width}x${b.height}'};
  }
  final mask = Uint8List(a.width * a.height);
  for (final r in text) {
    final l = r.left.floor().clamp(0, a.width);
    final right = r.right.ceil().clamp(0, a.width);
    for (
      var y = r.top.floor().clamp(0, a.height);
      y < r.bottom.ceil().clamp(0, a.height);
      y++
    ) {
      mask.fillRange(y * a.width + l, y * a.width + right, 1);
    }
  }
  var shapes = 0, shapesMax = 0, soft = 0, hard = 0, letters = 0;
  var l = a.width, t = a.height, right = -1, bottom = -1;
  for (var i = 0; i < mask.length; i++) {
    final o = i * 4;
    var d = 0;
    for (var k = 0; k < 3; k++) {
      final v = (a.data[o + k] - b.data[o + k]).abs();
      if (v > d) d = v;
    }
    if (mask[i] == 1) {
      letters++;
      if (d > 0) soft++;
      if (d > 96) hard++;
    } else if (d > 0) {
      shapes++;
      if (d > shapesMax) shapesMax = d;
      final x = i % a.width, y = i ~/ a.width;
      if (x < l) l = x;
      if (x > right) right = x;
      if (y < t) t = y;
      if (y > bottom) bottom = y;
    }
  }
  var moved = 0;
  for (final r in text) {
    if (_shift(a, b, r) != (0, 0)) moved++;
  }
  return {
    'pixels': mask.length,
    'texts': text.length,
    'moved': moved,
    'shapes': shapes,
    'shapesMax': shapesMax,
    if (shapes > 0) 'at': [l, t, right, bottom],
    'letters': letters,
    'soft': soft,
    'hard': hard,
  };
}

/// The move, up to two pixels each way, that makes [b] look most like [a]
/// inside [r]. It is (0, 0) when the letters sit on the right pixels.
(int, int) _shift(Pixels a, Pixels b, Rect r) {
  final l = r.left.floor().clamp(2, a.width - 2);
  final right = r.right.ceil().clamp(2, a.width - 2);
  final t = r.top.floor().clamp(2, a.height - 2);
  final bottom = r.bottom.ceil().clamp(2, a.height - 2);
  var best = (0, 0);
  var least = double.infinity;
  for (final dy in const [0, -1, 1, -2, 2]) {
    for (final dx in const [0, -1, 1, -2, 2]) {
      var sum = 0.0;
      for (var y = t; y < bottom; y++) {
        for (var x = l; x < right; x++) {
          final p = (y * a.width + x) * 4;
          final q = ((y + dy) * a.width + x + dx) * 4;
          sum += (a.data[p + 1] - b.data[q + 1]).abs();
        }
      }
      if (sum < least) {
        least = sum;
        best = (dx, dy);
      }
    }
  }
  return best;
}
