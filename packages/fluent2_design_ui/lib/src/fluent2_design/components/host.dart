import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'app.dart' show Fluent2ScrollBehavior;
import 'toast.dart';

/// Sets up Fluent 2 above an app's navigator: the theme, the page colour,
/// toasts, tap targets and the status bar. [Fluent2App] already has one; in
/// another app, put it in the `builder`.
///
/// It uses Fluent's own theme or [light] and [dark], follows the system's light
/// or dark setting unless [brightness] is set, and animates changes. Text grows
/// with the system's setting up to [maxTextScale].
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF0F6CBD), pageRouteBuilder: <T>(settings, builder) => Fluent2PageRoute<T>(settings: settings, builder: builder), builder: (context, child) => Fluent2Host(child: child!), home: const HomePage())
/// ```
class Fluent2Host extends StatelessWidget {
  /// Sets up Fluent 2 for [child].
  const Fluent2Host({
    required this.child,
    this.light,
    this.dark,
    this.brightness,
    this.platform,
    this.density,
    this.device,
    @Deprecated('Use device. It goes in 6.0.') this.flavor,
    this.customize,
    super.key,
  });

  /// The theme in light mode; Fluent's own when null.
  final Fluent2ThemeData? light;

  /// The theme in dark mode; Fluent's own when null.
  final Fluent2ThemeData? dark;

  /// Light or dark mode; the system's setting when null.
  final Brightness? brightness;

  /// The platform whose behaviour to follow, for scrolling, text selection and
  /// page transitions; the device's when null. Useful for a preview.
  final TargetPlatform? platform;

  /// How compact the controls are in both themes; when null, each theme's own.
  ///
  /// ```dart
  /// Fluent2Host(density: Fluent2Density.compact, child: child!)
  /// ```
  final Fluent2Density? density;

  /// The web or the Windows version, for both themes; when null, each theme's
  /// own. Use [Fluent2Device.adaptivePlatformFlavor] for the Windows version on
  /// Windows only.
  ///
  /// ```dart
  /// Fluent2Host(device: Fluent2Device.windows, child: child!)
  /// ```
  final Fluent2Device? device;

  /// The old name of [device].
  @Deprecated('Use device. It goes in 6.0.')
  final Fluent2Device? flavor;

  /// Changes both themes, after [device] and [density].
  ///
  /// ```dart
  /// Fluent2Host(customize: (theme) => theme.copyWith(density: Fluent2Density.compact), child: child!)
  /// ```
  final Fluent2ThemeData Function(Fluent2ThemeData theme)? customize;

  /// The app's navigator, the `child` that `builder` gets.
  final Widget child;

  /// The largest text scale used, 200%.
  static const double maxTextScale = 2.0;

  /// The app's outermost navigator below the host, where dialogs, sheets and
  /// menus open. Without one below the host, the nearest navigator.
  ///
  /// ```dart
  /// Fluent2Host.navigatorOf(context).push(route)
  /// ```
  static NavigatorState navigatorOf(BuildContext context) {
    NavigatorState? outermost;
    if (context is StatefulElement && context.state is NavigatorState) {
      outermost = context.state as NavigatorState;
    }
    context.visitAncestorElements((element) {
      if (element.widget is _HostMark) return false;
      if (element is StatefulElement && element.state is NavigatorState) {
        outermost = element.state as NavigatorState;
      }
      return true;
    });
    return outermost ?? Navigator.of(context);
  }

  /// The status bar style that is readable over [theme]'s page colour.
  static SystemUiOverlayStyle systemBarsOf(Fluent2ThemeData theme) =>
      theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final changes = customize ?? (Fluent2ThemeData t) => t;
    final density = this.density;
    // ignore: deprecated_member_use_from_same_package
    final device = this.device ?? flavor;
    Fluent2ThemeData shaped(Fluent2ThemeData theme) {
      final drawn = device == null || theme.device == device
          ? theme
          : theme.copyWith(device: device);
      return changes(
        density == null ? drawn : drawn.copyWith(density: density),
      );
    }

    final made = device ?? Fluent2Device.web;
    final darkTheme = shaped(
      dark ?? Fluent2ThemeData.lapis(Brightness.dark, made),
    );
    final t = wanted == Brightness.dark
        ? darkTheme
        : shaped(light ?? Fluent2ThemeData.lapis(Brightness.light, made));
    final themed = MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      // Light to dark (and a new preset) eases over Fluent's durationNormal,
      // every token at once; a cut under Reduce Motion.
      child: AnimatedFluent2Theme(
        data: t,
        darkData: darkTheme,
        duration: Fluent2Motion.of(context, t.motion.normal),
        curve: t.motion.easyEase,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // In high contrast the page is black in light mode too.
          value: systemBarsOf(
            MediaQuery.maybeHighContrastOf(context) ?? false
                ? t.highContrast
                : t,
          ),
          // Fluent's tap targets: its own 24 by 24 for a finger and a
          // pointer (Fluent2Layout.tapTargets) unless the theme raises them;
          // each control lays out at least that big (RawTapTargetPadding).
          child: RawTapTargetScope(
            targets: (t.tapTargets ?? Fluent2Layout.tapTargets).copyWith(
              input:
                  t.tapTargets?.input ??
                  (Fluent2Layout.padded(context)
                      ? RawInput.touch
                      : RawInput.pointer),
            ),
            child: Builder(
              builder: (context) => ColoredBox(
                color: context.fluent2Theme.background,
                // Fluent's thin bar on a desktop for the app's own scroll
                // views, over Material's or Flutter's grey one.
                child: ScrollConfiguration(
                  behavior: const Fluent2ScrollBehavior(),
                  child: Fluent2Toaster(child: _HostMark(child: child)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // A given platform (a preview's) is the one Fluent 2's parts behave as.
    final platform = this.platform;
    return platform == null
        ? themed
        : RawPlatformScope(platform: platform, child: themed);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2ThemeData>(
          'light',
          light,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2ThemeData>('dark', dark, defaultValue: null),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Fluent2Density>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<Fluent2Device>('device', device, defaultValue: null))
      ..add(
        ObjectFlagProperty<Fluent2ThemeData Function(Fluent2ThemeData)>.has(
          'customize',
          customize,
        ),
      );
  }
}

/// Marks where the app below a [Fluent2Host] begins; [Fluent2Host.navigatorOf]
/// doesn't look above it.
class _HostMark extends StatelessWidget {
  const _HostMark({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Gives [child] the dark theme and a light status bar, for controls over a
/// photo or a video.
///
/// ```dart
/// Fluent2MediaBackground(child: bar)
/// ```
class Fluent2MediaBackground extends StatelessWidget {
  /// [child] in the dark theme.
  const Fluent2MediaBackground({required this.child, super.key});

  /// The controls over the photo or video.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Fluent2Theme.darkOf(context);
    return Fluent2Theme(
      data: dark,
      darkData: dark,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: child,
      ),
    );
  }
}
