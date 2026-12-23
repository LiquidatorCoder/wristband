import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/hit_slop.dart';
import '../foundation/patterns.dart';
import '../foundation/pixel_grid.dart';
import '../foundation/text.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'art.dart';
import 'button.dart';

/// The shape of a [WbField].
enum WbFieldStyle {
  /// One answer on a dashed rule.
  line,

  /// A note on ruled lines that grow.
  area,

  /// A box that stands alone, such as a search field.
  box,
}

/// A blank to fill in: a small label above, then the answer in serif.
///
/// Say in [error] what is wrong, in plain words.
class WbField extends StatelessWidget {
  /// A blank called [label].
  const WbField({
    required this.label,
    this.style = WbFieldStyle.line,
    this.hideLabel = false,
    this.value,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.hint,
    this.error,
    this.icon,
    this.rows = 3,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    super.key,
  }) : assert(
         value == null || controller == null,
         'Set the text on the controller, or leave the controller out.',
       );

  /// What to fill in.
  final String label;

  /// A line, an area or a box.
  final WbFieldStyle style;

  /// Only speaks [label] instead of showing it.
  final bool hideLabel;

  /// The text it starts with.
  final String? value;

  /// The text, if you keep your own controller.
  final TextEditingController? controller;

  /// The focus, if you keep your own node.
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? placeholder;

  /// Help below it.
  final String? hint;

  /// What is wrong. It replaces [hint].
  final String? error;

  /// An icon at the start of a box.
  final WbIcons? icon;

  /// The least number of lines of an area.
  final int rows;

  /// Whether it can be changed.
  final bool enabled;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The action key of the keyboard.
  final TextInputAction? textInputAction;

  /// When the keyboard starts with a capital.
  final TextCapitalization textCapitalization;

  /// What the phone may fill in.
  final Iterable<String>? autofillHints;

  /// Limits on what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on each change.
  final ValueChanged<String>? onChanged;

  /// Called by the action key.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final area = style == WbFieldStyle.area;
    final box = style == WbFieldStyle.box;
    final bad = error != null;
    final input = FieldInput(
      label: label,
      value: value,
      controller: controller,
      focusNode: focusNode,
      placeholder: placeholder,
      type: area ? WbType.value.withLineHeight(28) : WbType.value,
      rows: area ? rows : null,
      height: !box
          ? 32
          : bad
          ? 44
          : 46,
      line: box
          ? null
          : bad
          ? WbLine(c.dangerText, width: 2)
          : WbLine(c.outline, dashed: true),
      enabled: enabled,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
    final below = error ?? hint;
    final name = hideLabel
        ? null
        : ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.only(bottom: box ? WbSpace.s1 : 0),
              child: WbText(
                label,
                type: WbType.label14,
                color: box ? c.ink : c.inkMuted,
              ),
            ),
          );
    const round = BorderRadius.all(Radius.circular(WbRadius.control));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (box) ...[
          ?name,
          FieldRing(
            radius: round,
            child: WbBox(
              style: WbBoxStyle(
                color: c.content,
                lines: WbLines.all(
                  bad ? WbLine(c.dangerText, width: 2) : WbLine(c.outline),
                ),
                radius: round,
              ),
              padding: const EdgeInsets.symmetric(horizontal: WbSpace.s3),
              child: Row(
                spacing: WbSpace.s2,
                children: [
                  if (icon != null) WbIcon(icon!, color: c.ink),
                  Expanded(child: input),
                ],
              ),
            ),
          ),
        ] else
          FieldRing(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [?name, input],
            ),
          ),
        if (below != null)
          Semantics(
            liveRegion: bad,
            child: Padding(
              padding: const EdgeInsets.only(top: WbSpace.s1),
              child: WbText(
                below,
                type: WbType.label14,
                color: bad ? c.dangerText : c.inkMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Draws the focus ring around [child] while a [FieldInput] in it is focused.
///
/// The input itself has no box of its own, and its label sits right on top of
/// it, so the ring goes around everything that looks like the field.
class FieldRing extends StatefulWidget {
  /// A ring around [child].
  const FieldRing({
    required this.child,
    this.radius = BorderRadius.zero,
    super.key,
  });

  /// The field.
  final Widget child;

  /// The corners of [child].
  final BorderRadius radius;

  @override
  State<FieldRing> createState() => _FieldRingState();
}

class _FieldRingState extends State<FieldRing> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (on) => setState(() => _focused = on),
    child: WbBox(
      style: WbBoxStyle(
        radius: widget.radius,
        focusRing: _focused ? WbTheme.of(context).focusRing : null,
      ),
      child: widget.child,
    ),
  );
}

/// The editable part of a [WbField], also used on an editable pass.
///
/// Put it in a [FieldRing], which shows that it is focused.
class FieldInput extends StatefulWidget {
  /// An editor that is spoken as [label].
  const FieldInput({
    required this.label,
    required this.type,
    required this.height,
    this.value,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.rows,
    this.line,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  /// The spoken name.
  final String label;

  /// The face, size and line height.
  final WbType type;

  /// The height of a single line with the space around it.
  final double height;

  /// The text it starts with.
  final String? value;

  /// The text.
  final TextEditingController? controller;

  /// The focus.
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? placeholder;

  /// The least number of lines, or null for a single line.
  final int? rows;

  /// The line below a single line.
  final WbLine? line;

  /// Whether it can be changed.
  final bool enabled;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The keyboard.
  final TextInputType? keyboardType;

  /// The action key.
  final TextInputAction? textInputAction;

  /// When the keyboard starts with a capital.
  final TextCapitalization textCapitalization;

  /// What the phone may fill in.
  final Iterable<String>? autofillHints;

  /// Limits on what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on each change.
  final ValueChanged<String>? onChanged;

  /// Called by the action key.
  final ValueChanged<String>? onSubmitted;

  @override
  State<FieldInput> createState() => _FieldInputState();
}

class _FieldInputState extends State<FieldInput>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  bool _handles = false;

  TextEditingController get _text =>
      widget.controller ??
      (_ownText ??= TextEditingController(text: widget.value));

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  late final _gestures = _FieldGestures(this);

  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  @override
  void initState() {
    super.initState();
    _focus.canRequestFocus = widget.enabled;
  }

  @override
  void didUpdateWidget(FieldInput old) {
    super.didUpdateWidget(old);
    _focus.canRequestFocus = widget.enabled;
    if (widget.controller == null && old.value != widget.value) {
      final next = widget.value ?? '';
      final now = _text.value;
      if (now.text != next) {
        // An app may tidy what was typed, such as adding an @. The cursor then
        // stays as far from the end as it was.
        final at = next.length - (now.text.length - now.selection.extentOffset);
        _text.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(
            offset: now.selection.isValid ? at.clamp(0, next.length) : -1,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _selected(TextSelection selection, SelectionChangedCause? cause) {
    final show =
        _gestures.shouldShowSelectionToolbar &&
        cause != SelectionChangedCause.keyboard &&
        cause != null &&
        _text.text.isNotEmpty;
    if (show != _handles) setState(() => _handles = show);
  }

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final ratio = pixelRatioOf(context);
    final scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final type = widget.type;
    final size = scaler.scale(type.size);
    final line =
        (type.lineHeight * size / type.size * ratio).roundToDouble() / ratio;
    final rows = widget.rows;
    final up = roundHalfUp(size * type.face.ascent);
    final down = roundHalfUp(size * type.face.descent);
    final baseline = ((line - up - down) / 2 + 1e-6).floorToDouble() + up;
    return ListenableBuilder(
      listenable: Listenable.merge([_text, _focus]),
      builder: (context, _) {
        final text = _text.text;
        final style = type
            .textStyle(
              widget.enabled ? c.ink : c.inkMuted,
              face: type.face.faceFor(text),
              size: size,
            )
            .copyWith(height: line / size);
        final editor = EditableText(
          key: editableTextKey,
          controller: _text,
          focusNode: _focus,
          readOnly: !widget.enabled,
          style: style,
          textScaler: TextScaler.noScaling,
          strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
          cursorColor: c.accentText,
          backgroundCursorColor: c.inkMuted,
          selectionColor: c.accentText.withValues(alpha: 0.35),
          selectionControls: _controls,
          showSelectionHandles: _handles,
          enableInteractiveSelection:
              widget.enabled && Overlay.maybeOf(context) != null,
          contextMenuBuilder: (context, state) =>
              _menu(context, state, WbTheme.modeOf(this.context)),
          minLines: rows,
          maxLines: rows == null ? 1 : null,
          autofocus: widget.autofocus,
          keyboardType:
              widget.keyboardType ??
              (rows == null ? TextInputType.text : TextInputType.multiline),
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          autofillHints: widget.autofillHints,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          onSelectionChanged: _selected,
          onSelectionHandleTapped: () =>
              editableTextKey.currentState?.toggleToolbar(),
          rendererIgnoresPointer: true,
          mouseCursor: MouseCursor.defer,
        );
        Widget body = Stack(
          alignment: AlignmentDirectional.topStart,
          children: [
            if (text.isEmpty && widget.placeholder != null)
              ExcludeSemantics(
                child: WbText(
                  widget.placeholder!,
                  type: type,
                  color: c.inkMuted,
                  maxLines: rows ?? 1,
                  growLines: false,
                ),
              ),
            BaselineSnap(baseline: baseline, child: editor),
          ],
        );
        if (rows == null) {
          body = SizedBox(
            height: widget.height + line - type.lineHeight,
            child: WbBox(
              style: WbBoxStyle(lines: WbLines(bottom: widget.line)),
              child: Center(widthFactor: 1, child: body),
            ),
          );
        } else {
          body = WbBox(
            style: WbBoxStyle(pattern: RulesArt(c.outline, line)),
            child: body,
          );
        }
        return HitSlop(
          merge: true,
          child: Semantics(
            label: widget.label,
            hint: text.isEmpty ? widget.placeholder : null,
            enabled: widget.enabled,
            child: MouseRegion(
              cursor: widget.enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.forbidden,
              child: TextFieldTapRegion(
                child: IgnorePointer(
                  ignoring: !widget.enabled,
                  child: _gestures.buildGestureDetector(
                    behavior: HitTestBehavior.opaque,
                    child: body,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FieldGestures extends TextSelectionGestureDetectorBuilder {
  _FieldGestures(this._field) : super(delegate: _field);

  final _FieldInputState _field;

  @override
  void onSingleTapUp(TapDragUpDetails details) {
    super.onSingleTapUp(details);
    _field.editableTextKey.currentState?.requestKeyboard();
  }
}

final TextSelectionControls _controls = _Handles();

/// Square handles, drawn like the keys.
class _Handles extends TextSelectionControls with TextSelectionHandleControls {
  static const double _size = 14;

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) => GestureDetector(
    onTap: onTap,
    child: SizedBox.square(
      dimension: _size,
      child: WbBox(
        style: WbBoxStyle(
          color: WbColors.day.accent,
          lines: const WbLines.all(WbLine(WbInk.onBand)),
        ),
      ),
    ),
  );

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      switch (type) {
        TextSelectionHandleType.left => const Offset(_size, 0),
        TextSelectionHandleType.right => Offset.zero,
        TextSelectionHandleType.collapsed => const Offset(_size / 2, 0),
      };

  @override
  Size getHandleSize(double textLineHeight) => const Size.square(_size);
}

Widget _menu(BuildContext context, EditableTextState state, WbMode mode) {
  final words =
      Localizations.of<WidgetsLocalizations>(context, WidgetsLocalizations) ??
      const DefaultWidgetsLocalizations();
  String? word(ContextMenuButtonItem item) => switch (item.type) {
    ContextMenuButtonType.cut => words.cutButtonLabel,
    ContextMenuButtonType.copy => words.copyButtonLabel,
    ContextMenuButtonType.paste => words.pasteButtonLabel,
    ContextMenuButtonType.selectAll => words.selectAllButtonLabel,
    ContextMenuButtonType.lookUp => words.lookUpButtonLabel,
    ContextMenuButtonType.searchWeb => words.searchWebButtonLabel,
    ContextMenuButtonType.share => words.shareButtonLabel,
    _ => item.label,
  };
  final anchors = state.contextMenuAnchors;
  final top = MediaQuery.paddingOf(context).top + WbSpace.s2;
  final shift = Offset(WbSpace.s2, top);
  return WbTheme(
    mode: mode,
    child: Padding(
      padding: EdgeInsets.fromLTRB(WbSpace.s2, top, WbSpace.s2, WbSpace.s2),
      child: CustomSingleChildLayout(
        delegate: TextSelectionToolbarLayoutDelegate(
          anchorAbove: anchors.primaryAnchor - shift - const Offset(0, 8),
          anchorBelow:
              (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
              shift +
              const Offset(0, 20),
        ),
        child: Wrap(
          children: [
            for (final item in state.contextMenuButtonItems)
              if (word(item) case final String label)
                WbButton(label, onPressed: item.onPressed, padding: WbSpace.s3),
          ],
        ),
      ),
    ),
  );
}

/// Moves its child a little so the first baseline is on a whole physical
/// pixel, where [WbText] would put it.
class BaselineSnap extends SingleChildRenderObjectWidget {
  /// Places [child], whose first baseline is [baseline] below its top.
  const BaselineSnap({required this.baseline, super.child, super.key});

  /// From the top to the baseline, in logical pixels.
  final double baseline;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBaselineSnap(baseline, pixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final r = renderObject as _RenderBaselineSnap;
    final ratio = pixelRatioOf(context);
    if (r.baseline == baseline && r.ratio == ratio) return;
    r
      ..baseline = baseline
      ..ratio = ratio
      ..markNeedsPaint();
  }
}

class _RenderBaselineSnap extends RenderProxyBox {
  _RenderBaselineSnap(this.baseline, this.ratio);

  double baseline;
  double ratio;

  @override
  void paint(PaintingContext context, Offset offset) {
    final grid = PixelGrid.of(this, ratio);
    final now = grid.y + baseline * ratio;
    super.paint(
      context,
      offset.translate(0, (grid.snapY(baseline) - now) / ratio),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('baseline', baseline));
  }
}
