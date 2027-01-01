import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart'
    show RawBackdropScope, RawGradientHost, RawPlatformScope;

import '../device.dart';
import '../parts/first_use.dart';
import '../parts/light_frame.dart';
import '../parts/toaster.dart';
import '../theme.dart';

/// Sets Frosted up in an app that isn't a [FrostedApp]. Put it in the
/// `builder`, above the navigator, once.
///
/// It chooses the light or the dark theme, draws the background, sets the
/// colours of the status bar, shows the toasts and limits the text scale to
/// [maxTextScale].
///
/// The components behave as on the real platform, or as on the [platform] you
/// give, as for a preview.
///
/// ```dart
/// MaterialApp.router(routerConfig: router, builder: (context, child) => FrostedHost(child: child!))
/// ```
///
/// ```dart
/// FrostedHost(theme: FrostedThemeData.from(accent: const Color(0xFF0A7CFF)), child: child!)
/// ```
class FrostedHost extends StatelessWidget {
  /// Sets Frosted up for [child].
  const FrostedHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.density,
    this.device,
    super.key,
  });

  /// The theme for light mode; null uses [FrostedThemeData.opal]. A change of
  /// the theme is animated.
  final FrostedThemeData? theme;

  /// The theme for dark mode; null uses the dark mode of [theme].
  final FrostedThemeData? darkTheme;

  /// How close the controls are, instead of the density of the themes. Null
  /// keeps theirs, which is compact on a desktop and standard elsewhere
  /// ([FrostedDensity.adaptivePlatformDensity]).
  ///
  /// [FrostedDensity.comfortable] is one step closer than
  /// [FrostedDensity.standard], and [FrostedDensity.compact] two. Tap targets
  /// for a finger keep their size.
  ///
  /// ```dart
  /// MaterialApp(builder: (context, child) => FrostedHost(density: FrostedDensity.compact, child: child!), home: const Text('Home'))
  /// ```
  final FrostedDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `FrostedDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [FrostedTheme] around it.
  final FrostedDevice? device;

  /// Light or dark; null uses that of the platform.
  final Brightness? brightness;

  /// The platform whose behaviour the components have, such as how lists scroll
  /// and text is selected ([RawPlatformScope]); null uses the real one. What
  /// the device does itself, such as its keyboard, doesn't change.
  final TargetPlatform? platform;

  /// The app.
  final Widget child;

  /// The largest text scale: 200%, as WCAG asks for. A larger one of the system
  /// is limited to it.
  static const double maxTextScale = 2;

  /// The navigator on which Frosted shows what covers the whole app, as a
  /// sheet, a dialog or a toast: the outermost one between [context] and the
  /// host. Without one below the host it is the nearest.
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

  /// The colours of the status bar for a [theme].
  static SystemUiOverlayStyle systemBarsOf(FrostedThemeData theme) =>
      theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final dense = density;
    FrostedThemeData packed(FrostedThemeData t) =>
        dense == null && device == null
        ? t
        : t.copyWith(density: dense, device: device);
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
    // Light to dark (or one theme to another) eases through
    // FrostedThemeData.lerp over the look's base timing; a cut under Reduce
    // Motion.
    final themed = RawGradientHost(
      child: MediaQuery.withClampedTextScaling(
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
                return FrostedFirstUse(
                  child: RawBackdropScope(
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
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    // A given platform (a preview's) is the one Frosted's parts behave as:
    // ui_core's platform scope carries it to them.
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
      ..add(EnumProperty<FrostedDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<FrostedDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// Marks where the app begins, so that [FrostedHost.navigatorOf] looks no
/// further up.
class _HostMark extends StatelessWidget {
  const _HostMark({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Gives [child] the dark theme and a light status bar, for controls on a
/// full-screen picture or video. Nothing in it is blurred.
///
/// ```dart
/// FrostedMediaBackground(child: FrostedAppBar(title: Text('Clips')))
/// ```
class FrostedMediaBackground extends StatelessWidget {
  /// Gives [child] the dark theme.
  const FrostedMediaBackground({required this.child, super.key});

  /// The controls on the picture or video.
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
