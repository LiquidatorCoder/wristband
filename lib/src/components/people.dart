import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/box.dart';
import '../foundation/cells.dart';
import '../foundation/js_math.dart';
import '../foundation/layouts.dart';
import '../foundation/patterns.dart';
import '../foundation/text.dart';
import '../theme/category.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'field.dart';
import 'pressable.dart';

int _seed(String handle, int face) =>
    seedOf(face == 0 ? handle : '$handle#$face');

Color _ground(int seed) => WbCategory.defaults[seed % 4].color;

/// A person, drawn as a mirrored pixel pattern made from their handle.
///
/// The colour means nothing here, so always put the handle next to it. Use 32
/// in rows and 48 on a profile.
class WbAvatar extends StatelessWidget {
  /// The face of [handle].
  const WbAvatar({
    required this.handle,
    this.face = 0,
    this.size = 32,
    super.key,
  }) : _square = false,
       _bare = false;

  const WbAvatar._joined({required this.handle, required this.size})
    : face = 0,
      _square = true,
      _bare = false;

  const WbAvatar._bare({
    required this.handle,
    required this.face,
    required this.size,
  }) : _square = false,
       _bare = true;

  /// Who it is, with the @.
  final String handle;

  /// Which of their six faces, from 0 to 5.
  final int face;

  /// The size in logical pixels.
  final double size;

  final bool _square;
  final bool _bare;

  @override
  Widget build(BuildContext context) {
    final seed = _seed(handle, face);
    return Semantics(
      image: true,
      label: handle,
      child: SizedBox.square(
        dimension: size,
        child: WbBox(
          style: WbBoxStyle(
            color: _ground(seed),
            lines: _bare
                ? const WbLines()
                : WbLines.all(WbLine(WbTheme.of(context).outline)),
            radius: _square
                ? BorderRadius.zero
                : const BorderRadius.all(Radius.circular(WbRadius.band)),
          ),
          child: PixelArtBox(art: FaceArt(seed)),
        ),
      ),
    );
  }
}

/// A few people joined edge to edge, then a count of the rest.
///
/// Put the people you follow first.
class WbAvatarRow extends StatelessWidget {
  /// Shows the first [max] of [handles].
  const WbAvatarRow({
    required this.handles,
    this.total,
    this.max = 4,
    this.size = 32,
    super.key,
  });

  /// Who to show.
  final List<String> handles;

  /// How many people there are in all. Null counts [handles].
  final int? total;

  /// The most faces to draw.
  final int max;

  /// The size of one face.
  final double size;

  @override
  Widget build(BuildContext context) {
    final shown = handles.take(max).toList();
    final more = (total ?? handles.length) - shown.length;
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OverlapFlex(
            overlap: 1,
            children: [
              for (final h in shown) WbAvatar._joined(handle: h, size: size),
            ],
          ),
          if (more > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: WbSpace.s2 - 1),
              child: WbText('+$more', type: WbType.label14),
            ),
        ],
      ),
    );
  }
}

/// Six faces made from one handle. Use it under an editable [WbPass].
class WbFacePicker extends StatelessWidget {
  /// Shows the faces of [handle] with [value] pushed in.
  const WbFacePicker({
    required this.handle,
    required this.value,
    required this.onChanged,
    this.label = 'Your face',
    this.faceWord = 'Face',
    super.key,
  });

  /// Whose faces.
  final String handle;

  /// The chosen face, from 0 to 5.
  final int value;

  /// Called with a face that was pressed.
  final ValueChanged<int> onChanged;

  /// The spoken name of the group.
  final String label;

  /// The spoken name of one face, before its number.
  final String faceWord;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        spacing: WbSpace.s1,
        children: [
          for (var n = 0; n < 6; n++)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(n),
                label: '$faceWord ${n + 1}',
                semantics: SemanticsProperties(
                  inMutuallyExclusiveGroup: true,
                  checked: n == value,
                ),
                builder: (context, down, focused) {
                  final on = down || n == value;
                  return Sunk(
                    down: on,
                    child: SizedBox(
                      height: 48,
                      child: WbBox(
                        style: WbBoxStyle(
                          color: on ? c.accent : c.surface,
                          lines: WbLines.all(WbLine(c.outline)),
                          radius: const BorderRadius.all(
                            Radius.circular(WbRadius.control),
                          ),
                          shadows: on ? c.sunkAccent : c.raised,
                          focusRing: focused ? c.focusRing : null,
                        ),
                        child: Center(
                          child: WbAvatar(handle: handle, face: n),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Who you are: an upright backstage pass on a strap.
///
/// Large at sign-up and [small] on a profile. The face, its colour and the
/// printed strip all come from the handle. The strip is a pattern, not a code
/// to scan.
class WbPass extends StatelessWidget {
  /// A printed pass.
  const WbPass({
    required this.name,
    required this.handle,
    required this.home,
    required this.serial,
    this.face = 0,
    this.small = false,
    this.numberWord = 'No.',
    super.key,
  }) : editable = false,
       onName = null,
       onHandle = null,
       onHome = null,
       nameLabel = 'Name',
       handleLabel = 'Handle',
       homeLabel = 'City';

  /// A large pass where the print can be changed. There is no separate form.
  ///
  /// [name], [handle] and [home] are what the fields start with. The face
  /// follows [handle], so give it back when it changes.
  const WbPass.editable({
    required this.name,
    required this.handle,
    required this.home,
    required this.serial,
    this.face = 0,
    this.onName,
    this.onHandle,
    this.onHome,
    this.nameLabel = 'Name',
    this.handleLabel = 'Handle',
    this.homeLabel = 'City',
    this.numberWord = 'No.',
    super.key,
  }) : editable = true,
       small = false;

  /// The person's name.
  final String name;

  /// The person's handle, with the @.
  final String handle;

  /// A city, never an address.
  final String home;

  /// The member number.
  final String serial;

  /// Which of their six faces, from 0 to 5.
  final int face;

  /// The size for a profile.
  final bool small;

  /// Whether the print is fields.
  final bool editable;

  /// Called when the name changes.
  final ValueChanged<String>? onName;

  /// Called when the handle changes.
  final ValueChanged<String>? onHandle;

  /// Called when the city changes.
  final ValueChanged<String>? onHome;

  /// The label of the name field.
  final String nameLabel;

  /// The label of the handle field.
  final String handleLabel;

  /// The label of the city field.
  final String homeLabel;

  /// The word before the number.
  final String numberWord;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final seed = _seed(handle, face);
    final line = WbLine(c.outline);
    final dashes = WbLine(c.outline, dashed: true);
    Widget field(
      String label,
      String value,
      ValueChanged<String>? onChanged, {
      bool big = false,
    }) => FieldRing(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: WbText(label, type: WbType.label11, color: c.inkMuted),
          ),
          FieldInput(
            label: label,
            value: value,
            onChanged: onChanged,
            type: big ? WbType.wordmark.withLineHeight(44) : WbType.value,
            height: big ? 44 : 32,
            line: dashes,
          ),
        ],
      ),
    );
    final print = editable
        ? [
            field(nameLabel, name, onName, big: true),
            const SizedBox(height: WbSpace.s2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: WbSpace.s3,
              children: [
                Expanded(child: field(handleLabel, handle, onHandle)),
                Expanded(child: field(homeLabel, home, onHome)),
              ],
            ),
          ]
        : [
            WbText(
              name,
              type: small ? WbType.title : WbType.wordmark,
              color: c.ink,
            ),
            const SizedBox(height: WbSpace.s1),
            WbText('$handle · $home', type: WbType.label14, color: c.inkMuted),
          ];
    final card = WbBox(
      style: WbBoxStyle(
        color: c.content,
        lines: WbLines.all(line),
        radius: const BorderRadius.all(Radius.circular(WbRadius.window)),
        clip: true,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 28,
            child: WbBox(
              style: WbBoxStyle(
                color: c.surface,
                lines: WbLines(bottom: line),
              ),
            ),
          ),
          WbBox(
            style: WbBoxStyle(
              color: _ground(seed),
              lines: WbLines(bottom: line),
            ),
            child: Center(
              heightFactor: 1,
              child: ExcludeSemantics(
                child: WbAvatar._bare(
                  handle: handle,
                  face: face,
                  size: small ? 80 : 120,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: small ? WbSpace.s2 : WbSpace.s3,
              horizontal: small ? WbSpace.s3 : WbSpace.s4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: print,
            ),
          ),
          WbBox(
            style: WbBoxStyle(lines: WbLines(top: dashes)),
            padding: EdgeInsets.symmetric(
              vertical: small ? WbSpace.s1 : WbSpace.s2,
              horizontal: small ? WbSpace.s3 : WbSpace.s4,
            ),
            child: Row(
              children: [
                PixelArtBox(
                  art: StripArt(seed ^ 77, c.ink),
                  size: small ? const Size(60, 12) : const Size(120, 16),
                ),
                const SizedBox(width: WbSpace.s3),
                Expanded(
                  child: WbText(
                    '$numberWord $serial',
                    type: WbType.label11,
                    color: c.ink,
                    align: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final pass = SizedBox(
      width: small ? 184 : 296,
      child: Stack(
        children: [
          Padding(padding: const EdgeInsets.only(top: 20), child: card),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 40,
            child: IgnorePointer(child: _Strap()),
          ),
        ],
      ),
    );
    if (editable) return pass;
    return Semantics(
      container: true,
      label: '$name, $handle, $home, $numberWord $serial',
      excludeSemantics: true,
      child: pass,
    );
  }
}

/// The strap, going through the slot at the top of a pass.
class _Strap extends StatelessWidget {
  const _Strap();

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    final line = WbLine(c.outline);
    final weave = CheckerArt(c.accentShade, inner: c.accent);
    return LayoutBuilder(
      builder: (context, box) {
        final middle = (box.maxWidth / 2).roundToDouble();
        return Stack(
          children: [
            Positioned(
              left: middle - 18,
              top: 0,
              width: 36,
              height: 36,
              child: WbBox(
                style: WbBoxStyle(
                  lines: WbLines(left: line, right: line),
                  pattern: weave,
                ),
              ),
            ),
            Positioned(
              left: middle - 30,
              top: 30,
              width: 60,
              height: 10,
              child: WbBox(
                style: WbBoxStyle(
                  color: c.canvas,
                  lines: WbLines.all(line),
                  radius: const BorderRadius.all(Radius.circular(5)),
                ),
              ),
            ),
            Positioned(
              left: middle - 18,
              top: 30,
              width: 36,
              height: 8,
              child: PixelArtBox(art: weave),
            ),
          ],
        );
      },
    );
  }
}
