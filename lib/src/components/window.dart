import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/layouts.dart';
import '../foundation/snapped_scroll.dart';
import '../foundation/text.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'art.dart';
import 'pressable.dart';

/// The title bar of a window.
enum WbTone {
  /// Black, for anything at rest.
  ink,

  /// Violet with grooves, for the one window that waits for an answer.
  active,

  /// Cream, for quiet groups.
  plain,
}

/// The container for everything on the canvas.
///
/// A screen is a stack of windows with 16 or 24px between them. Windows never
/// go inside windows.
class WbWindow extends StatelessWidget {
  /// A window around [child].
  const WbWindow({
    required this.child,
    this.title,
    this.tone = WbTone.ink,
    this.footer = const [],
    this.flush = false,
    this.onClose,
    this.closeLabel = 'Close',
    this.floats = false,
    this.scrolls = false,
    super.key,
  });

  /// The words in the title bar. Null leaves the bar out.
  final String? title;

  /// Ink, active or plain.
  final WbTone tone;

  /// Objects in the bar at the bottom, spread from left to right.
  final List<Widget> footer;

  /// Leaves out the padding, for lists and stacks.
  final bool flush;

  /// Shows a close button. Set it only when closing works.
  final VoidCallback? onClose;

  /// The spoken name of the close button.
  final String closeLabel;

  /// Whether it has the hard shadow of a dialog.
  final bool floats;

  /// Whether the content scrolls when it does not fit.
  final bool scrolls;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final (fill, ink) = switch (tone) {
      WbTone.ink => (c.title, c.onTitle),
      WbTone.active => (c.titleActive, c.onTitle),
      WbTone.plain => (c.surface, c.ink),
    };
    Widget content = Padding(
      padding: flush ? EdgeInsets.zero : const EdgeInsets.all(WbSpace.s4),
      child: child,
    );
    if (scrolls) {
      content = Flexible(child: SnappedScrollView(child: content));
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: WbBox(
        style: WbBoxStyle(
          color: c.content,
          lines: WbLines.all(WbLine(c.outline)),
          radius: const BorderRadius.all(Radius.circular(WbRadius.window)),
          shadows: floats ? c.popShadow : const [],
          clip: true,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: WbBox(
                  style: WbBoxStyle(
                    color: fill,
                    lines: WbLines(bottom: WbLine(c.outline)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: WbSpace.s2),
                  child: TitleStrip(
                    gap: WbSpace.s3,
                    groove: tone == WbTone.ink ? const Color(0x00000000) : ink,
                    title: Semantics(
                      header: true,
                      child: WbText(
                        title!,
                        type: WbType.pixel16,
                        color: ink,
                        align: TextAlign.center,
                      ),
                    ),
                    trailing: onClose == null
                        ? null
                        : _Close(onClose: onClose!, label: closeLabel),
                  ),
                ),
              ),
            content,
            if (footer.isNotEmpty)
              WbBox(
                style: WbBoxStyle(
                  color: c.surface,
                  lines: WbLines(top: WbLine(c.outline)),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: WbSpace.s3,
                  horizontal: WbSpace.s4,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: WbSpace.s2,
                  runSpacing: WbSpace.s2,
                  children: footer,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Close extends StatelessWidget {
  const _Close({required this.onClose, required this.label});

  final VoidCallback onClose;
  final String label;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onClose,
    label: label,
    builder: (context, down, focused) => SizedBox.square(
      dimension: 24,
      child: WbBox(
        style: WbBoxStyle(
          color: down ? WbColors.day.surfaceSunk : WbInk.onStage,
          lines: const WbLines.all(WbLine(WbInk.onBand)),
          radius: const BorderRadius.all(Radius.circular(2)),
          focusRing: focused ? WbTheme.of(context).focusRing : null,
        ),
        child: const Center(
          child: WbIcon(WbIcons.close, size: 18, color: WbInk.onBand),
        ),
      ),
    ),
  );
}

/// A question that has to be answered before anything else.
///
/// Name both buttons by what they do, never OK and Cancel. The safe choice is
/// the primary one. Show it with [showWbDialog].
class WbDialog extends StatelessWidget {
  /// Asks something in [child], answered by one or two [actions].
  const WbDialog({
    required this.title,
    required this.child,
    required this.actions,
    this.sprite,
    this.onClose,
    this.closeLabel = 'Close',
    super.key,
  });

  /// The words in the title bar.
  final String title;

  /// One sentence.
  final Widget child;

  /// One or two buttons.
  final List<Widget> actions;

  /// A drawing beside the sentence.
  final WbSprites? sprite;

  /// Shows a close button.
  final VoidCallback? onClose;

  /// The spoken name of the close button.
  final String closeLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    scopesRoute: true,
    namesRoute: true,
    label: title,
    child: WbWindow(
      title: title,
      tone: WbTone.active,
      onClose: onClose,
      closeLabel: closeLabel,
      floats: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sprite != null) ...[
                WbSprite(sprite!, size: 48),
                const SizedBox(width: WbSpace.s4),
              ],
              Expanded(child: child),
            ],
          ),
          const SizedBox(height: WbSpace.s6),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: WbSpace.s2,
            runSpacing: WbSpace.s2,
            children: actions,
          ),
        ],
      ),
    ),
  );
}

/// Shows a [WbDialog] over the page. It appears at once, without a fade.
///
/// The colours are those around [context]. With [dismissible], Escape or a tap
/// beside it closes it without an answer; [barrierLabel] is the spoken name of
/// that.
Future<T?> showWbDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = false,
  String barrierLabel = 'Close',
}) {
  final mode = WbTheme.modeOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierColor: const Color(0x00000000),
    barrierDismissible: dismissible,
    barrierLabel: barrierLabel,
    transitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => WbTheme(
      mode: mode,
      child: Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: SafeArea(
          minimum: const EdgeInsets.all(WbSpace.s4),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: SnappedScrollView(child: builder(context)),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A window docked to the bottom of the screen, for picking one thing without
/// leaving the page. The page behind goes under one flat dark layer.
///
/// It fills the space it is in, so put it in a [Stack] over the page or show
/// it with [showWbSheet]. A sheet never opens another sheet.
class WbSheet extends StatelessWidget {
  /// A sheet around [child].
  const WbSheet({
    required this.title,
    required this.child,
    this.footer = const [],
    this.onClose,
    this.closeLabel = 'Close',
    super.key,
  });

  /// The words in the title bar.
  final String title;

  /// The content. Put a search box first.
  final Widget child;

  /// Objects in the bar at the bottom.
  final List<Widget> footer;

  /// Called by the close button and by a tap on the dark layer.
  final VoidCallback? onClose;

  /// The spoken name of the close button.
  final String closeLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    scopesRoute: true,
    namesRoute: true,
    label: title,
    child: Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onClose,
          child: WbBox(
            style: WbBoxStyle(color: _asBlended(WbTheme.of(context).scrim)),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(WbSpace.s2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: WbWindow(
                  title: title,
                  tone: WbTone.active,
                  flush: true,
                  scrolls: true,
                  onClose: onClose,
                  closeLabel: closeLabel,
                  footer: footer,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Shows a [WbSheet] over the page. It appears at once, without a slide.
///
/// The colours are those around [context]. Escape closes it too, unless
/// [dismissible] is false. [barrierLabel] is the spoken name of closing it.
Future<T?> showWbSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
  String barrierLabel = 'Close',
}) {
  final mode = WbTheme.modeOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierColor: const Color(0x00000000),
    barrierDismissible: dismissible,
    barrierLabel: barrierLabel,
    transitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => WbTheme(
      mode: mode,
      child: Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: builder(context),
      ),
    ),
  );
}

/// The bar at the top of every screen: a title between grooves, with one
/// button at each end at most.
class WbAppBar extends StatelessWidget {
  /// A bar that says [title], or shows the [wordmark] without one.
  const WbAppBar({
    this.title,
    this.wordmark = 'wristband',
    this.leading,
    this.trailing,
    super.key,
  });

  /// The title of the screen. Leave it out on the first one.
  final String? title;

  /// The name of the app, printed large when there is no [title].
  final String wordmark;

  /// The button before the title, such as back.
  final Widget? leading;

  /// The button after the title.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: WbBox(
        style: WbBoxStyle(
          color: c.surface,
          lines: WbLines(bottom: WbLine(c.outline)),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: WbSpace.s2,
          horizontal: WbSpace.s4,
        ),
        child: TitleStrip(
          gap: WbSpace.s2,
          groove: c.ink,
          leading: leading,
          trailing: trailing,
          title: Semantics(
            header: true,
            child: WbText(
              title ?? wordmark,
              type: title == null ? WbType.wordmark : WbType.title,
              color: c.ink,
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Browsers multiply a colour by its opacity in whole steps before they blend
/// it. Doing the same keeps the page under a sheet on the same values.
Color _asBlended(Color c) {
  final a = (c.a * 255).round() / 255;
  double at(double v) => (v * a * 255).round() / 255 / a;
  return Color.from(alpha: a, red: at(c.r), green: at(c.g), blue: at(c.b));
}
