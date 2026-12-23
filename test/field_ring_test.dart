import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';

import 'helpers.dart';

const _room = 20.0;

/// The outer edge of the ring in a picture of [boundary], or null without one.
///
/// Fails when the ring is not a whole 2px rectangle around that edge, or when
/// anything but the ring has its colour.
Future<Rect?> _ring(WidgetTester tester, GlobalKey boundary, Color ring) async {
  late final ByteData data;
  late final int width;
  late final int height;
  await tester.runAsync(() async {
    final box =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage();
    width = image.width;
    height = image.height;
    data = (await image.toByteData())!;
    image.dispose();
  });
  final argb = ring.toARGB32();
  final rgba = ((argb << 8) | (argb >> 24)) & 0xffffffff;
  bool on(int x, int y) => data.getUint32((y * width + x) * 4) == rgba;
  int? left, top, right, bottom;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (!on(x, y)) continue;
      left = left == null || x < left ? x : left;
      right = right == null || x + 1 > right ? x + 1 : right;
      top ??= y;
      bottom = y + 1;
    }
  }
  if (left == null) return null;
  final edge = Rect.fromLTRB(
    left.toDouble(),
    top!.toDouble(),
    right!.toDouble(),
    bottom!.toDouble(),
  );
  // Clear of the corners, which may be round, every side is 2px and whole.
  for (var x = left + 10; x < right - 10; x++) {
    for (final y in [top, top + 1, bottom - 2, bottom - 1]) {
      expect(on(x, y), isTrue, reason: 'no ring at $x, $y');
    }
    expect(on(x, top + 2) || on(x, bottom - 3), isFalse, reason: 'at $x');
  }
  for (var y = top + 10; y < bottom - 10; y++) {
    for (final x in [left, left + 1, right - 2, right - 1]) {
      expect(on(x, y), isTrue, reason: 'no ring at $x, $y');
    }
    expect(on(left + 2, y) || on(right - 3, y), isFalse, reason: 'at $y');
  }
  return edge;
}

/// Where the words of [label] are.
Rect _label(WidgetTester tester, String label) => tester.getRect(
  find.byWidgetPredicate((w) => w is WbText && w.text == label),
);

void main() {
  setUpAll(loadFonts);

  for (final mode in WbMode.values) {
    for (final text in const [1.0, 2.0]) {
      group('${mode.name} at ${text}x, the ring of', () {
        late GlobalKey boundary;

        Future<void> show(WidgetTester tester, Widget child) {
          boundary = GlobalKey();
          return pumpPlain(
            tester,
            RepaintBoundary(
              key: boundary,
              child: Padding(
                padding: const EdgeInsets.all(_room),
                child: child,
              ),
            ),
            text: text,
            mode: mode,
          );
        }

        Color colour(WidgetTester tester) =>
            WbTheme.of(tester.element(find.byType(EditableText).first))
                .focusRing;

        for (final (name, icon, error, hide) in const [
          ('a box', null, null, false),
          ('a box without a label', null, null, true),
          ('a box with an icon', WbIcons.search, null, false),
          ('a box with an error', null, 'Not found.', false),
        ]) {
          testWidgets('$name goes around the box', (tester) async {
            final node = FocusNode();
            addTearDown(node.dispose);
            await show(
              tester,
              WbField(
                label: 'Where, exactly',
                style: WbFieldStyle.box,
                hideLabel: hide,
                icon: icon,
                error: error,
                focusNode: node,
              ),
            );
            final ring = colour(tester);
            final before = tester.getRect(find.byType(WbField));
            expect(await _ring(tester, boundary, ring), isNull);

            node.requestFocus();
            await tester.pump();
            await tester.pump();
            // The box with the fill, not the bare one that carries the ring. The
            // other one with a fill is inside it.
            final box = tester.getRect(
              find
                  .byWidgetPredicate((w) => w is WbBox && w.style.color != null)
                  .first,
            );
            expect(await _ring(tester, boundary, ring), box.inflate(4));
            expect(tester.getRect(find.byType(WbField)), before);

            node.unfocus();
            await tester.pump();
            await tester.pump();
            expect(await _ring(tester, boundary, ring), isNull);
          });
        }

        for (final style in const [WbFieldStyle.line, WbFieldStyle.area]) {
          testWidgets(
            '${style == WbFieldStyle.line ? 'a line' : 'an area'} goes around its label and input',
            (tester) async {
              await show(
                tester,
                WbField(
                  label: 'Your story, if any',
                  style: style,
                  hint: 'Up to you, truly',
                ),
              );
              final ring = colour(tester);
              final before = tester.getRect(find.byType(WbField));
              await tester.tap(find.byType(EditableText));
              await tester.pump();
              final edge = (await _ring(tester, boundary, ring))!;
              final label = _label(tester, 'Your story, if any');
              final hint = _label(tester, 'Up to you, truly');
              expect(edge.top, label.top - 4);
              expect(edge.left, before.left - 4);
              expect(edge.right, before.right + 4);
              expect(edge.bottom, lessThanOrEqualTo(hint.top));
              expect(tester.getRect(find.byType(WbField)), before);
            },
          );
        }

        testWidgets('each field of a pass keeps clear of the others', (
          tester,
        ) async {
          await show(
            tester,
            WbPass.editable(
              name: 'Noor Haddad',
              handle: '@noor',
              home: 'Lisbon',
              serial: '004127',
              onName: (_) {},
              onHandle: (_) {},
              onHome: (_) {},
            ),
          );
          final ring = colour(tester);
          final labels = ['Name', 'Handle', 'City'];
          final fields = find.byType(EditableText);
          expect(fields, findsNWidgets(3));
          for (var i = 0; i < 3; i++) {
            await tester.tap(fields.at(i));
            await tester.pump();
            final edge = (await _ring(tester, boundary, ring))!;
            for (var j = 0; j < 3; j++) {
              final words = [
                _label(tester, labels[j]),
                tester.getRect(fields.at(j)),
              ];
              for (final rect in words) {
                if (i == j) {
                  expect(
                    edge.deflate(4).expandToInclude(rect),
                    edge.deflate(4),
                  );
                } else {
                  expect(edge.overlaps(rect), isFalse, reason: '$i on $j');
                }
              }
            }
          }
        });
      });
    }
  }
}
