/// Expressive's app: [ExpressiveApp], a [WidgetsApp] with the look
/// installed, as `CupertinoApp` is Cupertino's.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, GlobalMaterialLocalizations;
import 'package:flutter/widgets.dart';

import 'components/host.dart';
import 'components/page.dart';
import 'strings.dart';
import 'theme.dart';
import 'parts/scroll_behavior.dart';

/// An Expressive app: a [WidgetsApp] with Material 3 Expressive installed,
/// as `CupertinoApp` is Cupertino's. One import draws an app.
///
/// It mounts an [ExpressiveHost] over its navigator (the theme in light and dark
/// mode, the background, the snackbars), pushes its [routes] and named routes
/// on an [ExpressivePageRoute] (fade-forwards, and the slide with the edge
/// swipe on iOS), scrolls as Material does (the stretch on Android, the bar
/// on a desktop), and gives every part its strings: ui_core's
/// [RawWidgetsLocalizations], [ExpressiveLocalizations], and the pickers'
/// and text fields' strings in each of Material's languages. An app adds its
/// own strings through [localizationsDelegates], and its languages through
/// [supportedLocales] (`RawWidgetsLocalizations.supportedLocales` holds
/// ui_core's 30).
///
/// [theme] and [darkTheme] are the themes in light and dark mode (Baseline's
/// when null; an app's own from [ExpressiveThemeData.from]); the platform's
/// appearance picks one unless [brightness] pins it.
///
/// ```dart
/// runApp(
///   const ExpressiveApp(
///     home: ExpressiveScaffold(
///       topBar: ExpressiveAppBar(title: Text('Books')),
///       body: ExpressiveListTile(title: Text('Stoner')),
///     ),
///   ),
/// );
/// ```
///
/// A `WidgetsApp` (or a `MaterialApp`) takes Expressive as well: put an
/// [ExpressiveHost] in its `builder:`.
class ExpressiveApp extends StatefulWidget {
  /// An Expressive app on a [Navigator]: [home], [routes] and the route
  /// callbacks are [WidgetsApp]'s.
  const ExpressiveApp({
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
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.brightness,
    this.platform,
    this.density,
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

  /// An Expressive app on a [Router] ([routerConfig], or [routerDelegate]
  /// with its parser and provider), as `WidgetsApp.router` is. A page the
  /// router builds is an [ExpressivePage].
  const ExpressiveApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.onNavigationNotification,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.brightness,
    this.platform,
    this.density,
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
       navigatorKey = null,
       home = null,
       routes = null,
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = null;

  /// The navigator's key, as [WidgetsApp.navigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page, as [WidgetsApp.home].
  final Widget? home;

  /// The named pages, as [WidgetsApp.routes]: each pushed on an
  /// [ExpressivePageRoute].
  final Map<String, WidgetBuilder>? routes;

  /// The first route's name, as [WidgetsApp.initialRoute].
  final String? initialRoute;

  /// Builds a route [routes] does not name, as [WidgetsApp.onGenerateRoute].
  final RouteFactory? onGenerateRoute;

  /// The first routes, as [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds a route for a name nothing else built, as
  /// [WidgetsApp.onUnknownRoute].
  final RouteFactory? onUnknownRoute;

  /// Hears the navigator's notifications, as
  /// [WidgetsApp.onNavigationNotification].
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The navigator's observers, as [WidgetsApp.navigatorObservers].
  final List<NavigatorObserver>? navigatorObservers;

  /// Provides route information to the router, as
  /// [WidgetsApp.routeInformationProvider].
  final RouteInformationProvider? routeInformationProvider;

  /// Reads the route, as [WidgetsApp.routeInformationParser].
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages, as [WidgetsApp.routerDelegate].
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the system's back button to the router, as
  /// [WidgetsApp.backButtonDispatcher].
  final BackButtonDispatcher? backButtonDispatcher;

  /// The router's whole configuration, as [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// Wraps the navigator (a scope over the whole app, a state provider, a
  /// banner), as [WidgetsApp.builder]: built under the [ExpressiveHost], so
  /// it reads the theme.
  final TransitionBuilder? builder;

  /// The app's name to the platform, as [WidgetsApp.title].
  final String title;

  /// Builds [title] in the app's language, as [WidgetsApp.onGenerateTitle].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour to the platform (its task switcher); null is the light
  /// theme's primary.
  final Color? color;

  /// The theme in light mode; null is Baseline's.
  final ExpressiveThemeData? theme;

  /// The theme in dark mode; null is Baseline's. An app's own colour gives both:
  /// [ExpressiveThemeData.from] with each brightness.
  final ExpressiveThemeData? darkTheme;

  /// The theme in light mode while the platform asks for high contrast, as
  /// [ExpressiveHost.highContrastTheme].
  final ExpressiveThemeData? highContrastTheme;

  /// The theme in dark mode while the platform asks for high contrast, as
  /// [ExpressiveHost.highContrastDarkTheme].
  final ExpressiveThemeData? highContrastDarkTheme;

  /// Pins the appearance; null follows the platform's.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows, as
  /// [ExpressiveHost.platform]; null follows the device's.
  final TargetPlatform? platform;

  /// How tight the controls stand, as [ExpressiveHost.density].
  final ExpressiveDensity? density;

  /// The app's language, as [WidgetsApp.locale]; null follows the device.
  final Locale? locale;

  /// The app's own strings, before the ones the app adds itself (ui_core's,
  /// Expressive's and Material's), as [WidgetsApp.localizationsDelegates].
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Picks the language from the device's list, as
  /// [WidgetsApp.localeListResolutionCallback].
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the language, as [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app speaks, as [WidgetsApp.supportedLocales].
  final Iterable<Locale> supportedLocales;

  /// Shows the performance overlay, as [WidgetsApp.showPerformanceOverlay].
  final bool showPerformanceOverlay;

  /// Shows the semantics tree, as [WidgetsApp.showSemanticsDebugger].
  final bool showSemanticsDebugger;

  /// Shows the debug banner in a debug build, as
  /// [WidgetsApp.debugShowCheckedModeBanner].
  final bool debugShowCheckedModeBanner;

  /// The app's key bindings, as [WidgetsApp.shortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions, as [WidgetsApp.actions].
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope's id, as [WidgetsApp.restorationScopeId].
  final String? restorationScopeId;

  /// How the app's scroll views scroll (their physics, the devices that
  /// drag them, their bar and overscroll); null scrolls as Material does, in
  /// the theme's colours.
  final ScrollBehavior? scrollBehavior;

  @override
  State<ExpressiveApp> createState() => _ExpressiveAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<GlobalKey<NavigatorState>>(
          'navigatorKey',
          navigatorKey,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<String, WidgetBuilder>>(
          'routes',
          routes,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initialRoute', initialRoute, defaultValue: null))
      ..add(
        ObjectFlagProperty<RouteFactory>.has(
          'onGenerateRoute',
          onGenerateRoute,
        ),
      )
      ..add(
        ObjectFlagProperty<InitialRouteListFactory>.has(
          'onGenerateInitialRoutes',
          onGenerateInitialRoutes,
        ),
      )
      ..add(
        ObjectFlagProperty<RouteFactory>.has('onUnknownRoute', onUnknownRoute),
      )
      ..add(
        ObjectFlagProperty<
          NotificationListenerCallback<NavigationNotification>
        >.has('onNavigationNotification', onNavigationNotification),
      )
      ..add(
        IterableProperty<NavigatorObserver>(
          'navigatorObservers',
          navigatorObservers,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouteInformationProvider>(
          'routeInformationProvider',
          routeInformationProvider,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouteInformationParser<Object>>(
          'routeInformationParser',
          routeInformationParser,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouterDelegate<Object>>(
          'routerDelegate',
          routerDelegate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BackButtonDispatcher>(
          'backButtonDispatcher',
          backButtonDispatcher,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouterConfig<Object>>(
          'routerConfig',
          routerConfig,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<TransitionBuilder>.has('builder', builder))
      ..add(StringProperty('title', title, defaultValue: ''))
      ..add(
        ObjectFlagProperty<GenerateAppTitle>.has(
          'onGenerateTitle',
          onGenerateTitle,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData>(
          'highContrastTheme',
          highContrastTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData>(
          'highContrastDarkTheme',
          highContrastDarkTheme,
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
        DiagnosticsProperty<ExpressiveDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null))
      ..add(
        IterableProperty<LocalizationsDelegate<dynamic>>(
          'localizationsDelegates',
          localizationsDelegates,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<LocaleListResolutionCallback>.has(
          'localeListResolutionCallback',
          localeListResolutionCallback,
        ),
      )
      ..add(
        ObjectFlagProperty<LocaleResolutionCallback>.has(
          'localeResolutionCallback',
          localeResolutionCallback,
        ),
      )
      ..add(IterableProperty<Locale>('supportedLocales', supportedLocales))
      ..add(
        FlagProperty(
          'showPerformanceOverlay',
          value: showPerformanceOverlay,
          ifTrue: 'performance overlay',
        ),
      )
      ..add(
        FlagProperty(
          'showSemanticsDebugger',
          value: showSemanticsDebugger,
          ifTrue: 'semantics debugger',
        ),
      )
      ..add(
        FlagProperty(
          'debugShowCheckedModeBanner',
          value: debugShowCheckedModeBanner,
          ifFalse: 'no debug banner',
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ShortcutActivator, Intent>>(
          'shortcuts',
          shortcuts,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, Action<Intent>>>(
          'actions',
          actions,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'restorationScopeId',
          restorationScopeId,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollBehavior>(
          'scrollBehavior',
          scrollBehavior,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveAppState extends State<ExpressiveApp> {
  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's words first, so its own override the look's; then ui_core's,
  // Expressive's, and Material's in each of its languages (the pickers' and
  // the fields' words, and each language's reading direction), English
  // where Material has none.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    ExpressiveLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
    DefaultMaterialLocalizations.delegate,
  ];

  // Expressive over the app's navigator: the app's own builder under the
  // theme, so what it builds reads Expressive.
  Widget _host(BuildContext context, Widget? navigator) {
    Widget app = navigator ?? const SizedBox.shrink();
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return ExpressiveHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      highContrastTheme: widget.highContrastTheme,
      highContrastDarkTheme: widget.highContrastDarkTheme,
      brightness: widget.brightness,
      platform: widget.platform,
      density: widget.density,
      child: app,
    );
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ??
        (widget.theme ?? ExpressiveThemeData.baseline()).colors.primary;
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
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            localeResolutionCallback: widget.localeResolutionCallback,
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
            ) => ExpressivePageRoute<T>(settings: settings, builder: builder),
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
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            localeResolutionCallback: widget.localeResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
    return ScrollConfiguration(
      behavior: widget.scrollBehavior ?? const ExpressiveAppScrollBehavior(),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}
