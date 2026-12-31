/// The app widget, and Art Deco for an app that needs another one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// Art Deco for an app that needs another app widget: its theme, its background
/// and its toasts.
///
/// Put one around all pages, in the `builder:` of that widget. [LacquerApp] has
/// it already.
///
/// ```dart
/// MaterialApp(builder: (context, child) => LacquerHost(child: child!))
/// ```
class LacquerHost extends StatelessWidget {
  /// Sets up Art Deco for [child].
  const LacquerHost({
    super.key,
    required this.child,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.ornament = LacquerOrnament.full,
  });

  /// The app.
  final Widget child;

  /// The colours for a theme that is null; [LacquerThemeData.defaultPalette]
  /// when null.
  final RawNamedPalette? palette;

  /// The light theme; null makes it from [palette].
  final LacquerThemeData? theme;

  /// The dark theme; null makes it from [palette].
  final LacquerThemeData? darkTheme;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// The decoration of a theme that is made from [palette]. A [theme] or
  /// [darkTheme] of your own has its own.
  final LacquerOrnament ornament;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        LacquerThemeData.fromPalette(
          palette ?? LacquerThemeData.defaultPalette,
          wanted,
          ornament: ornament,
        );
    return RawGradientHost(
      child: AnimatedLacquerTheme(
        data: data,
        // The look's ground under every page, so a page that paints none (a
        // bare Text under a MaterialApp) reads on it, not on the window's
        // black.
        child: Builder(
          builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(LacquerTheme.of(context).colors.background),
            child: ColoredBox(
              color: LacquerTheme.of(context).colors.background,
              child: LacquerToaster(child: child),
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
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerOrnament>(
          'ornament',
          ornament,
          defaultValue: LacquerOrnament.full,
        ),
      );
  }
}

// The phone's status bar over [ground]: light signs over a dark page, dark
// ones over a light page.
SystemUiOverlayStyle _statusBarOver(Color ground) {
  final light = ground.computeLuminance() > .18;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: light ? Brightness.light : Brightness.dark,
    statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  );
}

/// An app in Art Deco: a [WidgetsApp] with the theme, toasts and page
/// transitions.
///
/// [theme] and [darkTheme] are Art Deco's own when null. The device chooses one
/// of them unless [brightness] is set.
///
/// For more languages, set [supportedLocales] to
/// `RawWidgetsLocalizations.supportedLocales`. An app that also uses Material
/// or Cupertino widgets adds their delegates to [localizationsDelegates]. In a
/// test, load the fonts first with [lacquerLoadFonts].
///
/// ```dart
/// LacquerApp(title: 'Shelf', home: const Text('Shelf'))
/// ```
class LacquerApp extends StatefulWidget {
  /// An app with a [Navigator]: [home], [routes] and [onGenerateRoute] are its
  /// pages.
  const LacquerApp({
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
    this.ornament = LacquerOrnament.full,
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

  /// An app with a router, such as go_router: [routerConfig], or
  /// [routerDelegate] with its parser and provider.
  const LacquerApp.router({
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
    this.ornament = LacquerOrnament.full,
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

  /// The pages by their name.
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

  /// Builds something around every page, inside the theme.
  final TransitionBuilder? builder;

  /// The name of the app for the task switcher and the browser's tab.
  final String? title;

  /// The name of the app in its language, in place of [title].
  final GenerateAppTitle? onGenerateTitle;

  /// The colour of the app in the task switcher; [LacquerColors.lacquer] when
  /// null.
  final Color? color;

  /// The light theme; null makes it from [palette].
  final LacquerThemeData? theme;

  /// The dark theme; null makes it from [palette].
  final LacquerThemeData? darkTheme;

  /// The colours for a theme that is null; [LacquerThemeData.defaultPalette]
  /// when null.
  final RawNamedPalette? palette;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// The decoration of a theme that is made from [palette].
  final LacquerOrnament ornament;

  /// The language; null follows the device.
  final Locale? locale;

  /// The app's own translations, used before those of ui_core.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// As `WidgetsApp.localeListResolutionCallback`.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// As `WidgetsApp.localeResolutionCallback`.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app; the first is used when the device's isn't among
  /// them.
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

  /// The id under which the state of the app is restored; null restores
  /// nothing.
  final String? restorationScopeId;

  /// How the scroll views in the app scroll; null uses Art Deco's own
  /// behaviour.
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
  State<LacquerApp> createState() => _LacquerAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerThemeData>(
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

class _LacquerAppState extends State<LacquerApp> {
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

  // The app's own first, then ui_core's (the copy and paste menu's words
  // among them) and Flutter's widgets words, each language's direction
  // among them.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return LacquerHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      ornament: widget.ornament,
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
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? widget.darkTheme : widget.theme) ??
        LacquerThemeData.fromPalette(
          widget.palette ?? LacquerThemeData.defaultPalette,
          wanted,
          ornament: widget.ornament,
        );
    final color = widget.color ?? data.colors.lacquer;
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
            textStyle: data.textTheme.body,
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
            ) => LacquerPageRoute<T>(settings: settings, builder: builder),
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
            textStyle: data.textTheme.body,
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
      behavior: widget.scrollBehavior ?? const _LacquerScrollBehavior(),
      child: HeroControllerScope(controller: _heroController, child: app),
    );
  }
}

// A list's end stretches on Android, as Material's does; nothing glows. On a
// desktop a scroll view takes Lacquer's bar: a brass thumb with eased ends,
// the thumb of a [LacquerScrollArea] without its strung track.
class _LacquerScrollBehavior extends ScrollBehavior {
  const _LacquerScrollBehavior();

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
        final c = LacquerTheme.of(context).colors;
        return RawScrollbar(
          controller: controller,
          thumbColor: c.metal.withValues(alpha: 0.6),
          thickness: 6,
          radius: const Radius.circular(3),
          minThumbLength: 24,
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
