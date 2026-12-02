import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;
import 'package:ui_core/host.dart';
import 'package:ui_core/ui_core.dart' show RawShapeScheme;

import 'knobs.dart' show NeumorphicDensity;
import 'overlays.dart' show NeumorphicToaster;
import 'theme.dart';

/// The one mount of Neumorphism in an app, above its Navigator: picks the
/// theme for the brightness in force (the platform's, or [brightness]),
/// publishes it as a [NeumorphicTheme] (a change of brightness or theme
/// eases through [AnimatedNeumorphicTheme]), paints the wall behind
/// the app, gives words and icons the look's ink and holds the toasts
/// ([showNeumorphicSnackBar]) over the app.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => NeumorphicHost(child: child!),
///   home: const BooksPage(),
/// )
/// ```
///
/// ```dart
/// MaterialApp(builder: (context, child) => NeumorphicHost(brightness: Brightness.dark, child: child!), home: const Text('Home'))
/// ```
class NeumorphicHost extends StatelessWidget {
  /// The look round [child]: [theme] or [darkTheme] as the appearance in force asks, either left out being Porcelain,
  /// Neumorphism's own, in that appearance. [density] and [shapeScheme], when given, stand over both. The window's width changes none of
  /// them: the parts follow the width themselves.
  const NeumorphicHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    this.shapeScheme,
    super.key,
  });

  /// The light theme; null is Neumorphism's own,
  /// [NeumorphicThemeData.porcelain].
  final NeumorphicThemeData? theme;

  /// The dark theme; null is Neumorphism's own by night,
  /// [NeumorphicThemeData.porcelain].
  final NeumorphicThemeData? darkTheme;

  /// Pins the appearance; null follows the platform (or a preview's frame).
  final Brightness? brightness;

  /// How tight the controls stand, by day and by night; null keeps the theme's own (the platform's: compact with a
  /// pointer, standard on touch).
  final NeumorphicDensity? density;

  /// The corners and the depth, by day and by night; null keeps the theme's own. Drawn as given
  /// ([NeumorphicThemeData.shapeRanges] names the look's own ranges).
  final RawShapeScheme? shapeScheme;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final chosen = wanted == Brightness.dark
        ? darkTheme ?? _own(Brightness.dark)
        : theme ?? _own(Brightness.light);
    // The host's knobs stand over the theme in force, whichever it is.
    final data = density == null && shapeScheme == null
        ? chosen
        : chosen.copyWith(density: density, shapeScheme: shapeScheme);
    // Day to night, or one palette to another, eases over a route's travel;
    // a cut under Reduce Motion.
    return AnimatedNeumorphicTheme(
      data: data,
      duration: rawReduceMotionOf(context) ? Duration.zero : data.motion.travel,
      curve: data.motion.standard,
      child: Builder(
        builder: (context) {
          final t = NeumorphicTheme.of(context);
          return ColoredBox(
            color: t.colors.ground,
            child: DefaultTextStyle(
              style: t.textTheme.body,
              child: IconTheme(
                data: IconThemeData(color: t.colors.ink, size: 22),
                child: NeumorphicToaster(child: child),
              ),
            ),
          );
        },
      ),
    );
  }

  /// The theme in [brightness] when the app gives none: Neumorphism's own.
  NeumorphicThemeData _own(Brightness brightness) {
    return NeumorphicThemeData.porcelain(brightness);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<NeumorphicDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawShapeScheme>(
          'shapeScheme',
          shapeScheme,
          defaultValue: null,
        ),
      );
  }
}
