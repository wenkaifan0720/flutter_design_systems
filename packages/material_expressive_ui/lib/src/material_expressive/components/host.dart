/// Theme and platform services for the Expressive component library.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart'
    show RawMotionMode, RawMotionScope, RawPlatformScope;

import '../color.dart';
import '../parts/snack_host.dart';
import '../internal/tokens/behavior.g.dart';
import '../motion.dart';
import '../theme.dart';

/// The app's host: mounts the Expressive theme in force (light or dark by
/// [brightness], or by the platform's when null) on an
/// [ExpressiveTheme]; the platform its parts behave as ([platform], as a
/// ui_core `RawPlatformScope`; else the scope's above, else the device's); the background (the `surface` role); the text and icon defaults (Compose's
/// `bodyLarge` in `onSurface`); the text-selection colours (primary, its
/// background at `ExpressiveHostBehavior.textSelectionBackgroundOpacity`); and on
/// Android, edge-to-edge system bars: transparent, their icons contrasting
/// with the background (asked of the device by the outermost host on an Android
/// device, whatever [platform] says).
///
/// Mounted once, around the router's Navigator:
/// `MaterialApp.router(builder: (context, child) => ExpressiveHost(child: child!))`.
///
/// Which theme it wears: [brightness] (or the platform's, when null) picks
/// light or dark. In light mode it wears [theme], in dark mode [darkTheme]; while the
/// platform asks for high contrast, [highContrastTheme] and
/// [highContrastDarkTheme] come first. Where the theme for that brightness
/// is null, it wears Baseline's ([ExpressiveThemeData.baseline]), at high
/// contrast when the platform asks for it. [density], when set, is the
/// density of whichever theme it wears; null leaves each theme's own. The
/// window's width plays no part: the shell and the pages adapt to it.
class ExpressiveHost extends StatefulWidget {
  /// A host mounting the Expressive theme over [child].
  const ExpressiveHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.brightness,
    this.platform,
    this.density,
    super.key,
  });

  /// What the host stands the theme over: the app.
  final Widget child;

  /// The light theme; null wears Baseline's.
  final ExpressiveThemeData? theme;

  /// The dark theme; null wears Baseline's.
  final ExpressiveThemeData? darkTheme;

  /// The light theme while the platform asks for high contrast
  /// (`MediaQuery.highContrastOf`), as `MaterialApp.highContrastTheme`:
  /// null wears [theme], or Baseline at high contrast when [theme] is null
  /// too.
  ///
  /// ```dart
  /// ExpressiveHost(
  ///   theme: ExpressiveThemeData.from(seed: brand),
  ///   highContrastTheme: ExpressiveThemeData.from(
  ///     seed: brand,
  ///     contrastLevel: 1,
  ///   ),
  ///   child: child,
  /// )
  /// ```
  final ExpressiveThemeData? highContrastTheme;

  /// The dark theme while the platform asks for high contrast, as
  /// `MaterialApp.highContrastDarkTheme`: null wears [darkTheme], or Baseline
  /// at high contrast when [darkTheme] is null too.
  final ExpressiveThemeData? highContrastDarkTheme;

  /// The brightness to wear; null follows the platform's.
  final Brightness? brightness;

  /// The platform Expressive's parts and ui_core's follow below the host — a
  /// page's motion and back gesture, a sheet's swipe, a ripple, a text
  /// field's handles, lens and menu — put in force as a ui_core
  /// `RawPlatformScope`; null follows the `RawPlatformScope` above, else the
  /// device's (`defaultTargetPlatform`). Gestures (scroll physics, a drag's
  /// slop) stay the device's. A preview that draws one platform's phone on
  /// another device passes the platform it draws.
  /// The system bars are the device's, not the drawn platform's: the
  /// outermost host asks for edge-to-edge whenever the device is Android,
  /// whatever this says, and a host inside another (a preview in an app)
  /// leaves them to the outer one.
  ///
  /// ```dart
  /// ExpressiveHost(platform: TargetPlatform.iOS, child: child)
  /// ```
  final TargetPlatform? platform;

  /// How tight the controls stand, in light and dark mode, in whichever theme
  /// the host wears ([ExpressiveDensity.standard], `comfortable` or
  /// `compact`); null leaves each theme's own, which adapts to the platform
  /// when the theme sets none. A reader's choice of density goes here, next
  /// to [brightness].
  ///
  /// ```dart
  /// ExpressiveHost(density: ExpressiveDensity.compact, child: child)
  /// ```
  final ExpressiveDensity? density;

  static Color _selectionOf(ExpressiveColorScheme c) => c.primary.withValues(
    alpha: ExpressiveHostBehavior.textSelectionBackgroundOpacity,
  );

  /// Android's edge-to-edge system bars over [theme]'s background: transparent,
  /// no contrast scrim, icons dark on a light background and light on a dark
  /// one.
  static SystemUiOverlayStyle systemBarsOf(ExpressiveThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    final transparent = theme.colors.surface.withValues(alpha: 0);
    return SystemUiOverlayStyle(
      statusBarColor: transparent,
      statusBarBrightness: theme.brightness,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: transparent,
      systemNavigationBarDividerColor: transparent,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );
  }

  /// The theme a media page ([ExpressiveMediaTheme]) wears under the
  /// nearest host: the host's dark theme, whatever brightness the app is in;
  /// Baseline's dark theme outside any host.
  static ExpressiveThemeData mediaThemeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ExpressiveHostDark>()?.dark ??
      ExpressiveThemeData.baseline(Brightness.dark);

  @override
  State<ExpressiveHost> createState() => _ExpressiveHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'highContrastTheme',
          highContrastTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'highContrastDarkTheme',
          highContrastDarkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Brightness?>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TargetPlatform?>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ExpressiveDensity?>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// The dark theme a host wears, published for [ExpressiveMediaTheme].
class _ExpressiveHostDark extends InheritedWidget {
  const _ExpressiveHostDark({required this.dark, required super.child});

  final ExpressiveThemeData dark;

  @override
  bool updateShouldNotify(_ExpressiveHostDark oldWidget) =>
      dark != oldWidget.dark;
}

/// A subtree on a media background — a full-bleed feed of video or photographs:
/// the host's dark theme ([ExpressiveHost.mediaThemeOf]) and its system bars
/// — light icons — whatever brightness the app is in. Wrap a page that stands on media (a
/// feed's root, a pushed player) in one, so its app bar and back arrow are
/// drawn in the dark scheme, and a part of your own that stands on media the
/// same way; the gallery's shell mounts one around its bar on a media tab.
///
/// ```dart
/// ExpressiveMediaTheme(child: ExpressiveScaffold(title: Text('Reel'), body: reel))
/// ```
class ExpressiveMediaTheme extends StatelessWidget {
  /// A media theme around [child].
  const ExpressiveMediaTheme({required this.child, super.key});

  /// What stands on the media background.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ExpressiveHost.mediaThemeOf(context);
    return ExpressiveTheme(
      data: theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: ExpressiveHost.systemBarsOf(theme),
        child: child,
      ),
    );
  }
}

class _ExpressiveHostState extends State<ExpressiveHost> {
  /// Whether this host has asked Android for edge-to-edge: once, when it
  /// first runs on an Android device as the outermost host (a host inside
  /// another, a preview's, leaves the bars to the outer one). The device
  /// decides, never [ExpressiveHost.platform].
  bool _edgeToEdge = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_edgeToEdge &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        context.getInheritedWidgetOfExactType<_ExpressiveHostDark>() == null) {
      _edgeToEdge = true;
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ??
        MediaQuery.maybePlatformBrightnessOf(context) ??
        Brightness.light;
    // The platform's high contrast picks the high-contrast pair, as
    // MaterialApp does; Baseline has its own, baked.
    final high = MediaQuery.maybeHighContrastOf(context) ?? false;
    ExpressiveThemeData fallback(Brightness brightness) =>
        ExpressiveThemeData.baseline(brightness, high ? 1 : 0);
    final density = widget.density;
    // The host's density over whichever theme it wears.
    ExpressiveThemeData dense(ExpressiveThemeData t) =>
        density == null ? t : t.copyWith(density: density);
    final dark = dense(
      (high ? widget.highContrastDarkTheme : null) ??
          widget.darkTheme ??
          fallback(Brightness.dark),
    );
    final theme = wanted == Brightness.dark
        ? dark
        : dense(
            (high ? widget.highContrastTheme : null) ??
                widget.theme ??
                fallback(Brightness.light),
          );
    // Behaviour follows the platform in force (the device's) unless the host
    // is given one (a preview's register).
    final platform = widget.platform ?? RawPlatformScope.of(context);
    // Reduce Motion cuts, as Compose does when the platform turns
    // animations off and as Material's parts take no time under
    // MediaQuery.disableAnimations: below the host every spring lands at
    // once, ui_core's parts' too. Always a scope, so a change of the
    // setting keeps the app's state.
    final motion = RawMotionScope.of(context) == RawMotionMode.full
        ? RawMotionMode.full
        : RawMotionMode.off;
    // Day to night (or a new palette) springs: the whole theme lerps on the
    // default effects spring, as AnimatedExpressiveTheme does, so every
    // colour cross-fades from where it is.
    return RawMotionScope(
      mode: motion,
      child: _ExpressiveHostDark(
        dark: dark,
        child: ExpressiveSpringTween<ExpressiveThemeData>(
          value: theme,
          motion: ExpressiveMotionKey.defaultEffects,
          lerp: ExpressiveThemeData.lerp,
          builder: (context, theme, child) {
            final c = theme.colors;
            return RawPlatformScope(
              platform: platform,
              child: ExpressiveTheme(
                data: theme,
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: ExpressiveHost.systemBarsOf(theme),
                  child: ColoredBox(
                    color: c.surface,
                    child: DefaultSelectionStyle(
                      cursorColor: c.primary,
                      selectionColor: ExpressiveHost._selectionOf(c),
                      child: DefaultTextStyle(
                        style: theme.type.bodyLarge.copyWith(
                          color: c.onSurface,
                        ),
                        child: IconTheme(
                          data: IconThemeData(color: c.onSurface),
                          child: child!,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
          // The snackbars, under the theme, over the app.
          child: ExpressiveSnackBarHost(child: widget.child),
        ),
      ),
    );
  }
}
