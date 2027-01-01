import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../density.dart';
import '../device.dart';
import '../theme.dart';
import 'toast.dart';

/// Gives a whole app its theme, its background, its toasts and its [currency].
///
/// A [LedgerApp] has one already. In a `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp` put one into the `builder`, so that dialogs and menus are below
/// it too. Text grows with the device's text size, up to [maxTextScale].
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => LedgerHost(currency: 'EUR', brightness: appearance, child: child!),
///   home: const HomePage(),
/// )
/// ```
class LedgerHost extends StatelessWidget {
  /// A host for [child].
  const LedgerHost({
    required this.currency,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.density,
    this.device,
    super.key,
  });

  /// The light theme; null takes [LedgerThemeData.light].
  final LedgerThemeData? theme;

  /// The dark theme; null takes [LedgerThemeData.dark].
  final LedgerThemeData? darkTheme;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The platform the app behaves like, for scrolling, page changes and text
  /// fields; null takes the device's.
  final TargetPlatform? platform;

  /// How high buttons, fields and rows are, in both themes; null takes each
  /// theme's own.
  ///
  /// ```dart
  /// LedgerHost(currency: 'EUR', density: LedgerDensity.compact, child: app)
  /// ```
  final LedgerDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `LedgerDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [LedgerTheme] around it.
  final LedgerDevice? device;

  /// The currency of every amount, as an ISO 4217 code such as 'EUR'.
  ///
  /// How an amount is written follows the app's language. [currencyOf] reads
  /// the currency.
  final String currency;

  /// The app.
  final Widget child;

  /// The [currency] of the host above [context]. Without a host it throws.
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

  /// The greatest text size, as a multiple of the normal one.
  static const double maxTextScale = 2.0;

  /// The navigator that holds sheets, dialogs, menus and toasts: the outermost
  /// one below the host.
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

  /// Light or dark icons in the status bar, so that they can be seen on
  /// [theme].
  static SystemUiOverlayStyle systemBarsOf(LedgerThemeData theme) =>
      theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  // LedgerSpacing's steps are every 2 from 2 to 40: the grid it declares.
  static const _grid = RawSpacing(grid: 2);

  /// Ledger's own theme in [brightness].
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
      ..add(EnumProperty<LedgerDevice>('device', device, defaultValue: null))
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
    LedgerThemeData dense(LedgerThemeData t) => tight == null && device == null
        ? t
        : t.copyWith(density: tight, device: device);
    final night = dense(darkTheme ?? _base(Brightness.dark));
    final t = wanted == Brightness.dark
        ? night
        : dense(theme ?? _base(Brightness.light));
    // The host's platform in force below it where it is given one; else the
    // one above it, or the device's.
    final platform = this.platform;
    final scaled = MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: AnimatedLedgerTheme(
        data: t,
        darkData: night,
        duration: LedgerMotion.of(context).slowDuration,
        curve: LedgerMotion.of(context).slowCurve,
        // The theme of the moment, on its way from light to dark.
        child: Builder(
          builder: (context) {
            final now = context.ledgerTheme;
            final region = AnnotatedRegion<SystemUiOverlayStyle>(
              value: systemBarsOf(t),
              child: ColoredBox(
                color: now.background,
                child: DefaultTextStyle(
                  style: now.body,
                  // In an app, a field's caret is the accent and its
                  // selection a deeper wash of it.
                  child: DefaultSelectionStyle(
                    cursorColor: now.accent,
                    selectionColor: now.accent.withValues(alpha: 0.3),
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
            return platform == null
                ? region
                : RawPlatformScope(platform: platform, child: region);
          },
        ),
      ),
    );
    return _CurrencyScope(currency: currency, child: scaled);
  }
}

/// The currency, for [LedgerHost.currencyOf].
class _CurrencyScope extends InheritedWidget {
  const _CurrencyScope({required this.currency, required super.child});

  final String currency;

  @override
  bool updateShouldNotify(_CurrencyScope old) => old.currency != currency;
}

/// Where the app begins, for [LedgerHost.navigatorOf].
class _HostMark extends StatelessWidget {
  const _HostMark({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Gives [child] the dark theme and a light status bar, for buttons over a
/// photo or a video.
class LedgerMediaBackground extends StatelessWidget {
  /// The dark theme for [child].
  const LedgerMediaBackground({required this.child, super.key});

  /// What is over the photo or the video.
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
