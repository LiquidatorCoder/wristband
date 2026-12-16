import 'package:flutter/widgets.dart';

import '../foundation/hit_slop.dart';
import 'tokens.dart';

/// Day or Night.
enum WbMode {
  /// Cream and lavender, for planning.
  day,

  /// Dark, for the venue.
  night,
}

/// Gives every wristband widget below it the colours of Day or Night.
///
/// Put one near the top of the app, under the navigator or around the home
/// page. It also makes touch areas reach past small objects, such as the close
/// button of a window, so they are at least 44 by 44. Bands, the stage frame
/// and dithered pictures look the same in both modes.
class WbTheme extends StatelessWidget {
  /// Applies [mode] to [child].
  const WbTheme({required this.mode, required this.child, super.key});

  /// Follows the phone: Night when the system is dark.
  static Widget system({required Widget child, Key? key}) =>
      _SystemTheme(key: key, child: child);

  /// Day or Night.
  final WbMode mode;

  /// The widgets that use the theme.
  final Widget child;

  /// The colours around [context]. Day when there is no [WbTheme].
  static WbColors of(BuildContext context) =>
      modeOf(context) == WbMode.day ? WbColors.day : WbColors.night;

  /// The mode around [context]. Day when there is no [WbTheme].
  static WbMode modeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ThemeScope>()?.mode ??
      WbMode.day;

  @override
  Widget build(BuildContext context) => _ThemeScope(
    mode: mode,
    child: WbInkScope(
      color: (mode == WbMode.day ? WbColors.day : WbColors.night).ink,
      child: HitSlopRegion(child: child),
    ),
  );
}

class _SystemTheme extends StatelessWidget {
  const _SystemTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => WbTheme(
    mode: MediaQuery.platformBrightnessOf(context) == Brightness.dark
        ? WbMode.night
        : WbMode.day,
    child: child,
  );
}

class _ThemeScope extends InheritedWidget {
  const _ThemeScope({required this.mode, required super.child});

  final WbMode mode;

  @override
  bool updateShouldNotify(_ThemeScope old) => old.mode != mode;
}

/// The colour that icons and text take when they are not given one.
class WbInkScope extends InheritedWidget {
  /// Sets the ink for [child].
  const WbInkScope({required this.color, required super.child, super.key});

  /// The ink.
  final Color color;

  /// The ink around [context].
  static Color of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WbInkScope>()?.color ??
      WbTheme.of(context).ink;

  @override
  bool updateShouldNotify(WbInkScope old) => old.color != color;
}
