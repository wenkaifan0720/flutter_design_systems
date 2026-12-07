import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../density.dart';
import '../page_motion.dart';
import '../theme.dart';
import 'toast.dart';

/// Ledger over a whole app, its one mount: the theme for the brightness in
/// force ([theme] in light mode, [darkTheme] in dark mode), published
/// as a [LedgerTheme]; the background painted behind the app, the body type as
/// the default text style, the status bar's polarity, Ledger's page motion
/// for pushed routes, and the toasts ([LedgerToaster]) for
/// `LedgerToast.show`. It lets the reader's text size reach [maxTextScale]
/// (200%): rows grow and wrap to it, and past it a page stands at 200%
/// rather than break. Light to dark, or one palette to another, the paper and
/// the text colour fade across in [LedgerMotion.slow] ([AnimatedLedgerTheme]); with
/// reduced motion on they change at once.
///
/// [LedgerApp] mounts one. An app on `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp` mounts it once in the app's `builder`, above its
/// Navigator, so every page, dialog and menu stands inside it. A bare [LedgerTheme] gives a
/// subtree the theme alone: no toasts, no background, no fade.
///
/// The host follows the device's platform for behaviour (scroll physics, text
/// selection, back gestures) unless given a [platform]: a preview drawing one
/// platform's screen on another device passes the one it draws.
///
/// How its settings combine: [brightness] (or the platform) picks light or
/// dark. In light mode the theme is [theme]; in dark mode it is [darkTheme]. Either
/// left out is Ledger's own book in that brightness
/// ([LedgerThemeData.light], [LedgerThemeData.dark]). [density], when given, stands
/// over both, whichever theme they come from. The window's width changes
/// none of them: the parts follow the width themselves.
/// Money prints in the app's [currency], an ISO 4217 code: every part that
/// shows an amount reads it from the host ([currencyOf]).
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => LedgerHost(currency: 'EUR', brightness: appearance, child: child!),
///   home: const HomePage(),
/// )
/// ```
class LedgerHost extends StatelessWidget {
  /// Mounts Ledger over [child].
  const LedgerHost({
    required this.currency,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.density,
    super.key,
  });

  /// The light theme; null is Ledger's own book in light mode,
  /// [LedgerThemeData.light] (an app's own colours: [LedgerThemeData.from]).
  final LedgerThemeData? theme;

  /// The dark theme; null is Ledger's own book by lamplight,
  /// [LedgerThemeData.dark].
  final LedgerThemeData? darkTheme;

  /// Pins the appearance; null follows the platform.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows (scroll physics, text
  /// selection, back gestures), as `ThemeData.platform` does; null follows the
  /// device's.
  final TargetPlatform? platform;

  /// How tightly controls and rows are set, in light and dark mode; null keeps
  /// the theme's own (a palette's follows the platform: compact on a
  /// desktop).
  ///
  /// ```dart
  /// LedgerHost(currency: 'EUR', density: LedgerDensity.compact, child: app)
  /// ```
  final LedgerDensity? density;

  /// The app's currency, as an ISO 4217 code ('EUR', 'USD', 'JPY'). Every
  /// amount Ledger prints is in it: its symbol and where it stands, its
  /// digits and separators follow the reader's locale ("$1,326.44" in
  /// American English, "1.326,44 €" in German), and a currency with no minor
  /// unit (the yen) prints no cents. Read it below the host with
  /// [currencyOf].
  final String currency;

  /// The app.
  final Widget child;

  /// The currency of the [LedgerHost] above [context]. A part that prints an
  /// amount needs one: with no host above, it throws, naming the fix.
  ///
  /// ```dart
  /// Text(LedgerHost.currencyOf(context))
  /// ```
  static String currencyOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_CurrencyScope>();
    if (scope == null) {
      throw FlutterError.fromParts([
        ErrorSummary('No LedgerHost above this widget to name the currency.'),
        ErrorDescription(
          "Ledger prints money in the app's currency, which only the host "
          'knows; it assumes none.',
        ),
        ErrorHint(
          "Mount LedgerHost(currency: 'EUR', child: ...) in the app's "
          'builder, above the part that prints the amount.',
        ),
      ]);
    }
    return scope.currency;
  }

  /// The largest text scale a Ledger page lays out at: 200%, as WCAG's
  /// resize text asks.
  static const double maxTextScale = 2.0;

  /// The app's own root navigator, where Ledger raises what covers the
  /// whole app (a sheet, a dialog, a menu, a toast): the outermost Navigator
  /// between [context] and the host above it. A render host that nests the
  /// app under a navigator of its own (a preview frame) stays outside, so
  /// what the app mounts above its navigator (its provider scope, its router)
  /// reaches the route. With no navigator below the host (a page preview),
  /// the nearest one.
  ///
  /// ```dart
  /// LedgerHost.navigatorOf(context).push(route)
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
  static SystemUiOverlayStyle systemBarsOf(LedgerThemeData theme) =>
      theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  // LedgerSpacing's steps are every 2 from 2 to 40: the grid it declares.
  static const _grid = RawSpacing(grid: 2);

  /// The theme in [brightness] when the app gives none: Ledger's own book.
  LedgerThemeData _base(Brightness brightness) {
    return LedgerThemeData.fromPalette(
      LedgerThemeData.defaultPalette,
      brightness,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('currency', currency))
      ..add(
        DiagnosticsProperty<LedgerThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<LedgerDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final tight = density;
    LedgerThemeData dense(LedgerThemeData t) =>
        tight == null ? t : t.copyWith(density: tight);
    final night = dense(darkTheme ?? _base(Brightness.dark));
    final t = wanted == Brightness.dark
        ? night
        : dense(theme ?? _base(Brightness.light));
    // Behaviour follows the device's platform unless the host is given one (a
    final platform = this.platform ?? defaultTargetPlatform;
    final scaled = MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: AnimatedLedgerTheme(
        data: t,
        darkData: night,
        duration: LedgerMotion.of(context).slowDuration,
        curve: LedgerMotion.of(context).slowCurve,
        // The theme of the moment, on its way from day to night.
        child: Builder(
          builder: (context) {
            final now = context.ledgerTheme;
            return Theme(
              data: _materialThemeFor(now, platform),
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: systemBarsOf(t),
                child: ColoredBox(
                  color: now.background,
                  child: DefaultTextStyle(
                    style: now.body,
                    child: IconTheme(
                      data: IconThemeData(color: now.textPrimary, size: 24),
                      // Ledger's parts stand on a 2-pt grid (LedgerSpacing's
                      // steps), declared for ui_core's spacing check.
                      child: RawSpacingScope(
                        spacing: _grid,
                        // Toasts stand over the app, above its navigator.
                        child: LedgerToaster(child: _HostMark(child: child)),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return _CurrencyScope(currency: currency, child: scaled);
  }
}

/// The host's currency, for [LedgerHost.currencyOf].
class _CurrencyScope extends InheritedWidget {
  const _CurrencyScope({required this.currency, required super.child});

  final String currency;

  @override
  bool updateShouldNotify(_CurrencyScope old) => old.currency != currency;
}

/// Where the app below a [LedgerHost] begins: [LedgerHost.navigatorOf]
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
class LedgerMediaBackground extends StatelessWidget {
  /// Stands [child] on the media background.
  const LedgerMediaBackground({required this.child, super.key});

  /// The chrome drawn over the media.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = LedgerTheme.darkOf(context);
    return LedgerTheme(
      data: dark,
      darkData: dark,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: child,
      ),
    );
  }
}

/// The same as [LedgerMediaBackground].
@Deprecated(
  'Use LedgerMediaBackground. This was deprecated in ledger_ui 4.1.0.',
)
class LedgerMediaGround extends LedgerMediaBackground {
  /// The same as [LedgerMediaBackground.new].
  const LedgerMediaGround({required super.child, super.key});
}

/// The Material theme per Ledger theme and platform, built once: the host
/// runs again on every navigation (the router's builder). The presets are one
/// instance per id and appearance, so this stays small.
final Map<TargetPlatform, Expando<ThemeData>> _materialThemes = {
  for (final p in TargetPlatform.values) p: Expando<ThemeData>('quire'),
};

ThemeData _materialThemeFor(LedgerThemeData t, TargetPlatform platform) =>
    _materialThemes[platform]![t] ??= _ledgerMaterialTheme(t, platform);

/// The thin Material `ThemeData` the platform primitives under a
/// [LedgerHost] still read: a `Scaffold`'s background, a `TextField`'s
/// selection tint and cursor, a sheet's route. No token lives here;
/// Ledger components read [LedgerThemeData] through
/// `context.ledgerTheme`.
ThemeData _ledgerMaterialTheme(LedgerThemeData t, TargetPlatform platform) =>
    ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      platform: platform,
      fontFamily: t.body.fontFamily,
      scaffoldBackgroundColor: t.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: ColorScheme(
        brightness: t.brightness,
        primary: t.accent,
        onPrimary: t.onAccent,
        secondary: t.surfaceInverse,
        onSecondary: t.textInverse,
        // Material writes its error words in it: the vermilion as words.
        error: t.over,
        onError: t.onDanger,
        surface: t.background,
        onSurface: t.textPrimary,
        outline: t.borderStrong,
        outlineVariant: t.border,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.accent,
        selectionColor: t.accent.withValues(alpha: 0.3),
        selectionHandleColor: t.accent,
      ),
      dividerTheme: DividerThemeData(color: t.hairline, thickness: 1),
      // A page pushed under the host is laid down in Ledger's motion (and on
      // iOS keeps its edge swipe back): this theme stands nearest the
      // navigator, so without the map its routes would fly in on the
      // platform's slide or zoom, a LedgerPage's included.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: ledgerPageTransitions,
      ),
    );
