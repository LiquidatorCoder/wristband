import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../foundation/cells.dart';
import '../foundation/js_math.dart';
import '../foundation/pixel_grid.dart';
import '../foundation/scenes.dart';
import '../theme/tokens.dart';

/// The pictures that are painted when there is no photo.
enum WbScene {
  /// A band under light beams.
  stage(WbCategory.music),

  /// Someone behind the decks.
  booth(WbCategory.music),

  /// A guitar against a wall of amplifiers.
  amps(WbCategory.music),

  /// Hands up under confetti.
  hands(WbCategory.music),

  /// A microphone in a spotlight.
  mic(WbCategory.comedy),

  /// A stool with a glass of water.
  stool(WbCategory.comedy),

  /// A small room with lamps on the tables.
  tables(WbCategory.comedy),

  /// Tents at sunset.
  field(WbCategory.festival),

  /// A big wheel at dusk.
  wheel(WbCategory.festival),

  /// The main stage from the crowd.
  mainstage(WbCategory.festival),

  /// Two actors in a spotlight.
  curtain(WbCategory.theatre),

  /// Two masks on a curtain.
  masks(WbCategory.theatre),

  /// The stage from the back row.
  seats(WbCategory.theatre);

  const WbScene(this.category);

  /// The kind of night it belongs to.
  final WbCategory category;

  /// The scene for a show. The same [seed] always gives the same one.
  static WbScene pick(WbCategory category, String seed) {
    final all = [
      for (final s in values)
        if (s.category == category) s,
    ];
    return all[seedOf(seed) % all.length];
  }
}

/// A picture reduced to three inks in a fixed 4 by 4 dither.
///
/// Give it a photo as [image], or leave that out and it paints a scene for the
/// [category], chosen by [seed]. Each dot is 2px, or 1px when the picture is
/// narrower than 120px. It looks the same in Day and Night.
class WbDitherPhoto extends StatefulWidget {
  /// A dithered picture, spoken as [alt].
  const WbDitherPhoto({
    required this.alt,
    this.image,
    this.category = WbCategory.music,
    this.scene,
    this.seed,
    this.height = 200,
    this.dot = 2,
    this.original = false,
    super.key,
  });

  /// What the picture shows, for screen readers.
  final String alt;

  /// The photo. Null paints a scene.
  final ImageProvider<Object>? image;

  /// Sets the middle ink.
  final WbCategory category;

  /// The scene to paint. Null picks one from [seed].
  final WbScene? scene;

  /// Decides the scene and its details. Null uses [alt].
  final String? seed;

  /// The height in logical pixels. The width is all there is.
  final double height;

  /// The size of one dot in logical pixels.
  final int dot;

  /// Shows the real photo instead of dots. Use this through a night's own
  /// photo only. Without an [image] it shows a smooth stand-in.
  final bool original;

  @override
  State<WbDitherPhoto> createState() => _WbDitherPhotoState();
}

class _WbDitherPhotoState extends State<WbDitherPhoto> {
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(
    (info, _) {
      final old = _photo;
      setState(() {
        _photo = info.image.clone();
        _tones = null;
      });
      info.dispose();
      old?.dispose();
    },
    // A photo that does not load leaves the painted scene.
    onError: (_, _) {},
  );
  ui.Image? _photo;
  ui.Image? _smooth;
  _Tones? _tones;
  Object? _asked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(WbDitherPhoto old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) {
      _photo?.dispose();
      _photo = null;
      _tones = null;
      _resolve();
    }
  }

  void _resolve() {
    final next = widget.image?.resolve(createLocalImageConfiguration(context));
    if (next?.key == _stream?.key && next != null && _stream != null) return;
    _stream?.removeListener(_listener);
    _stream = next?..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _photo?.dispose();
    _smooth?.dispose();
    super.dispose();
  }

  int _cell(int width) =>
      widget.original || width < 120 ? 1 : math.max(1, widget.dot);

  String get _seed => widget.seed ?? widget.alt;

  WbScene get _scene => widget.scene ?? WbScene.pick(widget.category, _seed);

  /// Shrinks the photo to one pixel per dot and reads how light each one is.
  Future<void> _readTones(int w, int h) async {
    final photo = _photo!;
    final key = (photo, w, h);
    if (_asked == key) return;
    _asked = key;
    final recorder = ui.PictureRecorder();
    final size = Size(photo.width.toDouble(), photo.height.toDouble());
    final fit = applyBoxFit(
      BoxFit.cover,
      size,
      Size(w.toDouble(), h.toDouble()),
    );
    Canvas(recorder).drawImageRect(
      photo,
      Alignment.center.inscribe(fit.source, Offset.zero & size),
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    final small = await picture.toImage(w, h);
    picture.dispose();
    final data = await small.toByteData();
    small.dispose();
    if (!mounted || _asked != key || data == null) return;
    setState(() => _tones = _Tones(data, w, h));
  }

  /// Draws the stand-in for a real photo: the scene without dots.
  Future<void> _paintSmooth(int w, int h) async {
    final key = ('smooth', _scene, _seed, widget.category, w, h);
    if (_asked == key) return;
    _asked = key;
    final light = sceneLight(_scene.name, w, h, seedOf(_seed));
    final inks = _inks(widget.category);
    final grain = seededRandom(1);
    final pixels = Uint8List(w * h * 4);
    for (var y = 0, o = 0; y < h; y++) {
      for (var x = 0; x < w; x++, o += 4) {
        final g = light(x, y).clamp(0.0, 0.999) * 2;
        final low = g.floor(), t = g - low, n = (grain() - 0.5) * 22;
        final c = Color.lerp(inks[low], inks[math.min(2, low + 1)], t)!;
        int at(double v) => (v * 255 + n).round().clamp(0, 255);
        pixels[o] = at(c.r);
        pixels[o + 1] = at(c.g);
        pixels[o + 2] = at(c.b);
        pixels[o + 3] = 255;
      }
    }
    ui.decodeImageFromPixels(pixels, w, h, ui.PixelFormat.rgba8888, (image) {
      if (!mounted || _asked != key) return image.dispose();
      setState(() {
        _smooth?.dispose();
        _smooth = image;
      });
    });
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: widget.alt,
    child: SizedBox(
      width: double.infinity,
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = roundHalfUp(box.maxWidth);
          if (width <= 0) return const SizedBox.shrink();
          final cell = _cell(width);
          final w = (width / cell).ceil(), h = (widget.height / cell).ceil();
          if (widget.original) {
            if (_photo == null) _paintSmooth(w, h);
            return RawImage(
              image: _photo ?? _smooth,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              filterQuality: FilterQuality.medium,
            );
          }
          if (_photo != null && !(_tones?.fits(w, h) ?? false)) {
            _readTones(w, h);
          }
          return PixelArtBox(
            art: _DitherArt(
              scene: _scene,
              category: widget.category,
              seed: _seed,
              columns: w,
              rows: h,
              tones: _tones?.fits(w, h) ?? false ? _tones : null,
            ),
          );
        },
      ),
    ),
  );
}

List<Color> _inks(WbCategory category) => [
  WbInk.stage,
  category.color,
  WbInk.onStage,
];

class _Tones {
  _Tones(this.data, this.width, this.height);

  final ByteData data;
  final int width, height;

  bool fits(int w, int h) => w == width && h == height;

  double light(int x, int y) {
    final o = (y * width + x) * 4;
    final grey =
        data.getUint8(o) * 0.3 +
        data.getUint8(o + 1) * 0.59 +
        data.getUint8(o + 2) * 0.11;
    return math.pow(grey / 255, 0.9).toDouble();
  }
}

class _DitherArt extends PixelArt {
  const _DitherArt({
    required this.scene,
    required this.category,
    required this.seed,
    required this.columns,
    required this.rows,
    required this.tones,
  });

  final WbScene scene;
  final WbCategory category;
  final String seed;
  final int columns, rows;
  final _Tones? tones;

  @override
  void addTo(RectBatch batch, Rect box, double ratio) {
    final light =
        tones?.light ?? sceneLight(scene.name, columns, rows, seedOf(seed));
    final dots = ditherScene(light, columns, rows);
    final inks = _inks(category);
    addCells(
      batch,
      columns: columns,
      rows: rows,
      x: box.left.round(),
      y: box.top.round(),
      width: box.width.round(),
      height: box.height.round(),
      colorAt: (c, r) => inks[dots[r * columns + c]],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _DitherArt &&
      other.scene == scene &&
      other.category == category &&
      other.seed == seed &&
      other.columns == columns &&
      other.rows == rows &&
      identical(other.tones, tones);

  @override
  int get hashCode => Object.hash(scene, category, seed, columns, rows, tones);
}
