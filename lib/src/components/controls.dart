import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/layouts.dart';
import '../foundation/text.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'art.dart';
import 'pressable.dart';

/// One key of a [WbSegmented].
@immutable
class WbOption<T> {
  /// A key for [value]. With an [icon], [label] is only spoken.
  const WbOption(this.value, this.label, {this.icon});

  /// What choosing it means.
  final T value;

  /// The words on it, or its spoken name.
  final String label;

  /// An icon instead of words.
  final WbIcons? icon;
}

/// Two to four joined keys where exactly one stays down.
///
/// Use it to change the range or the view of the window it sits in, not to
/// move between screens.
class WbSegmented<T> extends StatelessWidget {
  /// Shows [options] with [value] pushed in.
  const WbSegmented({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The spoken name of the group.
  final String label;

  /// The keys, from the start.
  final List<WbOption<T>> options;

  /// The key that is down.
  final T value;

  /// Called with the value of a key that was pressed.
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    const round = Radius.circular(WbRadius.control);
    final at = options.indexWhere((o) => o.value == value);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: OverlapFlex(
        overlap: 1,
        top: at < 0 ? null : at,
        children: [
          for (final (i, o) in options.indexed)
            Pressable(
              onTap: () => onChanged(o.value),
              label: o.label,
              semantics: SemanticsProperties(
                inMutuallyExclusiveGroup: true,
                checked: i == at,
              ),
              builder: (context, down, focused) {
                final on = i == at || down;
                final ink = on ? c.onAccent : c.ink;
                return Sunk(
                  down: on,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    child: WbBox(
                      style: WbBoxStyle(
                        color: on ? c.accent : c.surface,
                        lines: WbLines.all(WbLine(c.outline)),
                        radius: BorderRadius.horizontal(
                          left: i == 0 ? round : Radius.zero,
                          right: i == options.length - 1 ? round : Radius.zero,
                        ),
                        shadows: on ? c.sunkAccent : c.raised,
                        focusRing: focused ? c.focusRing : null,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: WbSpace.s3,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: o.icon != null
                            ? WbIcon(o.icon!, color: ink)
                            : WbText(
                                o.label,
                                type: WbType.pixel16,
                                color: ink,
                                align: TextAlign.center,
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// A switch with a lamp, for a setting that applies the moment it moves.
///
/// The cap reads ON or OFF, so the lamp is never the only sign. Inside a form
/// with a save button, use a [WbCheckbox].
class WbToggle extends StatelessWidget {
  /// A switch for the setting called [label].
  const WbToggle({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hideLabel = false,
    this.onWord = 'ON',
    this.offWord = 'OFF',
    super.key,
  });

  /// The name of the setting.
  final String label;

  /// Whether it is on.
  final bool value;

  /// Called with the new state. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Only speaks [label] instead of showing it.
  final bool hideLabel;

  /// The word on the cap when it is on.
  final String onWord;

  /// The word on the cap when it is off.
  final String offWord;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final works = onChanged != null;
    Widget cap(bool down) => SizedBox(
      width: 38,
      height: 22,
      child: WbBox(
        style: WbBoxStyle(
          color: !works
              ? c.surface
              : down
              ? WbColors.day.surfaceSunk
              : WbInk.onStage,
          radius: const BorderRadius.all(Radius.circular(2)),
        ),
        // The cap is a drawing of fixed size, so its word does not grow.
        child: MediaQuery.withNoTextScaling(
          child: Center(
            child: WbText(
              value ? onWord : offWord,
              type: WbType.label11.withLineHeight(22),
              color: works ? WbInk.onBand : c.inkMuted,
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
    final led = Expanded(
      child: Center(
        child: SizedBox.square(
          dimension: 12,
          child: WbBox(
            style: WbBoxStyle(
              color: value && works ? const Color(0x4037E07F) : null,
            ),
            padding: const EdgeInsets.all(2),
            child: WbBox(
              style: WbBoxStyle(
                color: value && works ? WbInk.stage : WbInk.unlit,
              ),
              child: value && works
                  ? const WbBox(style: WbBoxStyle(color: WbInk.led))
                  : null,
            ),
          ),
        ),
      ),
    );
    return Pressable(
      enabled: works,
      onTap: () => onChanged?.call(!value),
      label: label,
      semantics: SemanticsProperties(toggled: value),
      builder: (context, down, focused) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: WbBox(
          style: WbBoxStyle(focusRing: focused ? c.focusRing : null),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 64,
                height: 28,
                child: WbBox(
                  style: WbBoxStyle(
                    color: works ? WbInk.stage : c.surfaceSunk,
                    lines: WbLines.all(WbLine(c.outline, dashed: !works)),
                    radius: const BorderRadius.all(
                      Radius.circular(WbRadius.control),
                    ),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Row(
                    textDirection: TextDirection.ltr,
                    children: value ? [led, cap(down)] : [cap(down), led],
                  ),
                ),
              ),
              if (!hideLabel) ...[
                const SizedBox(width: WbSpace.s3),
                Flexible(
                  child: WbText(
                    label,
                    type: WbType.label14.withLineHeight(20),
                    color: works ? c.ink : c.inkMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A sunken box with a pixel tick, for yes-or-no answers inside a form.
///
/// Write [label] as a statement, so that a tick means yes.
class WbCheckbox extends StatelessWidget {
  /// A box for the statement [label].
  const WbCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The statement.
  final String label;

  /// Whether it is ticked.
  final bool value;

  /// Called with the new state. Null disables the box.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final works = onChanged != null;
    return Pressable(
      enabled: works,
      onTap: () => onChanged?.call(!value),
      label: label,
      semantics: SemanticsProperties(checked: value),
      builder: (context, down, focused) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: WbBox(
          style: WbBoxStyle(focusRing: focused ? c.focusRing : null),
          padding: const EdgeInsets.fromLTRB(0, 6, 0, 8),
          child: Align(
            alignment: Alignment.topLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox.square(
                  dimension: 28,
                  child: WbBox(
                    style: WbBoxStyle(
                      color: down || !works ? c.surfaceSunk : c.content,
                      lines: WbLines.all(WbLine(c.outline, dashed: !works)),
                      radius: const BorderRadius.all(
                        Radius.circular(WbRadius.band),
                      ),
                      shadows: works ? c.sunk : const [],
                    ),
                    child: value
                        ? Center(
                            child: WbIcon(
                              WbIcons.check,
                              color: works ? c.ink : c.inkMuted,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: WbSpace.s3),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: WbText(
                      label,
                      type: WbType.label14.withLineHeight(24),
                      color: works ? c.ink : c.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small key for filtering or tagging. A selected one is inverted.
///
/// Let chips wrap onto a second line; do not scroll them sideways.
class WbChip extends StatelessWidget {
  /// A chip that says [label].
  const WbChip(
    String this.label, {
    this.selected = false,
    this.onTap,
    super.key,
  }) : category = null;

  /// A chip with the colour and the word of [category].
  const WbChip.category(
    WbCategory this.category, {
    this.label,
    this.selected = false,
    this.onTap,
    super.key,
  });

  /// The words. Null uses the word of the [category].
  final String? label;

  /// Adds the colour of a kind of night.
  final WbCategory? category;

  /// Whether it is chosen.
  final bool selected;

  /// Called when pressed. Null makes the chip a plain tag.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    Widget chip(bool down, bool focused) => Sunk(
      down: selected || down,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: WbBox(
          style: WbBoxStyle(
            color: selected ? c.select : c.content,
            lines: WbLines.all(WbLine(c.outline)),
            radius: const BorderRadius.all(Radius.circular(WbRadius.control)),
            shadows: selected || down ? const [] : c.edge,
            focusRing: focused ? c.focusRing : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: WbSpace.s3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (category != null) ...[
                SizedBox.square(
                  dimension: 12,
                  child: WbBox(
                    style: WbBoxStyle(
                      color: category!.color,
                      lines: const WbLines.all(WbLine(WbInk.onBand)),
                    ),
                  ),
                ),
                const SizedBox(width: WbSpace.s2),
              ],
              Flexible(
                child: WbText(
                  label ?? category!.word,
                  type: WbType.label14,
                  color: selected ? c.onSelect : c.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return onTap == null
        ? Semantics(
            container: true,
            selected: selected ? true : null,
            child: chip(false, false),
          )
        : Pressable(
            onTap: onTap,
            semantics: SemanticsProperties(button: true, selected: selected),
            builder: (context, down, focused) => chip(down, focused),
          );
  }
}
