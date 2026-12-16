import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/cells.dart';
import '../foundation/patterns.dart';
import '../foundation/text.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'art.dart';
import 'button.dart';
import 'dither_photo.dart';

/// A black set around the main picture, with small print on the casing like an
/// old television. Use one per screen, at the top of a show page.
///
/// It stays black in Day and Night. The small print is real information.
class WbStageFrame extends StatelessWidget {
  /// A set around [child].
  const WbStageFrame({
    required this.title,
    required this.foot,
    required this.child,
    this.tags = const [],
    this.big = false,
    super.key,
  });

  /// The words above the picture.
  final String title;

  /// The small print below it.
  final String foot;

  /// Up to two short words beside the title. The second one is filled.
  final List<String> tags;

  /// Prints the title large, for a show page.
  final bool big;

  /// The picture, usually a [WbDitherPhoto].
  final Widget child;

  @override
  Widget build(BuildContext context) => WbBox(
    style: WbBoxStyle(
      color: WbInk.stage,
      lines: WbLines.all(WbLine(WbTheme.of(context).outline)),
      radius: const BorderRadius.all(Radius.circular(WbRadius.window)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: WbSpace.s2),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: WbSpace.s2),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: WbSpace.s3,
            runSpacing: 2,
            children: [
              WbText(
                title,
                type: big ? WbType.pixel32 : WbType.pixel16,
                color: WbInk.onStage,
              ),
              if (tags.isNotEmpty)
                Wrap(
                  spacing: WbSpace.s1,
                  runSpacing: WbSpace.s1,
                  children: [
                    for (final (i, t) in tags.indexed)
                      WbBox(
                        style: WbBoxStyle(
                          color: i == 1 ? WbInk.onStage : null,
                          lines: const WbLines.all(WbLine(WbInk.onStage)),
                          radius: const BorderRadius.all(Radius.circular(2)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: WbText(
                          t,
                          type: WbType.label11,
                          color: i == 1 ? WbInk.stage : WbInk.onStage,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        WbBox(
          style: const WbBoxStyle(
            lines: WbLines.all(WbLine(WbInk.unlit)),
            radius: BorderRadius.all(Radius.circular(WbRadius.control)),
            clip: true,
          ),
          child: child,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: WbSpace.s2),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              spacing: WbSpace.s2,
              children: [
                const Expanded(
                  child: SizedBox(
                    height: 7,
                    child: PixelArtBox(art: GrooveArt(WbInk.unlit)),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (box.maxWidth - WbSpace.s2).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: WbText(
                    foot,
                    type: WbType.label11,
                    color: WbInk.stageGlow,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// The picture on a night's own page. It opens on the real photo, if its owner
/// chose to show it, with a key to switch to the pixels.
///
/// The real photo can show other people's faces, so leave [showsOriginal] off
/// unless the owner turned it on. Never use it in a feed, a list or on a share
/// card.
class WbNightPhoto extends StatefulWidget {
  /// A picture spoken as [alt].
  const WbNightPhoto({
    required this.alt,
    this.image,
    this.showsOriginal = false,
    this.category = WbCategory.music,
    this.scene,
    this.seed,
    this.height = 200,
    this.photoLabel = 'See photo',
    this.pixelsLabel = 'See pixels',
    super.key,
  });

  /// What the picture shows, for screen readers.
  final String alt;

  /// The photo.
  final ImageProvider<Object>? image;

  /// Whether the owner lets people see the real photo. Without an [image] a
  /// smooth drawing stands in for it.
  final bool showsOriginal;

  /// Sets the middle ink.
  final WbCategory category;

  /// The scene to paint when there is no [image].
  final WbScene? scene;

  /// Decides the scene and its details. Null uses [alt].
  final String? seed;

  /// The height of the picture.
  final double height;

  /// The key that shows the real photo.
  final String photoLabel;

  /// The key that shows the pixels.
  final String pixelsLabel;

  @override
  State<WbNightPhoto> createState() => _WbNightPhotoState();
}

class _WbNightPhotoState extends State<WbNightPhoto> {
  bool _pixels = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return WbBox(
      style: WbBoxStyle(
        lines: WbLines.all(WbLine(WbTheme.of(context).outline)),
        radius: const BorderRadius.all(Radius.circular(WbRadius.window)),
        clip: true,
      ),
      child: Stack(
        children: [
          WbDitherPhoto(
            alt: w.alt,
            image: w.image,
            category: w.category,
            scene: w.scene,
            seed: w.seed,
            height: w.height,
            original: w.showsOriginal && !_pixels,
          ),
          if (w.showsOriginal)
            Positioned(
              right: WbSpace.s2,
              top: WbSpace.s2,
              child: WbButton(
                _pixels ? w.photoLabel : w.pixelsLabel,
                icon: _pixels ? WbIcons.image : WbIcons.sliders,
                onPressed: () => setState(() => _pixels = !_pixels),
              ),
            ),
        ],
      ),
    );
  }
}
