import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import '../parts/light_frame.dart';
import '../parts/toaster.dart';
import '../theme.dart';
import 'toast.dart';

/// The one mount of Frosted in an app: picks the theme for the brightness
/// in force and publishes it as a [FrostedTheme] (which installs what the
/// platform's widgets under it read; a change of brightness or theme eases
/// through [AnimatedFrostedTheme]), paints the background behind the app,
/// carries status-bar polarity, holds the toasts ([FrostedToast.show]) over
/// the app, and clamps the text scale at [maxTextScale] so a large
/// accessibility size grows rows rather than breaking them. Every render host
/// mounts it once above its Navigator: the app in its router builder, a page
/// preview in its own.
///
/// The host follows the ambient platform for behaviour (scroll physics, text
/// selection, back gestures), the one of the Material theme round it, unless
/// given a [platform]: a preview drawing one platform's screen on another
/// device passes the one it draws.
///
/// ```dart
/// MaterialApp.router(routerConfig: router, builder: (context, child) => FrostedHost(child: child!))
/// ```
///
/// ```dart
/// FrostedHost(theme: FrostedThemeData.from(accent: const Color(0xFF0A7CFF)), child: child!)
/// ```
class FrostedHost extends StatelessWidget {
  /// Creates a [FrostedHost].
  const FrostedHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.density,
    super.key,
  });

  /// The light theme; null is Frosted's own, Opal ([FrostedThemeData.opal]).
  /// A change of theme eases from the old colours to the new.
  final FrostedThemeData? theme;

  /// The dark theme; null is [theme]'s night, else Opal's.
  final FrostedThemeData? darkTheme;

  /// How compact both appearances stand (the app's stored choice, say), over [theme]'s and [darkTheme]'s own; null keeps
  /// theirs, which follow the platform unless set
  /// ([FrostedDensity.adaptivePlatformDensity]: compact on a desktop).
  /// Controls and rows take it: a key, a chip, a segment and a toggle 4 a
  /// step off their height, a list's, a setting's, a form's and a menu's
  /// rows 4 a step off theirs, never under the touch target (40). As
  /// Flutter's `VisualDensity`, [FrostedDensity.comfortable] is one step
  /// tighter than [FrostedDensity.standard], [FrostedDensity.compact] two.
  ///
  /// ```dart
  /// MaterialApp(builder: (context, child) => FrostedHost(density: FrostedDensity.compact, child: child!), home: const Text('Home'))
  /// ```
  final FrostedDensity? density;

  /// Pins the appearance; null follows the platform.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows (scroll physics, text
  /// selection, back gestures), set on the Material theme the look builds on;
  /// null follows the ambient one.
  final TargetPlatform? platform;

  /// The app.
  final Widget child;

  /// The largest text scale a Frosted page lays out at: 200%, as WCAG's
  /// resize-text criterion asks; a larger accessibility size lays out at
  /// this.
  static const double maxTextScale = 2;

  /// The app's own root navigator, where Frosted raises what covers the
  /// whole app (a sheet, a dialog, a menu, a toast): the outermost Navigator
  /// between [context] and the host above it. A render host that nests the
  /// app under a navigator of its own (a preview frame) stays outside, so
  /// what the app mounts above its navigator (its provider scope, its router)
  /// reaches the route. With no navigator below the host (a page preview),
  /// the nearest one.
  ///
  /// ```dart
  /// FrostedHost.navigatorOf(context).push(route)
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
  static SystemUiOverlayStyle systemBarsOf(FrostedThemeData theme) =>
      theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final dense = density;
    FrostedThemeData packed(FrostedThemeData t) =>
        dense == null ? t : t.copyWith(density: dense);
    final night = packed(
      darkTheme ?? theme?.darkTwin ?? FrostedThemeData.opal(Brightness.dark),
    );
    final day = packed(theme ?? FrostedThemeData.opal());
    final t = wanted == Brightness.dark ? night : day;
    final motion = FrostedMotion.of(context);
    // One light under the whole app: every page's backdrop paints its part.
    final app = FrostedLightFrame(
      child: FrostedToaster(child: _HostMark(child: child)),
    );
    // Day to night (or one theme to another) eases through
    // FrostedThemeData.lerp over the look's base timing; a cut under Reduce
    // Motion.
    final themed = MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: AnimatedFrostedTheme(
        data: t,
        darkData: night,
        lightData: day,
        duration: motion.base,
        curve: motion.curve,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemBarsOf(t),
          child: Builder(
            builder: (context) {
              final now = context.frostedTheme;
              return ColoredBox(
                color: now.colorScheme.background,
                // Words anywhere under the host, a page's own or a part's,
                // start from the look's body in the page ink: never the
                // app's debug style (MaterialApp's red with its yellow
                // underline).
                child: DefaultTextStyle(
                  style: now.textTheme.titleMedium.copyWith(
                    color: now.colorScheme.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                  child: app,
                ),
              );
            },
          ),
        ),
      ),
    );
    // A given platform (a preview's) is the one the app behaves as: the
    // Material theme round the look carries it to FrostedTheme's own.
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
        DiagnosticsProperty<FrostedThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FrostedDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// Where the app below a [FrostedHost] begins: [FrostedHost.navigatorOf]
/// looks for navigators up to here and no further.
class _HostMark extends StatelessWidget {
  const _HostMark({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Stands [child] on the media background: the host's dark tokens under a light
/// status bar, for chrome drawn over a full-bleed photograph or video (the
/// shell's bar on a media tab). Nothing in it blurs.
///
/// ```dart
/// FrostedMediaBackground(child: FrostedAppBar(title: Text('Clips')))
/// ```
typedef FrostedMediaBackground = FrostedMediaGround;

/// The same as [FrostedMediaBackground], under its old name.
@Deprecated(
  'Use FrostedMediaBackground. This was deprecated in frosted_ui 4.1.0.',
)
class FrostedMediaGround extends StatelessWidget {
  /// Creates a [FrostedMediaBackground].
  const FrostedMediaGround({required this.child, super.key});

  /// What stands on the media background.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = FrostedTheme.darkOf(context);
    return FrostedTheme(
      data: dark,
      darkData: dark,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: child,
      ),
    );
  }
}
