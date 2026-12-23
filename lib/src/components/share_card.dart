import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/layouts.dart';
import '../foundation/patterns.dart';
import '../foundation/pixel_grid.dart';
import '../foundation/text.dart';
import '../foundation/upright.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'band.dart';
import 'data.dart';
import 'dither_photo.dart';

/// The image a person posts to their Story: 360 by 640, the phrase on top,
/// their photo in dots, and the band strapped across it and stuck to itself.
///
/// The ground is the colour of the night. Its text does not follow the phone's
/// text size, and it does not mirror. In a smaller space the whole card is
/// shown smaller. Give it a `GlobalKey<WbShareCardState>` and call
/// [WbShareCardState.toPng] to export it.
class WbShareCard extends StatefulWidget {
  /// A card for [band].
  const WbShareCard({
    required this.band,
    required this.handle,
    this.note,
    this.image,
    this.scene,
    this.photoHeight = 290,
    this.photoAlt = 'Dithered photo from the night',
    this.phrase = 'So I went to',
    this.mark = 'wristband',
    this.spokenRating = WbStarRating.inWords,
    super.key,
  });

  /// The size in logical pixels. A PNG is three times as large.
  static const Size size = Size(360, 640);

  /// The night. Its rating is printed as stars below the note.
  final WbBandData band;

  /// Who posts it, with the @.
  final String handle;

  /// One or two lines.
  final String? note;

  /// Their photo. Null paints a scene.
  final ImageProvider<Object>? image;

  /// The scene to paint when there is no [image]. Null picks one that fits.
  final WbScene? scene;

  /// The height of the picture.
  final double photoHeight;

  /// What the picture shows, for screen readers.
  final String photoAlt;

  /// The line at the top.
  final String phrase;

  /// The name at the bottom.
  final String mark;

  /// Turns the rating into the words a screen reader says.
  final String Function(double value) spokenRating;

  @override
  State<WbShareCard> createState() => WbShareCardState();
}

/// The state of a [WbShareCard]. It can turn the card into a picture.
class WbShareCardState extends State<WbShareCard> {
  /// Made by Flutter. Reach it with a `GlobalKey<WbShareCardState>`.
  WbShareCardState();

  final GlobalKey _root = GlobalKey();
  final GlobalKey<DitherPhotoState> _photo = GlobalKey();
  int _exports = 0;

  /// The card as a PNG of 1080 by 1920, whatever the phone's own scale is, so
  /// every pixel stays square.
  ///
  /// The card has to be on screen. This waits for its photo; one that cannot be
  /// loaded gives the card with a painted scene.
  Future<Uint8List> toPng() async {
    final image = await toImage();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// The card as a picture of 1080 by 1920. Dispose it after use.
  Future<ui.Image> toImage() async {
    final photo = _photo.currentState;
    if (photo != null && !photo.isSettled) {
      await photo.settled();
      if (!mounted) throw StateError('The share card has left the screen.');
    }
    setState(() => _exports++);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) throw StateError('The share card has left the screen.');
      final box =
          _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return await box.toImage(pixelRatio: 3);
    } finally {
      if (mounted) setState(() => _exports--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media =
        MediaQuery.maybeOf(context) ??
        MediaQueryData.fromView(View.of(context));
    return MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.noScaling,
        devicePixelRatio: _exports > 0 ? 3 : media.devicePixelRatio,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: PixelRoot(
            key: _root,
            active: _exports > 0,
            child: _card(context),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final w = widget;
    final ground = w.band.category.color;
    const black = WbInk.onBand;
    final rating = w.band.rating ?? 0;
    return SizedBox.fromSize(
      size: WbShareCard.size,
      child: WbInkScope(
        color: black,
        child: WbBox(
          style: WbBoxStyle(
            color: ground,
            lines: WbLines.all(WbLine(WbTheme.of(context).outline)),
            clip: true,
          ),
          padding: const EdgeInsets.fromLTRB(
            WbSpace.s4,
            WbSpace.s6,
            WbSpace.s4,
            WbSpace.s4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TitleStrip(
                gap: WbSpace.s3,
                groove: black,
                title: WbText(
                  w.phrase,
                  type: WbType.wordmark,
                  color: black,
                  maxLines: 1,
                ),
              ),
              const SizedBox(height: WbSpace.s3),
              // The band lies 22px over the foot of the photo.
              Stack(
                children: [
                  WbBox(
                    style: const WbBoxStyle(
                      lines: WbLines.all(WbLine(black)),
                      shadows: [WbShadow(black, 0, 2)],
                    ),
                    child: WbDitherPhoto(
                      key: _photo,
                      height: w.photoHeight,
                      image: w.image,
                      scene: w.scene,
                      category: w.band.category,
                      seed: w.band.act,
                      alt: w.photoAlt,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: w.photoHeight + 2 - 22),
                    child: Bleed(by: 24, child: _strap(ground)),
                  ),
                ],
              ),
              if (w.note != null) ...[
                const SizedBox(height: WbSpace.s3),
                WbText(
                  w.note!,
                  type: WbType.note,
                  color: black,
                  wrap: WbWrap.balance,
                  maxLines: 2,
                ),
              ],
              if (rating > 0) ...[
                const SizedBox(height: WbSpace.s3),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: WbStarRating(
                    value: rating,
                    spoken: w.spokenRating,
                    size: 36,
                    inks: (black, const Color(0xFFFFFFFF), ground),
                  ),
                ),
              ],
              const SizedBox(height: WbSpace.s3),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: WbSpace.s3,
                children: [
                  Flexible(
                    child: WbText(
                      w.handle,
                      type: WbType.label14,
                      color: black,
                      maxLines: 1,
                    ),
                  ),
                  WbText(w.mark, type: WbType.label14, color: black),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _strap(Color ground) => WbBox(
    style: const WbBoxStyle(clip: true),
    child: Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: WbBand(
            widget.band.withoutRating(),
            large: true,
            inks: WbBandInks(
              face: WbInk.onStage,
              line: WbInk.onBand,
              hole: ground,
              trailing: 56,
            ),
          ),
        ),
        Positioned(
          top: 0,
          bottom: 2,
          right: 0,
          width: 60,
          child: ExcludeSemantics(
            child: ClipPath(
              clipper: const _Torn(),
              child: WbBox(
                style: const WbBoxStyle(
                  color: WbInk.onStage,
                  lines: WbLines.horizontal(WbLine(WbInk.onBand)),
                  pattern: CheckerArt(WbInk.bandPrint),
                ),
                child: Center(
                  child: WbBox(
                    style: const WbBoxStyle(color: WbInk.onStage),
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 2,
                    ),
                    child: SidewaysText(
                      widget.band.serial,
                      type: WbType.label11,
                      color: WbInk.onBand,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The torn end of the band: teeth of 4px, each 8% of the height.
class _Torn extends CustomClipper<Path> {
  const _Torn();

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height);
    var x = 0.0;
    for (var p = 92; p >= 4; p -= 8) {
      final y = size.height * p / 100;
      path.lineTo(x, y);
      x = 4 - x;
      path.lineTo(x, y);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_Torn old) => false;
}
