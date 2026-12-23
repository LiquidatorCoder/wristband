import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/hit_slop.dart';
import '../foundation/layouts.dart';
import '../foundation/patterns.dart';
import '../foundation/snapped_scroll.dart';
import '../foundation/text.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'art.dart';
import 'button.dart';
import 'pressable.dart';

/// One tab of a [WbTabBar].
@immutable
class WbTab {
  /// A tab with a drawing and a word.
  const WbTab({required this.id, required this.label, required this.sprite});

  /// What [WbTabBar.active] and [WbTabBar.onChanged] use.
  final String id;

  /// The word under the drawing.
  final String label;

  /// The drawing.
  final WbSprites sprite;
}

/// The taskbar at the bottom: a Log button, three pictured tabs and a clock.
class WbTabBar extends StatelessWidget {
  /// A bar with the tab called [active] pushed in.
  const WbTabBar({
    required this.active,
    required this.onChanged,
    required this.onLog,
    this.tabs = defaultTabs,
    this.logLabel = 'Log',
    this.clock,
    this.quiet = false,
    super.key,
  });

  /// Home, Explore and You.
  static const List<WbTab> defaultTabs = [
    WbTab(id: 'home', label: 'Home', sprite: WbSprites.home),
    WbTab(id: 'explore', label: 'Explore', sprite: WbSprites.lens),
    WbTab(id: 'you', label: 'You', sprite: WbSprites.pass),
  ];

  /// The id of the tab that is pushed in.
  final String active;

  /// Called with the id of a tab that was pressed.
  final ValueChanged<String> onChanged;

  /// Called by the Log button.
  final VoidCallback onLog;

  /// The tabs.
  final List<WbTab> tabs;

  /// The word on the Log button.
  final String logLabel;

  /// Two short lines at the end, such as a date and a time. They go away
  /// first when the text size is large.
  final (String, String)? clock;

  /// Makes the Log button cream, on a screen that has its own primary button.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final scale =
        (MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling).scale(
          10,
        ) /
        10;
    final direction = Directionality.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 68),
      child: WbBox(
        style: WbBoxStyle(
          color: c.surface,
          lines: WbLines(top: WbLine(c.outline)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.max(97, MediaQuery.sizeOf(context).width / 3),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    WbSpace.s2,
                    0,
                    WbSpace.s2,
                    2,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: WbButton(
                      logLabel,
                      icon: WbIcons.plus,
                      iconColor: quiet ? c.accentText : null,
                      variant: quiet
                          ? WbButtonVariant.plain
                          : WbButtonVariant.primary,
                      minHeight: 48,
                      padding: WbSpace.s3,
                      onPressed: onLog,
                    ),
                  ),
                ),
              ),
              for (final t in tabs) Expanded(child: _tab(c, t, t.id == active)),
              if (clock != null && scale <= 1.3)
                WbBox(
                  style: WbBoxStyle(
                    lines: WbLines.start(WbLine(c.outline), direction),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: WbSpace.s3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      WbText(clock!.$1, type: WbType.label11, color: c.ink),
                      WbText(clock!.$2, type: WbType.label11, color: c.ink),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(WbColors c, WbTab tab, bool on) => Pressable(
    onTap: () => onChanged(tab.id),
    semantics: SemanticsProperties(button: true, selected: on),
    builder: (context, down, focused) {
      final sunk = on || down;
      return WbBox(
        style: WbBoxStyle(
          color: sunk ? c.surfaceSunk : c.surface,
          lines: WbLines.start(WbLine(c.outline), Directionality.of(context)),
          shadows: sunk ? c.sunk : [WbShadow(c.bevelLight, 2, 2, inset: true)],
          focusRing: focused ? c.focusRing : null,
          focusGap: -6,
        ),
        padding: EdgeInsets.only(top: sunk ? 8 : 4, bottom: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WbSprite(tab.sprite),
            const SizedBox(height: 2),
            WbText(
              tab.label,
              type: WbType.label11,
              color: on ? c.ink : c.inkMuted,
              maxLines: 1,
            ),
          ],
        ),
      );
    },
  );
}

/// One line in a list inside a flush window, split by dashed rules.
class WbListRow extends StatelessWidget {
  /// A row that says [title].
  const WbListRow({
    required this.title,
    this.sub,
    this.leading,
    this.value,
    this.chevron = false,
    this.selected = false,
    this.divider = true,
    this.onTap,
    super.key,
  });

  /// The first line.
  final String title;

  /// The second line.
  final String? sub;

  /// A sprite or an avatar.
  final Widget? leading;

  /// A short text at the end.
  final String? value;

  /// An arrow at the end, when the row opens something.
  final bool chevron;

  /// Inverts the row. Only one row in a list is ever selected.
  final bool selected;

  /// The dashed rule below. Leave it out on the last row.
  final bool divider;

  /// Called when pressed. Null makes the row plain text.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    Widget row(bool down, bool focused) {
      final ink = selected ? c.onSelect : c.ink;
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WbText(title, type: WbType.pixel16, maxLines: 1),
          if (sub != null)
            WbText(
              sub!,
              type: WbType.label14,
              color: selected ? ink : c.inkMuted,
              maxLines: 1,
            ),
        ],
      );
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: WbBox(
          style: WbBoxStyle(
            color: selected
                ? c.select
                : down
                ? c.surfaceSunk
                : null,
            lines: WbLines(
              bottom: divider ? WbLine(c.outline, dashed: true) : null,
            ),
            focusRing: focused ? c.focusRing : null,
            focusGap: -6,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: WbSpace.s2,
            horizontal: WbSpace.s4,
          ),
          child: WbInkScope(
            color: ink,
            child: Row(
              spacing: WbSpace.s3,
              children: [
                ?leading,
                Expanded(
                  child: value == null
                      ? words
                      : NaturalAndRest(
                          gap: WbSpace.s3,
                          start: words,
                          end: WbText(
                            value!,
                            type: WbType.pixel16,
                            maxLines: 1,
                          ),
                        ),
                ),
                if (chevron)
                  WbIcon(
                    rtlOf(context) ? WbIcons.chevronLeft : WbIcons.chevronRight,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    if (onTap == null) {
      return MergeSemantics(
        child: Semantics(
          selected: selected ? true : null,
          child: row(false, false),
        ),
      );
    }
    return Pressable(
      onTap: onTap,
      semantics: SemanticsProperties(
        button: true,
        selected: selected ? true : null,
      ),
      builder: (context, down, focused) => row(down, focused),
    );
  }
}

/// An area of fixed height with the yellow scrollbar always showing.
///
/// Use it inside a window for long lists, such as a setlist. Screens scroll
/// normally, without the bar. Never put one inside another.
class WbScrollPane extends StatefulWidget {
  /// Scrolls [child] inside [height].
  const WbScrollPane({
    required this.height,
    required this.label,
    required this.child,
    this.controller,
    super.key,
  });

  /// The height in logical pixels.
  final double height;

  /// The spoken name of the area.
  final String label;

  /// What scrolls.
  final Widget child;

  /// The scroll controller, if you keep your own.
  final ScrollController? controller;

  @override
  State<WbScrollPane> createState() => _WbScrollPaneState();
}

class _WbScrollPaneState extends State<WbScrollPane> {
  ScrollController? _own;
  final FocusNode _focus = FocusNode();
  bool _ring = false;

  ScrollController get _scroll =>
      widget.controller ?? (_own ??= WbScrollController());

  @override
  void dispose() {
    _own?.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _by(double distance) {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    p.jumpTo((p.pixels + distance).clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final page = widget.height - 48;
    final by = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 48.0,
      LogicalKeyboardKey.arrowUp => -48.0,
      LogicalKeyboardKey.pageDown || LogicalKeyboardKey.space => page,
      LogicalKeyboardKey.pageUp => -page,
      LogicalKeyboardKey.home => -double.maxFinite,
      LogicalKeyboardKey.end => double.maxFinite,
      _ => null,
    };
    if (by == null) return KeyEventResult.ignored;
    _by(by);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    return SizedBox(
      height: widget.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: widget.label,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (node, event) => _key(_focus, event),
                child: FocusableActionDetector(
                  focusNode: _focus,
                  onShowFocusHighlight: (v) => setState(() => _ring = v),
                  child: WbBox(
                    style: WbBoxStyle(
                      focusRing: _ring ? c.focusRing : null,
                      focusGap: -4,
                    ),
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context)
                          .copyWith(scrollbars: false, overscroll: false),
                      child: NotificationListener<ScrollMetricsNotification>(
                        onNotification: (_) {
                          setState(() {});
                          return false;
                        },
                        child: SingleChildScrollView(
                          controller: _scroll,
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 20,
            child: ExcludeSemantics(
              child: WbBox(
                style: WbBoxStyle(
                  color: c.surfaceSunk,
                  lines: WbLines.start(
                    WbLine(c.outline),
                    Directionality.of(context),
                  ),
                ),
                child: Column(
                  children: [
                    _arrow(c, '▲', -48),
                    Expanded(child: _track(c)),
                    _arrow(c, '▼', 48),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrow(WbColors c, String sign, double by) => HitSlop(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _by(by),
      child: SizedBox(
        width: double.infinity,
        height: 20,
        child: WbBox(
          style: WbBoxStyle(
            color: c.surface,
            shadows: [
              WbShadow(c.bevelLight, 1, 1, inset: true),
              WbShadow(c.bevelShade, -1, -1, inset: true),
            ],
          ),
          child: MediaQuery.withNoTextScaling(
            child: Center(
              child: WbText(
                sign,
                type: const WbType(WbTypeface.label, 8, 20),
                color: c.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _track(WbColors c) => WbBox(
    style: WbBoxStyle(
      lines: WbLines.horizontal(WbLine(c.outline)),
      pattern: CheckerArt(c.bevelShade),
    ),
    child: LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: _scroll,
        builder: (context, _) {
          final room = box.maxHeight;
          var top = 0.0, height = room, most = 0.0;
          if (_scroll.hasClients && _scroll.position.hasContentDimensions) {
            final p = _scroll.position;
            most = p.maxScrollExtent;
            final share = p.viewportDimension / (p.viewportDimension + most);
            // Long lists keep a thumb that can still be held.
            height = math.max(math.min(24, room), share * room);
            if (most > 0) {
              top = p.pixels.clamp(0, most) / most * (room - height);
            }
          }
          return Stack(
            children: [
              // A press beside the thumb moves by a page.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) {
                    final page = widget.height - 48;
                    _by(d.localPosition.dy < top ? -page : page);
                  },
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: top,
                height: height,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  onVerticalDragUpdate: (d) {
                    if (room > height) _by(d.delta.dy * most / (room - height));
                  },
                  child: WbBox(
                    style: WbBoxStyle(
                      color: WbCategory.comedy.color,
                      lines: WbLines.horizontal(WbLine(c.outline)),
                      shadows: const [
                        WbShadow(Color(0xFFFFF6D6), 2, 2, inset: true),
                        WbShadow(Color(0xFFC79E1E), -2, -2, inset: true),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
