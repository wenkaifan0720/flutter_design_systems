import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawGradientHost, rawReduceMotionOf;
import 'package:ui_core/ui_core.dart' show RawShapeScheme;

import 'device.dart';
import 'knobs.dart' show NeumorphicDensity;
import 'overlays.dart' show NeumorphicToaster;
import 'theme.dart';

/// Gives an app Neumorphism's theme, background and toasts. [NeumorphicApp] has it already; in a `MaterialApp`,
/// `CupertinoApp` or `WidgetsApp`, return it from the app's `builder`.
///
/// It uses [theme] or [darkTheme], as [brightness] or the platform says.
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
  /// Neumorphism's theme for [child].
  const NeumorphicHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    this.device,
    this.shapeScheme,
    super.key,
  });

  /// The theme in light mode; null uses [NeumorphicThemeData.light].
  final NeumorphicThemeData? theme;

  /// The theme in dark mode; null uses [NeumorphicThemeData.dark].
  final NeumorphicThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How much space the controls take, in light and dark mode; null uses the themes'.
  final NeumorphicDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `NeumorphicDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [NeumorphicTheme] around it.
  final NeumorphicDevice? device;

  /// The corners, and how far surfaces are raised, in light and dark mode; null uses the themes'.
  final RawShapeScheme? shapeScheme;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final chosen = wanted == Brightness.dark
        ? darkTheme ?? _own(Brightness.dark)
        : theme ?? _own(Brightness.light);
    // The host's knobs stand over the theme in force, whichever it is.
    final data = density == null && device == null && shapeScheme == null
        ? chosen
        : chosen.copyWith(
            density: density,
            device: device,
            shapeScheme: shapeScheme,
          );
    // Light to dark, or one palette to another, eases over a route's travel;
    // a cut under Reduce Motion.
    return RawGradientHost(
      child: AnimatedNeumorphicTheme(
        data: data,
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : data.motion.travel,
        curve: data.motion.standard,
        child: Builder(
          builder: (context) {
            final t = NeumorphicTheme.of(context);
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: _statusBarOver(t.colors.background),
              child: ColoredBox(
                color: t.colors.background,
                child: DefaultTextStyle(
                  style: t.textTheme.body,
                  child: IconTheme(
                    data: IconThemeData(color: t.colors.text, size: 22),
                    child: NeumorphicToaster(child: child),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Neumorphism's own theme for [brightness].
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
        EnumProperty<NeumorphicDevice>('device', device, defaultValue: null),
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

// The phone's status bar over [ground]: light signs over a dark page, dark
// ones over a light page.
SystemUiOverlayStyle _statusBarOver(Color ground) {
  final light = ground.computeLuminance() > .18;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: light ? Brightness.light : Brightness.dark,
    statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  );
}
