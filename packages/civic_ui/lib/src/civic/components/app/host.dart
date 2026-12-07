import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show PageTransitionsTheme, Theme;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../toast/toast.dart';
import 'routes.dart';

/// Civic over a whole app: the theme for the brightness in force ([theme]
/// in light mode, [darkTheme] in dark mode), the page's background, words and glyphs, the
/// status bar's polarity, Civic's page change on every platform
/// ([CivicPageTransitions]) and a [CivicToaster] for `CivicToast.show`. A
/// change of theme (day to night, another palette) blends over 200 ms, as
/// Material's `AnimatedTheme` does. It never clamps the text scale: a
/// reader at 200% gets 200%, and Civic's parts grow to hold it.
///
/// How its settings combine: [brightness], else the platform, picks day or
/// night. That side's theme is [theme] in light mode or [darkTheme] in dark mode when
/// given, else [palette]'s theme for that side, else Civic's blue. Civic has
/// no density setting: its controls keep one size at every width, as a
/// public service's do. The window's width changes none of these.
///
/// Mount it once, above the app's Navigator, so every page, dialog and menu
/// stands inside it: [CivicApp] does, and an app on another app widget puts
/// it in that widget's `builder:`. Behaviour (scrolling, selection, the way
/// back) follows the app's platform, or [platform] when given.
///
/// ```dart
/// WidgetsApp.router(
///   color: const Color(0xFF0F4C81),
///   routerConfig: router,
///   builder: (context, child) => CivicHost(child: child!),
/// )
/// ```
class CivicHost extends StatelessWidget {
  /// Civic over [child].
  const CivicHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.platform,
  });

  /// The app.
  final Widget child;

  /// The theme in light mode; null is Civic's own.
  final CivicThemeData? theme;

  /// The theme in dark mode; null is Civic's own.
  final CivicThemeData? darkTheme;

  /// The palette in light and dark mode where [theme] or [darkTheme] is null:
  /// [CivicThemeData.defaultPalette] or one of the app's own (the app's
  /// stored choice); null is Civic's blue.
  final RawNamedPalette? palette;

  /// Pins the appearance; null follows the platform.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows (scrolling, selection, the
  /// way back), as `ThemeData.platform` does; null keeps the app's own. A
  /// preview that draws one platform's screen on another device passes the
  /// platform it draws.
  final TargetPlatform? platform;

  // Civic's own themes, made once; an app's own palette's are made as it is
  // given.
  static final Map<Brightness, CivicThemeData> _made = {};

  static CivicThemeData _themeFor(
    RawNamedPalette? palette,
    Brightness brightness,
  ) => palette == null || palette == CivicThemeData.defaultPalette
      ? _made.putIfAbsent(
          brightness,
          () => brightness == Brightness.dark
              ? CivicThemeData.dark()
              : CivicThemeData.light(),
        )
      : CivicThemeData.fromPalette(palette, brightness);

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final t = wanted == Brightness.dark
        ? darkTheme ?? _themeFor(palette, Brightness.dark)
        : theme ?? _themeFor(palette, Brightness.light);
    // The platform behaved as: [platform] when given (a preview's), else the
    final platform = this.platform ?? Theme.of(context).platform;
    return AnimatedCivicTheme(
      data: t,
      child: CivicToaster(
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: t.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          // The ground blends with the theme.
          child: _Ground(
            // Read under CivicTheme: the Material theme Civic puts there (a
            // text field's caret, selection and handles in Civic's colours),
            // not the app's from round the host.
            child: Builder(
              builder: (context) => Theme(
                data: Theme.of(context).copyWith(
                  // Civic's page change, on every platform.
                  pageTransitionsTheme: const PageTransitionsTheme(
                    builders: civicPageTransitions,
                  ),
                  platform: platform,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      );
  }
}

// The page's ground in the theme in force, as it blends.
class _Ground extends StatelessWidget {
  const _Ground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.civicTheme.background, child: child);
}
