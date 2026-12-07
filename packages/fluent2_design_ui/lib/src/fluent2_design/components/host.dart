import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'app.dart' show Fluent2ScrollBehavior;
import 'toast.dart';

/// Fluent 2's one mount in an app, over its navigator: the theme for the
/// appearance in force, the background, the toasts, the tap targets and the
/// status bar's text colour.
///
/// It builds Fluent 2's own theme ([Fluent2ThemeData.lapis]) in light and
/// dark mode, or takes [light] and [dark] as given (an app's own, from
/// [Fluent2ThemeData.from]), in [flavor]'s Fluent 2 when one is given
/// (Windows 11's controls for [Fluent2Flavor.windows]). It sets both at [density]
/// when one is given. It
/// changes both as [customize] says (the theme with the app's own corners
/// or typeface). It follows the platform's appearance unless
/// [brightness] pins one, and eases to a new appearance or theme over
/// Fluent's durationNormal (at once with reduced motion). It puts the theme
/// in scope with a [Fluent2Theme], paints the page's background, hosts the
/// toasts ([Fluent2Toaster]), declares Fluent's tap targets (40 at a finger,
/// 24 at a pointer), sets the status bar's text colour, and holds text scaling at
/// [maxTextScale] (200%), the largest size its parts are laid out for.
///
/// The host follows the platform for behaviour (scroll physics, text
/// selection, back gestures), the one of the Material theme round it, unless
/// given a [platform]: a preview drawing one platform's screen on another
/// device passes the one it draws.
/// [Fluent2App] mounts one; under a `MaterialApp`, a `CupertinoApp` or a
/// `WidgetsApp`, give it the app's `builder:`.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF0F6CBD), pageRouteBuilder: <T>(settings, builder) => Fluent2PageRoute<T>(settings: settings, builder: builder), builder: (context, child) => Fluent2Host(child: child!), home: const HomePage())
/// ```
class Fluent2Host extends StatelessWidget {
  /// Mounts Fluent 2 over [child].
  const Fluent2Host({
    required this.child,
    this.light,
    this.dark,
    this.brightness,
    this.platform,
    this.density,
    this.flavor,
    this.customize,
    super.key,
  });

  /// The theme in light mode; null is Fluent 2's own ([Fluent2ThemeData.lapis]).
  final Fluent2ThemeData? light;

  /// The theme in dark mode; null is Fluent 2's own ([Fluent2ThemeData.lapis]).
  final Fluent2ThemeData? dark;

  /// Pins the appearance; null follows the platform.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows (scroll physics, text
  /// selection, back gestures), set on the Material theme round the look;
  /// null follows the ambient one.
  final TargetPlatform? platform;

  /// How compact the controls stand, in light and dark mode alike, whatever
  /// the window's width; null keeps each theme's own (Fluent 2's own is
  /// [Fluent2Density.standard]). [customize] sees the theme at this
  /// density.
  ///
  /// ```dart
  /// Fluent2Host(density: Fluent2Density.compact, child: child!)
  /// ```
  final Fluent2Density? density;

  /// Which Fluent 2 both appearances draw: [Fluent2Flavor.windows] for
  /// Windows 11's controls, [Fluent2Flavor.adaptivePlatformFlavor] for them
  /// on Windows alone; null keeps each theme's own (Fluent 2's own is
  /// [Fluent2Flavor.web]). [customize] sees the theme in this flavour.
  ///
  /// ```dart
  /// Fluent2Host(flavor: Fluent2Flavor.windows, child: child!)
  /// ```
  final Fluent2Flavor? flavor;

  /// Changes both appearances' themes, Fluent 2's own or [light] and
  /// [dark]: their density, their corners, their typeface. A change of
  /// theme or appearance still eases across.
  ///
  /// ```dart
  /// Fluent2Host(customize: (theme) => theme.copyWith(density: Fluent2Density.compact), child: child!)
  /// ```
  final Fluent2ThemeData Function(Fluent2ThemeData theme)? customize;

  /// The app: its navigator, as `MaterialApp.builder` hands it.
  final Widget child;

  /// The largest text scale a Fluent 2 page lays out at: twice the size,
  /// the 200% a reader may ask for (WCAG 1.4.4).
  static const double maxTextScale = 2.0;

  /// The app's own root navigator, where Fluent 2 raises what covers the
  /// whole app (a sheet, a dialog, a menu, a toast): the outermost Navigator
  /// between [context] and the host above it. A render host that nests the
  /// app under a navigator of its own (a preview frame) stays outside, so
  /// what the app mounts above its navigator (its provider scope, its
  /// router) reaches the route. With no navigator below the host (a page
  /// preview), the nearest one.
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

  /// The status bar's polarity over [theme]'s background.
  static SystemUiOverlayStyle systemBarsOf(Fluent2ThemeData theme) =>
      theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final changes = customize ?? (Fluent2ThemeData t) => t;
    final density = this.density;
    final flavor = this.flavor;
    Fluent2ThemeData shaped(Fluent2ThemeData theme) {
      final flavored = flavor == null || theme.flavor == flavor
          ? theme
          : theme.copyWith(flavor: flavor);
      return changes(
        density == null ? flavored : flavored.copyWith(density: density),
      );
    }

    final made = flavor ?? Fluent2Flavor.web;
    final darkTheme = shaped(
      dark ?? Fluent2ThemeData.lapis(Brightness.dark, made),
    );
    final t = wanted == Brightness.dark
        ? darkTheme
        : shaped(light ?? Fluent2ThemeData.lapis(Brightness.light, made));
    final themed = MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      // Day to night (and a new preset) eases over Fluent's durationNormal,
      // every token at once; a cut under Reduce Motion.
      child: AnimatedFluent2Theme(
        data: t,
        darkData: darkTheme,
        duration: Fluent2Motion.of(context, t.motion.normal),
        curve: t.motion.easyEase,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemBarsOf(t),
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
    // A given platform (a preview's) is the one the app behaves as: the
    // Material theme round the look carries it to Fluent 2's parts.
    final platform = this.platform;
    return platform == null
        ? themed
        : Theme(
            data: Theme.of(context).copyWith(platform: platform),
            child: themed,
          );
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
      ..add(EnumProperty<Fluent2Flavor>('flavor', flavor, defaultValue: null))
      ..add(
        ObjectFlagProperty<Fluent2ThemeData Function(Fluent2ThemeData)>.has(
          'customize',
          customize,
        ),
      );
  }
}

/// Where the app below a [Fluent2Host] begins: [Fluent2Host.navigatorOf]
/// looks for navigators up to here and no further.
class _HostMark extends StatelessWidget {
  const _HostMark({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Stands [child] on the media background: the host's dark tokens under a
/// light status bar, for chrome drawn over a full-bleed photograph or
/// video (the shell's bar on a media tab). Nothing in it blurs.
///
/// ```dart
/// Fluent2MediaBackground(child: bar)
/// ```
typedef Fluent2MediaBackground = Fluent2MediaGround;

/// The same as [Fluent2MediaBackground], under its old name.
@Deprecated(
  'Use Fluent2MediaBackground. This was deprecated in fluent2_design_ui 4.1.0.',
)
class Fluent2MediaGround extends StatelessWidget {
  /// Stands [child] on the media background.
  const Fluent2MediaGround({required this.child, super.key});

  /// The chrome drawn over the media.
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
