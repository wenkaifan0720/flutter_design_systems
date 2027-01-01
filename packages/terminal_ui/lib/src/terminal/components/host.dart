import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../crt.dart';
import '../device.dart';
import '../localizations.dart';
import '../theme.dart';
import 'feedback.dart';
import 'page_ground.dart';
import 'route.dart';

/// The theme for a light or a dark app.
TermThemeData _themeOf(
  Brightness wanted, {
  TermThemeData? theme,
  TermThemeData? darkTheme,
  RawNamedPalette? palette,
  TermDevice? device,
}) {
  final chosen = palette ?? TermThemeData.defaultPalette;
  final data = wanted == Brightness.dark
      ? darkTheme ?? TermThemeData.fromPalette(chosen, Brightness.dark)
      : theme ?? TermThemeData.fromPalette(chosen, Brightness.light);
  return device == null ? data : data.copyWith(device: device);
}

/// Gives an app Terminal's theme, its background and its toasts, for an app without [TermApp].
///
/// Put it once into the `builder` of a `MaterialApp`, a `CupertinoApp` or a [WidgetsApp], so that all pages, dialogs
/// and menus have it. In light mode it takes [theme], in dark mode [darkTheme]; one you don't give is made from
/// [palette].
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => TermHost(brightness: appearance, child: child!),
///   home: const HomePage(),
/// )
/// ```
class TermHost extends StatelessWidget {
  /// Gives [child] Terminal's theme.
  const TermHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.device,
    super.key,
  });

  /// The light theme; null makes it from [palette].
  final TermThemeData? theme;

  /// The dark theme; null makes it from [palette].
  final TermThemeData? darkTheme;

  /// The palette of the themes you don't give; null takes [TermThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `TermDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [TermTheme] around it.
  final TermDevice? device;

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
      ..add(EnumProperty<TermDevice>('device', device, defaultValue: null))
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
      device: device,
    );
    return AnimatedTermTheme(
      data: data,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: data.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: TermCrtScreen(
          // Toasts stand over the app, above its navigator.
          child: TermPageGround(child: TermToaster(child: child)),
        ),
      ),
    );
  }
}

/// An app in Terminal's design, in place of a `MaterialApp`.
///
/// It brings the themes, the page transition, toasts, and the texts of Terminal and ui_core. Put no other app widget
/// around it. For an app with Material or Cupertino widgets, use a [TermHost]. An app with a router uses
/// [TermApp.router].
///
/// ```dart
/// TermApp(
///   title: 'slipway',
///   home: const HomePage(),
/// )
/// ```
class TermApp extends StatefulWidget {
  /// An app with a [Navigator]: [home], [routes] and [onGenerateRoute] are its pages.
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
    this.device,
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

  /// An app with a router, such as go_router: [routerConfig], or [routerDelegate] with its parser and provider.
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
    this.device,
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

  /// The key of the app's navigator.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The pages by name.
  final Map<String, WidgetBuilder>? routes;

  /// The name of the first page to show.
  final String? initialRoute;

  /// Builds a route that isn't in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds the first routes from [initialRoute].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds the route for a name that nothing else knows.
  final RouteFactory? onUnknownRoute;

  /// As `WidgetsApp.onNavigationNotification`.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// What is told about every change of page.
  final List<NavigatorObserver>? navigatorObservers;

  /// Builds what goes around all pages, such as a provider; it can read the theme.
  final TransitionBuilder? builder;

  /// The name of the app for the task switcher and the browser's tab.
  final String? title;

  /// The name of the app in its language, in place of [title].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the task switcher; null takes the theme's accent colour.
  final Color? color;

  /// The light theme; null makes it from [palette].
  final TermThemeData? theme;

  /// The dark theme; null makes it from [palette].
  final TermThemeData? darkTheme;

  /// The palette of the themes you don't give; null takes Terminal's own.
  final RawNamedPalette? palette;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `TermDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [TermTheme] around it.
  final TermDevice? device;

  /// The language; null follows the device.
  final Locale? locale;

  /// The texts of the app and of other packages. Those of Terminal and ui_core are added to them.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// As `WidgetsApp.localeListResolutionCallback`.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// As `WidgetsApp.localeResolutionCallback`.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app; the first is used when the device's isn't among them.
  final Iterable<Locale> supportedLocales;

  /// Whether to show Flutter's performance overlay.
  final bool showPerformanceOverlay;

  /// Whether to show what a screen reader reads.
  final bool showSemanticsDebugger;

  /// Whether to show the banner of a debug build.
  final bool debugShowCheckedModeBanner;

  /// As `WidgetsApp.shortcuts`.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// As `WidgetsApp.actions`.
  final Map<Type, Action<Intent>>? actions;

  /// The id under which the state of the app is restored; null restores nothing.
  final String? restorationScopeId;

  /// How the app scrolls; null takes Terminal's behaviour, with its own scroll bar on a desktop.
  final ScrollBehavior? scrollBehavior;

  /// Where the router reads the address from.
  final RouteInformationProvider? routeInformationProvider;

  /// Turns an address into the state of the app.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages from the state of the app.
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the system's back button to the router.
  final BackButtonDispatcher? backButtonDispatcher;

  /// A router in one object, as go_router gives it.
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
      ..add(EnumProperty<TermDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null));
  }
}

class _TermAppState extends State<TermApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

  final HeroController _heroController = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  // The app's own first, then Terminal's and ui_core's (the copy and paste
  // menu's words among them, and Flutter's widgets words in each language's
  // direction).
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    TermLocalizations.delegate,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return TermHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      device: widget.device,
      child: FocusTraversalGroup(
        policy: _order,
        child: builder == null
            ? child ?? const SizedBox.shrink()
            : Builder(builder: (context) => builder(context, child)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeOf(
      widget.brightness ?? MediaQuery.platformBrightnessOf(context),
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      device: widget.device,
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

/// The effects of an old screen over one widget. For the whole app, set [TermThemeData.crt].
///
/// ```dart
/// TermCrtScreen(crt: TermCrt.amber, child: TermPane(title: Text('log'), child: Text('ok')))
/// ```
class TermCrtScreen extends StatelessWidget {
  /// Shows [child] with the effects [crt].
  const TermCrtScreen({super.key, this.crt, required this.child});

  /// The effects; null takes [TermThemeData.crt] of the theme.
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
