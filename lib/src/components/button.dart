import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/text.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'art.dart';
import 'pressable.dart';

/// The look of a key.
enum WbButtonVariant {
  /// Cream. Everything that is not one of the others.
  plain,

  /// Violet. Once per screen, for the thing the screen is for.
  primary,

  /// Pink. Deleting, blocking, leaving.
  danger,
}

/// How a key looks in a given state. Shared by every kind of key.
({WbBoxStyle box, Color ink, bool down}) keyStyle(
  WbColors c,
  WbButtonVariant variant, {
  required bool enabled,
  required bool down,
  required bool focused,
}) {
  const radius = BorderRadius.all(Radius.circular(WbRadius.control));
  if (!enabled) {
    return (
      box: WbBoxStyle(
        color: c.surfaceSunk,
        lines: WbLines.all(WbLine(c.outline, dashed: true)),
        radius: radius,
      ),
      ink: c.inkMuted,
      down: false,
    );
  }
  final (Color fill, Color ink, List<WbShadow> shadows) = switch (variant) {
    WbButtonVariant.plain => (
      down ? c.surfaceSunk : c.surface,
      c.ink,
      down ? c.sunk : c.raised,
    ),
    WbButtonVariant.primary => (
      c.accent,
      c.onAccent,
      down ? c.sunkAccent : c.raisedAccent,
    ),
    WbButtonVariant.danger => (
      c.danger,
      c.onDanger,
      down ? const <WbShadow>[] : c.edge,
    ),
  };
  return (
    box: WbBoxStyle(
      color: fill,
      lines: WbLines.all(WbLine(c.outline)),
      radius: radius,
      shadows: shadows,
      focusRing: focused ? c.focusRing : null,
    ),
    ink: ink,
    down: down,
  );
}

/// A moulded key that moves down 2px when pressed, at once.
///
/// Start the [label] with a verb, in sentence case. Use
/// [WbButtonVariant.primary] once per screen. A disabled button, one without
/// an [onPressed], says what is missing.
class WbButton extends StatelessWidget {
  /// A key that says [label].
  const WbButton(
    this.label, {
    required this.onPressed,
    this.variant = WbButtonVariant.plain,
    this.icon,
    this.iconColor,
    this.block = false,
    this.pressed = false,
    this.minHeight = 44,
    this.padding = WbSpace.s4,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  /// The words on the key.
  final String label;

  /// Called when pressed. Null disables the key.
  final VoidCallback? onPressed;

  /// Plain, primary or danger.
  final WbButtonVariant variant;

  /// An icon before the words.
  final WbIcons? icon;

  /// The ink of the icon, or null for the ink of the words.
  final Color? iconColor;

  /// Whether it is as wide as its parent.
  final bool block;

  /// Keeps it pushed in.
  final bool pressed;

  /// The smallest height.
  final double minHeight;

  /// Space at the left and right end.
  final double padding;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The focus node, if you keep your own.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final key = Pressable(
      enabled: onPressed != null,
      onTap: onPressed,
      autofocus: autofocus,
      focusNode: focusNode,
      builder: (context, down, focused) {
        final look = keyStyle(
          c,
          variant,
          enabled: onPressed != null,
          down: down || pressed,
          focused: focused,
        );
        return Sunk(
          down: look.down,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: WbBox(
              style: look.box,
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    WbIcon(icon!, color: iconColor ?? look.ink),
                    const SizedBox(width: WbSpace.s2),
                  ],
                  Flexible(
                    child: WbText(
                      label,
                      type: WbType.pixel16,
                      color: look.ink,
                      align: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    return block ? SizedBox(width: double.infinity, child: key) : key;
  }
}

/// A 44px square key that holds one icon.
///
/// Use it where the icon is already familiar: back, close, like, more, share.
/// [on] keeps it pushed in for a lasting state, and fills a heart.
class WbIconButton extends StatelessWidget {
  /// A key with [icon], spoken as [label].
  const WbIconButton(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.variant = WbButtonVariant.plain,
    this.on = false,
    this.focusNode,
    super.key,
  });

  /// The icon.
  final WbIcons icon;

  /// The spoken name.
  final String label;

  /// Called when pressed. Null disables the key.
  final VoidCallback? onPressed;

  /// Plain, primary or danger.
  final WbButtonVariant variant;

  /// Whether it stays pushed in.
  final bool on;

  /// The focus node, if you keep your own.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final liked = icon == WbIcons.heart && on;
    return Pressable(
      enabled: onPressed != null,
      onTap: onPressed,
      label: label,
      focusNode: focusNode,
      semantics: on
          ? const SemanticsProperties(button: true, toggled: true)
          : null,
      builder: (context, down, focused) {
        final look = keyStyle(
          c,
          variant,
          enabled: onPressed != null,
          down: down || on,
          focused: focused,
        );
        return Sunk(
          down: look.down,
          child: SizedBox.square(
            dimension: 44,
            child: WbBox(
              style: look.box,
              child: Center(
                child: WbIcon(
                  liked ? WbIcons.heartFull : icon,
                  color: liked && onPressed != null ? c.liked : look.ink,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
