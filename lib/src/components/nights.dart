import 'dart:async';

import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/cells.dart';
import '../foundation/layouts.dart';
import '../foundation/patterns.dart';
import '../foundation/text.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'art.dart';
import 'band.dart';
import 'button.dart';
import 'dither_photo.dart';
import 'field.dart';
import 'people.dart';

/// A run of bands worn up an arm, newest at the top, that bleeds off both
/// sides of a flush window.
class WbBandStack extends StatelessWidget {
  /// Stacks [bands], newest first.
  const WbBandStack({required this.bands, this.onBand, super.key});

  /// The nights, newest first.
  final List<WbBandData> bands;

  /// Called with a band that was tapped.
  final ValueChanged<WbBandData>? onBand;

  @override
  Widget build(BuildContext context) => WbBox(
    style: const WbBoxStyle(clip: true),
    child: Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: WbSpace.s3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: WbSpace.s2,
            children: [
              for (final b in bands)
                Bleed(
                  by: 5,
                  child: WbBand(
                    b,
                    onTap: onBand == null ? null : () => onBand!(b),
                  ),
                ),
            ],
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: PixelArtBox(art: CheckerArt(Color(0x40000000), edges: 4)),
          ),
        ),
      ],
    ),
  );
}

/// The band before it is printed: the large band on top, a tear line, and the
/// blanks to fill in below. It is the whole log form.
///
/// Put the stars first and the note second. One slip per screen.
class WbSlip extends StatelessWidget {
  /// A slip for [band].
  const WbSlip({
    required this.band,
    required this.children,
    this.label = 'Fill in your band',
    super.key,
  });

  /// What will be printed. Leave the rating out until it is.
  final WbBandData band;

  /// The blanks.
  final List<Widget> children;

  /// The spoken name.
  final String label;

  static bool _ruled(Widget w) => w is WbField && w.style != WbFieldStyle.box;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final hole = SizedBox.square(
      dimension: 14,
      child: WbBox(
        style: WbBoxStyle(
          color: c.canvas,
          lines: WbLines.all(WbLine(c.outline)),
          radius: const BorderRadius.all(Radius.circular(7)),
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: WbBox(
        style: WbBoxStyle(
          color: c.content,
          lines: WbLines.all(WbLine(c.outline)),
          radius: const BorderRadius.all(Radius.circular(WbRadius.window)),
          clip: true,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WbBand(band, large: true, flat: true),
            SizedBox(
              height: 2,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: WbBox(
                      style: WbBoxStyle(
                        lines: WbLines(
                          top: WbLine(c.outline, width: 2, dashed: true),
                        ),
                      ),
                    ),
                  ),
                  Positioned(left: -9, top: -7, child: hole),
                  Positioned(right: -9, top: -7, child: hole),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(WbSpace.s4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, w) in children.indexed) ...[
                    if (i > 0)
                      SizedBox(
                        height: _ruled(w) && _ruled(children[i - 1])
                            ? WbSpace.s6
                            : WbSpace.s3,
                      ),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      heightFactor: 1,
                      child: w,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One friend's night in the feed: who, the band, then their words beside a
/// small picture.
///
/// Two fit on a phone. A note stops after three lines; the rest is on the
/// night's own page.
class WbNightCard extends StatelessWidget {
  /// The night of [name].
  const WbNightCard({
    required this.name,
    required this.handle,
    required this.when,
    required this.band,
    required this.onLike,
    required this.onReply,
    this.onBand,
    this.face = 0,
    this.note,
    this.liked = false,
    this.showPhoto = true,
    this.photo,
    this.scene,
    this.seed,
    this.photoAlt,
    this.wentTo = 'went to',
    this.likeLabel = 'Like',
    this.likedLabel = 'Liked',
    this.replyLabel = 'Reply',
    super.key,
  });

  /// The first name.
  final String name;

  /// The handle, with the @.
  final String handle;

  /// When, in words.
  final String when;

  /// The night.
  final WbBandData band;

  /// Called by the heart. Null disables it.
  final VoidCallback? onLike;

  /// Called by the reply button. Null disables it.
  final VoidCallback? onReply;

  /// Called when the band is tapped.
  final VoidCallback? onBand;

  /// Which of their six faces.
  final int face;

  /// What they wrote.
  final String? note;

  /// Whether you liked it.
  final bool liked;

  /// Whether there is a picture beside the note.
  final bool showPhoto;

  /// Their photo. It is always shown in dots here.
  final ImageProvider<Object>? photo;

  /// The scene to paint when there is no [photo].
  final WbScene? scene;

  /// Decides the scene and its details. Null uses the act.
  final String? seed;

  /// What the picture shows, for screen readers. Null names the act.
  final String? photoAlt;

  /// The words after the name.
  final String wentTo;

  /// The spoken name of the heart.
  final String likeLabel;

  /// The spoken name of the heart once it is filled.
  final String likedLabel;

  /// The spoken name of the reply button.
  final String replyLabel;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: WbBox(
        style: WbBoxStyle(
          color: c.content,
          lines: WbLines.all(WbLine(c.outline)),
          radius: const BorderRadius.all(Radius.circular(WbRadius.window)),
        ),
        padding: const EdgeInsets.all(WbSpace.s3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: WbSpace.s2,
          children: [
            Row(
              spacing: WbSpace.s1,
              children: [
                ExcludeSemantics(
                  child: WbAvatar(handle: handle, face: face),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: WbSpace.s1,
                    ),
                    child: MergeSemantics(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WbText(
                            '$name $wentTo',
                            type: WbType.pixel16,
                            color: c.ink,
                          ),
                          WbText(
                            '$handle · $when',
                            type: WbType.label14,
                            color: c.inkMuted,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                WbIconButton(
                  WbIcons.heart,
                  label: liked ? likedLabel : likeLabel,
                  on: liked,
                  onPressed: onLike,
                ),
                WbIconButton(
                  WbIcons.message,
                  label: replyLabel,
                  onPressed: onReply,
                ),
              ],
            ),
            WbBand(band, onTap: onBand),
            if (note != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: WbSpace.s3,
                children: [
                  Expanded(
                    child: WbText(
                      note!,
                      type: WbType.note,
                      color: c.ink,
                      maxLines: 3,
                      wrap: WbWrap.pretty,
                    ),
                  ),
                  if (showPhoto)
                    SizedBox(
                      width: 96,
                      child: WbBox(
                        style: WbBoxStyle(
                          lines: WbLines.all(WbLine(c.outline)),
                          radius: const BorderRadius.all(
                            Radius.circular(WbRadius.band),
                          ),
                          clip: true,
                        ),
                        child: WbDitherPhoto(
                          height: 84,
                          category: band.category,
                          image: photo,
                          scene: scene,
                          seed: seed ?? band.act,
                          alt: photoAlt ?? 'Photo from ${band.act}',
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Feeds [child] out from the top in steps, like a band from a printer.
///
/// It takes its full room from the start. With reduced motion the child
/// appears whole.
class WbPrintOut extends StatefulWidget {
  /// Prints [child] when it first shows.
  const WbPrintOut({
    required this.child,
    this.steps = 8,
    this.duration = const Duration(milliseconds: 400),
    this.onDone,
    super.key,
  });

  /// What is printed.
  final Widget child;

  /// The number of steps.
  final int steps;

  /// How long it takes.
  final Duration duration;

  /// Called once it is out.
  final VoidCallback? onDone;

  @override
  State<WbPrintOut> createState() => _WbPrintOutState();
}

class _WbPrintOutState extends State<WbPrintOut> {
  int _step = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_step >= widget.steps) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _timer?.cancel();
      _step = widget.steps;
      scheduleMicrotask(() => widget.onDone?.call());
      return;
    }
    _timer ??= Timer.periodic(widget.duration ~/ widget.steps, (t) {
      setState(() => _step++);
      if (_step >= widget.steps) {
        t.cancel();
        widget.onDone?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    clipper: _Out(_step >= widget.steps ? null : _step / widget.steps),
    child: widget.child,
  );
}

/// Shows a share of the height, or everything and the shadow when null.
class _Out extends CustomClipper<Rect> {
  const _Out(this.share);

  final double? share;

  @override
  Rect getClip(Size size) {
    final all = (Offset.zero & size).inflate(WbSpace.s8);
    return share == null
        ? all
        : Rect.fromLTRB(
            all.left,
            all.top,
            all.right,
            (size.height * share!).roundToDouble(),
          );
  }

  @override
  bool shouldReclip(_Out old) => old.share != share;
}
