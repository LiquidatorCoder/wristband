import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/hit_slop.dart';

/// Builds an object for its state: [pressed] is true while a finger is on it,
/// [focused] while the keyboard focus ring should show.
typedef PressBuilder = Widget Function(
  BuildContext context,
  bool pressed,
  bool focused,
);

/// Something to press: touch, mouse, keyboard and screen reader.
///
/// The touch area is at least 44 by 44 even when the object is smaller.
class Pressable extends StatefulWidget {
  /// Calls [onTap] when pressed.
  const Pressable({
    required this.builder,
    required this.onTap,
    this.enabled = true,
    this.label,
    this.semantics,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  /// Builds the object.
  final PressBuilder builder;

  /// Called on a tap, or on Enter or Space.
  final VoidCallback? onTap;

  /// Whether it reacts at all.
  final bool enabled;

  /// The spoken name. Null uses the text inside.
  final String? label;

  /// The spoken role and state. Null means a button.
  final SemanticsProperties? semantics;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The focus node, if you keep your own.
  final FocusNode? focusNode;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;
  Offset _from = Offset.zero;

  void _press(bool down) {
    if (down != _down && mounted) setState(() => _down = down);
  }

  void _tap() {
    if (widget.enabled) widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.enabled;
    final given = widget.semantics;
    Widget child = widget.builder(context, _down && on, _focused && on);
    if (widget.label != null) child = ExcludeSemantics(child: child);
    return HitSlop(
      child: Semantics.fromProperties(
        properties: SemanticsProperties(
          enabled: on,
          button: given == null ? true : given.button,
          label: widget.label,
          selected: given?.selected,
          checked: given?.checked,
          toggled: given?.toggled,
          inMutuallyExclusiveGroup: given?.inMutuallyExclusiveGroup,
          onTap: on ? _tap : null,
        ),
        child: FocusableActionDetector(
          enabled: on,
          autofocus: widget.autofocus,
          focusNode: widget.focusNode,
          mouseCursor: on
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _tap();
                return null;
              },
            ),
          },
          child: Listener(
            onPointerDown: (e) {
              _from = e.position;
              // The other mouse buttons do not press anything.
              _press(on && e.buttons == kPrimaryButton);
            },
            onPointerMove: (e) {
              if ((e.position - _from).distance > kTouchSlop) _press(false);
            },
            onPointerUp: (_) => _press(false),
            onPointerCancel: (_) => _press(false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: on ? _tap : null,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves [child] down by 2px when [down] is true. Touches do not move.
class Sunk extends StatelessWidget {
  /// Moves [child] when [down].
  const Sunk({required this.down, required this.child, super.key});

  /// Whether it is pressed in.
  final bool down;

  /// The object.
  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, down ? 2 : 0),
    transformHitTests: false,
    child: child,
  );
}
