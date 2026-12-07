import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../crt.dart';
import '../localizations.dart';
import '../theme.dart';
import 'feedback.dart';
import 'route.dart';

import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;

/// The theme [TermHost] and [TermApp] put in force: in dark mode [darkTheme] or
/// [palette]'s, in light mode [theme] or [palette]'s.
TermThemeData _themeOf(
  Brightness wanted, {
  TermThemeData? theme,
  TermThemeData? darkTheme,
  RawNamedPalette? palette,
}) {
  final chosen = palette ?? TermThemeData.defaultPalette;
  return wanted == Brightness.dark
      ? darkTheme ?? TermThemeData.fromPalette(chosen, Brightness.dark)
      : theme ?? TermThemeData.fromPalette(chosen, Brightness.light);
}

/// Terminal over a whole app, its one mount: the theme for the brightness
/// in force ([theme] in light mode, [darkTheme] in dark mode, or a [palette]'s),
/// published as a [TermTheme] (the grid, the text, the page motion, the
/// minimum tap target); the screen painted behind the app, the status bar's polarity,
/// and the toasts ([TermToaster]) for [showTermToast]. Light to dark, or
/// one palette to another, the screen blends across in 200 ms
/// ([AnimatedTermTheme]); under Reduce Motion it cuts.
///
/// Which theme: in light mode [theme], or, when it is null,
/// `TermThemeData.fromPalette(palette, Brightness.light)`; in dark mode
/// [darkTheme], or `TermThemeData.fromPalette(palette, Brightness.dark)`.
/// A given [theme] or [darkTheme] is used whole: [palette] doesn't change
/// it. Light or dark is [brightness], or the platform's when it is null. The
/// window's width plays no part: the grid is the theme's
/// [TermThemeData.grid] grown by the reader's text scale, and the minimum tap target
/// follows the pointer (two lines for a finger, one for a mouse), on a phone
/// as at a desk. Terminal has no density knob: a denser or roomier screen is
/// another [TermThemeData.grid].
///
/// [TermApp] mounts it over its pages. Under `MaterialApp`, `CupertinoApp`
/// or [WidgetsApp], mount it once in the app's `builder`, above its
/// Navigator, so every page, dialog and menu stands inside it. Load the bundled fonts with
/// [termLoadFonts] before the first frame. A bare [TermTheme] gives a
/// subtree the theme alone: no toasts, no screen, no fade.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => TermHost(brightness: appearance, child: child!),
///   home: const HomePage(),
/// )
/// ```
class TermHost extends StatelessWidget {
  /// Mounts Terminal over [child].
  const TermHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    super.key,
  });

  /// The light theme; null is the [palette]'s in light mode.
  final TermThemeData? theme;

  /// The dark theme; null is the [palette]'s in dark mode.
  final TermThemeData? darkTheme;

  /// The palette in light and dark mode where [theme] or [darkTheme] is null:
  /// the app's own ([TermThemeData.fromPalette]); null is
  /// [TermThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Pins the appearance; null follows the platform.
  final Brightness? brightness;

  /// The app.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TermThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<TermThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeOf(
      brightness ?? MediaQuery.platformBrightnessOf(context),
      theme: theme,
      darkTheme: darkTheme,
      palette: palette,
    );
    return AnimatedTermTheme(
      data: data,
      child: Builder(
        builder: (context) {
          final now = TermTheme.of(context);
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: data.brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: TermCrtScreen(
              child: ColoredBox(
                color: now.background,
                // Toasts stand over the app, above its navigator.
                child: TermToaster(child: child),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A Terminal app: Flutter's [WidgetsApp] with Terminal over the whole of
/// it, as `CupertinoApp` is Cupertino's. It is all an app needs from
/// Terminal, with no Material in the app's code:
///
/// * [TermHost] over every page, dialog and menu, with the theme in light mode
///   ([theme]) and in dark mode ([darkTheme]), or a [palette]'s, in the
///   [brightness] asked for or the platform's;
/// * Terminal's screen change ([TermPageRoute]) for [home] and every page
///   pushed by name;
/// * the grid's text as the default text style;
/// * a scroll that stretches at its end on Android, as Material's does, with
///   no glow, and Terminal's bar on a desktop (one cell wide, as
///   `TermScrollArea`'s);
/// * the text Terminal and ui_core say ([TermLocalizations],
///   [RawWidgetsLocalizations], which words a text field's copy and paste
///   menu in 30 languages), and each language's reading direction (Arabic,
///   Persian, Hebrew, Pashto, Sindhi and Urdu right to left);
/// * until 5.0, Material's and Cupertino's English words, for the app's own
///   Material or Cupertino widgets: 5.0 leaves them to the app's delegates.
///
/// An app's own [localizationsDelegates] come first and win. List the
/// languages the app speaks in [supportedLocales]; Flutter resolves the
/// device's language to one of them.
///
/// Load the bundled fonts with [termLoadFonts] after
/// `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`, so
/// nothing is measured in a fallback font.
///
/// ```dart
/// TermApp(
///   title: 'slipway',
///   home: const HomePage(),
/// )
/// ```
///
/// [TermApp.router] takes a [Router]'s config instead of [home] and [routes].
class TermApp extends StatefulWidget {
  /// An app whose [Navigator] shows [home], [routes] by name and what
  /// [onGenerateRoute] makes.
  const TermApp({
    super.key,
    this.navigatorKey,
    this.home,
    Map<String, WidgetBuilder> this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.onNavigationNotification,
    List<NavigatorObserver> this.navigatorObservers =
        const <NavigatorObserver>[],
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose [Router] shows its pages, from [routerConfig] or from
  /// [routerDelegate] and its parser and provider.
  const TermApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.onNavigationNotification,
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
  }) : assert(routerDelegate != null || routerConfig != null),
       navigatorObservers = null,
       navigatorKey = null,
       onGenerateRoute = null,
       home = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       routes = null,
       initialRoute = null;

  /// The key of the app's [Navigator], to push from outside the tree.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page, at `/`.
  final Widget? home;

  /// The pages by name; each is pushed with Terminal's screen change.
  final Map<String, WidgetBuilder>? routes;

  /// The name of the first page shown.
  final String? initialRoute;

  /// Makes the route for a name [routes] does not hold.
  final RouteFactory? onGenerateRoute;

  /// Makes the first routes from [initialRoute].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Makes the route for a name nothing else knows.
  final RouteFactory? onUnknownRoute;

  /// Called when the app's navigator reports a change, before the platform
  /// is told whether it can pop.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// Watch the app's navigator.
  final List<NavigatorObserver>? navigatorObservers;

  /// Builds over the app's pages, under Terminal: read [TermTheme] here.
  final TransitionBuilder? builder;

  /// The app's name for the platform's task switcher.
  final String? title;

  /// The app's name in the reader's language, read under the app's
  /// localizations.
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's task switcher; null is the theme's
  /// accent.
  final Color? color;

  /// The theme in light mode; null is [palette]'s in light mode.
  final TermThemeData? theme;

  /// The theme in dark mode; null is [palette]'s in dark mode.
  final TermThemeData? darkTheme;

  /// The palette in light and dark mode where [theme] or [darkTheme] is null
  /// ([TermThemeData.fromPalette]); null is Terminal's own.
  final RawNamedPalette? palette;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The app's language; null is the device's, resolved against
  /// [supportedLocales].
  final Locale? locale;

  /// The app's own localizations, before Terminal's: the first delegate of
  /// a type wins.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Chooses the app's language from the device's list.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the app's language from the device's first.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app speaks.
  final Iterable<Locale> supportedLocales;

  /// Shows the performance overlay.
  final bool showPerformanceOverlay;

  /// Shows the semantics tree in place of the app.
  final bool showSemanticsDebugger;

  /// Shows the debug banner in a debug build.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts, in place of [WidgetsApp.defaultShortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions, in place of [WidgetsApp.defaultActions].
  final Map<Type, Action<Intent>>? actions;

  /// The id that restores the app's state.
  final String? restorationScopeId;

  /// How the app's lists scroll; null stretches at the end on Android, with
  /// no glow, and gives each scroll view Terminal's bar on a desktop.
  final ScrollBehavior? scrollBehavior;

  /// The [Router]'s source of route information.
  final RouteInformationProvider? routeInformationProvider;

  /// Parses route information into the [Router]'s configuration.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the [Router]'s pages.
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the platform's back button to the [Router].
  final BackButtonDispatcher? backButtonDispatcher;

  /// The [Router]'s whole configuration.
  final RouterConfig<Object>? routerConfig;

  @override
  State<TermApp> createState() => _TermAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<TermThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<TermThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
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
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null));
  }
}

class _TermAppState extends State<TermApp> {
  final HeroController _heroController = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  // The app's own first, then Terminal's, ui_core's (the copy and paste
  // menu's words among them), and each language's direction.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    TermLocalizations.delegate,
    RawWidgetsLocalizations.delegate,
    // Material's and Cupertino's English words, for the app's own Material
    // or Cupertino widgets: given until 5.0, which leaves them to the app.
    const _EveryLocale<MaterialLocalizations>(
      DefaultMaterialLocalizations.load,
    ),
    const _EveryLocale<CupertinoLocalizations>(
      DefaultCupertinoLocalizations.load,
    ),
    _ReadingDirection.delegate,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return TermHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      child: builder == null
          ? child ?? const SizedBox.shrink()
          : Builder(builder: (context) => builder(context, child)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeOf(
      widget.brightness ?? MediaQuery.platformBrightnessOf(context),
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
    );
    final color = widget.color ?? data.accent;
    final Widget app = _usesRouter
        ? WidgetsApp.router(
            key: GlobalObjectKey(this),
            routeInformationProvider: widget.routeInformationProvider,
            routeInformationParser: widget.routeInformationParser,
            routerDelegate: widget.routerDelegate,
            routerConfig: widget.routerConfig,
            backButtonDispatcher: widget.backButtonDispatcher,
            onNavigationNotification: widget.onNavigationNotification,
            builder: _host,
            title: widget.title,
            onGenerateTitle: widget.onGenerateTitle,
            textStyle: data.textStyle,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeResolutionCallback: widget.localeResolutionCallback,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          )
        : WidgetsApp(
            key: GlobalObjectKey(this),
            navigatorKey: widget.navigatorKey,
            navigatorObservers: widget.navigatorObservers!,
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => TermPageRoute<T>(settings: settings, builder: builder),
            home: widget.home,
            routes: widget.routes!,
            initialRoute: widget.initialRoute,
            onGenerateRoute: widget.onGenerateRoute,
            onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
            onUnknownRoute: widget.onUnknownRoute,
            onNavigationNotification: widget.onNavigationNotification,
            builder: _host,
            title: widget.title,
            onGenerateTitle: widget.onGenerateTitle,
            textStyle: data.textStyle,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeResolutionCallback: widget.localeResolutionCallback,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
    return ScrollConfiguration(
      behavior: widget.scrollBehavior ?? const _TermScrollBehavior(),
      child: HeroControllerScope(controller: _heroController, child: app),
    );
  }
}

// A list's end stretches on Android, as Material's does; nothing glows. On a
// desktop a scroll view takes Terminal's bar, as TermScrollArea draws it: a
// block one cell wide in the theme's scrollbar ink, that steps off rather
// than fade.
class _TermScrollBehavior extends ScrollBehavior {
  const _TermScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final controller = details.controller;
    if (controller == null) return child;
    switch (getPlatform(context)) {
      case TargetPlatform.linux ||
          TargetPlatform.macOS ||
          TargetPlatform.windows:
        final theme = TermTheme.of(context);
        final grid = context.termGrid;
        final vertical =
            axisDirectionToAxis(details.direction) == Axis.vertical;
        return RawScrollbar(
          controller: controller,
          thumbColor:
              RawStyleOf([
                theme.components.scrollbar,
              ], const {}).backgroundColor ??
              theme.dim,
          thickness: vertical ? grid.cellWidth : grid.lineHeight / 2,
          radius: Radius.zero,
          minThumbLength: grid.lineHeight,
          timeToFade: const Duration(milliseconds: 900),
          fadeDuration: Duration.zero,
          child: child,
        );
      case TargetPlatform.android ||
          TargetPlatform.fuchsia ||
          TargetPlatform.iOS:
        return child;
    }
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };
}

// Loads [T] for every language: English words where Flutter's own delegate
// speaks English alone, so a text field's menu is never without words.
class _EveryLocale<T> extends LocalizationsDelegate<T> {
  const _EveryLocale(this._load);

  final Future<T> Function(Locale locale) _load;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => _load(locale);

  @override
  bool shouldReload(_EveryLocale<T> old) => false;
}

// Flutter's English widget words, read in the language's own direction.
class _ReadingDirection extends DefaultWidgetsLocalizations {
  const _ReadingDirection(this.textDirection);

  @override
  final TextDirection textDirection;

  static const Set<String> _rightToLeft = {'ar', 'fa', 'he', 'ps', 'sd', 'ur'};

  static Future<WidgetsLocalizations> _load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _ReadingDirection(
          _rightToLeft.contains(locale.languageCode)
              ? TextDirection.rtl
              : TextDirection.ltr,
        ),
      );

  static const LocalizationsDelegate<WidgetsLocalizations> delegate =
      _EveryLocale<WidgetsLocalizations>(_load);
}

/// [child] seen on a cathode-ray screen: [crt], or the theme's [TermThemeData.crt]. Draws nothing over it when
/// that is off. Pointers and screen readers pass through to [child].
///
/// ```dart
/// TermCrtScreen(crt: TermCrt.amber, child: TermPane(title: Text('log'), child: Text('ok')))
/// ```
class TermCrtScreen extends StatelessWidget {
  /// [child] under [crt].
  const TermCrtScreen({super.key, this.crt, required this.child});

  /// The screen; null, the theme's.
  final TermCrt? crt;

  /// What is shown.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final crt = this.crt ?? theme.crt;
    if (crt.isOff) return child;
    final day = theme.brightness == Brightness.light;
    var out = child;
    final tint = crt.tint;
    if (tint != null) {
      // One phosphor: each colour's brightness, in the tint's shades.
      final (r, gr, b) = (tint.r, tint.g, tint.b);
      out = ColorFiltered(
        colorFilter: ColorFilter.matrix([
          0.2126 * r, 0.7152 * r, 0.0722 * r, 0, 0, //
          0.2126 * gr, 0.7152 * gr, 0.0722 * gr, 0, 0, //
          0.2126 * b, 0.7152 * b, 0.0722 * b, 0, 0, //
          0, 0, 0, 1, 0, //
        ]),
        child: out,
      );
    }
    // The bloom is the screen behind, blurred, at up to twice its light.
    final g = day ? 0.0 : crt.glow.clamp(0.0, 1.0) * 2;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        out,
        if (g > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: BackdropFilter(
                  // The screen behind, blurred and dimmed by the glow, added
                  // over it as light: bright words bleed, the dark ground
                  // stays.
                  filter: ui.ImageFilter.compose(
                    outer: ColorFilter.matrix([
                      g, 0, 0, 0, 0, //
                      0, g, 0, 0, 0, //
                      0, 0, g, 0, 0, //
                      0, 0, 0, 1, 0, //
                    ]),
                    inner: ui.ImageFilter.blur(
                      sigmaX: crt.glowRadius,
                      sigmaY: crt.glowRadius,
                    ),
                  ),
                  blendMode: BlendMode.screen,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        if (crt.scanlines > 0 || crt.vignette > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CrtPainter(
                  day ? crt.copyWith(scanlines: crt.scanlines / 2) : crt,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<TermCrt>('crt', crt, defaultValue: null),
    );
  }
}

class _CrtPainter extends CustomPainter {
  const _CrtPainter(this.crt);

  final TermCrt crt;

  @override
  void paint(Canvas canvas, Size size) {
    final s = crt.scanlines.clamp(0.0, 1.0);
    if (s > 0 && crt.scanlinePitch > 0) {
      final line = Paint()..color = Color.fromRGBO(0, 0, 0, s);
      final h = crt.scanlinePitch / 3;
      for (
        var y = crt.scanlinePitch - h;
        y < size.height;
        y += crt.scanlinePitch
      ) {
        canvas.drawRect(Rect.fromLTWH(0, y, size.width, h), line);
      }
    }
    final v = crt.vignette.clamp(0.0, 1.0);
    if (v > 0) {
      final rect = Offset.zero & size;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            radius: 0.75,
            colors: [
              const Color(0x00000000),
              const Color(0x00000000),
              Color.fromRGBO(0, 0, 0, v),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_CrtPainter old) => old.crt != crt;
}
