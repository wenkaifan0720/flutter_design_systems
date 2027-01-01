import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawReadingOrderTraversalPolicy, RawWidgetsLocalizations;

import '../device.dart';
import '../knobs.dart' show MinimalDensity;
import '../theme.dart';
import 'host.dart';
import 'pages.dart';
import 'routes.dart' show minimalPageTransitions;

/// An app with Minimal, as `CupertinoApp` is one with Cupertino. It sets up the
/// theme, the pages, which open with [minimalPageTransitions], and the toasts.
///
/// An app that keeps its `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts a
/// [MinimalHost] in its `builder:` instead.
///
/// ```dart
/// const MinimalApp(title: 'Shelf', home: ShelfPage())
/// ```
class MinimalApp extends StatefulWidget {
  /// An app with a [Navigator], for [home], [routes] and [onGenerateRoute].
  const MinimalApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.navigatorObservers = const <NavigatorObserver>[],
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.onNavigationNotification,
    this.color,
    this.light,
    this.dark,
    this.brightness,
    this.density,
    this.device,
    this.customize,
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

  /// An app with a [Router], such as go_router. Give it a [routerConfig] or a
  /// [routerDelegate].
  ///
  /// ```dart
  /// MinimalApp.router(title: 'Shelf', routerConfig: router)
  /// ```
  const MinimalApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.onNavigationNotification,
    this.color,
    this.light,
    this.dark,
    this.brightness,
    this.density,
    this.device,
    this.customize,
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
  }) : assert(
         routerDelegate != null || routerConfig != null,
         'MinimalApp.router takes a routerConfig or a routerDelegate.',
       ),
       navigatorKey = null,
       home = null,
       routes = null,
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = null;

  /// The key of the navigator, to open a page from anywhere.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The pages by their names.
  final Map<String, WidgetBuilder>? routes;

  /// The name of the route it starts with.
  final String? initialRoute;

  /// Builds a route that isn't in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds the first routes from [initialRoute].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds a route for a name that nothing else knows.
  final RouteFactory? onUnknownRoute;

  /// Observers of the navigator.
  final List<NavigatorObserver>? navigatorObservers;

  /// Gives the router the address, such as the browser's.
  final RouteInformationProvider? routeInformationProvider;

  /// Turns an address into your app's state.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages from your app's state.
  final RouterDelegate<Object>? routerDelegate;

  /// Passes the system's back button to the router.
  final BackButtonDispatcher? backButtonDispatcher;

  /// The whole router in one, as go_router gives it.
  final RouterConfig<Object>? routerConfig;

  /// Wraps all pages, below the theme: for a provider or a banner.
  final TransitionBuilder? builder;

  /// The app's name in the list of open apps.
  final String? title;

  /// The app's name in the reader's language.
  final GenerateAppTitle? onGenerateTitle;

  /// Called when it changes whether a navigator can go back, as
  /// `WidgetsApp.onNavigationNotification`.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The app's colour in the list of open apps; the light theme's accent colour
  /// when null.
  final Color? color;

  /// The theme in light mode; [MinimalThemeData.standard] when null.
  /// [MinimalThemeData.from] makes one from your own colours.
  final MinimalThemeData? light;

  /// The theme in dark mode; [MinimalThemeData.standard] when null.
  final MinimalThemeData? dark;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The density in both modes; null keeps each theme's own.
  final MinimalDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `MinimalDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [MinimalTheme] around it.
  final MinimalDevice? device;

  /// Changes both themes: your own corners or typefaces, as
  /// [MinimalHost.customize].
  final MinimalThemeData Function(MinimalThemeData theme)? customize;

  /// The language; null follows the device.
  final Locale? locale;

  /// Your app's own texts. Those of Minimal's components and Flutter's widgets
  /// are already there; for Material or Cupertino widgets, add their delegates.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Chooses the language from the device's list, as
  /// `WidgetsApp.localeListResolutionCallback`.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the language from the device's first one, as
  /// `WidgetsApp.localeResolutionCallback`.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app. The first is used when none fits.
  final Iterable<Locale> supportedLocales;

  /// Whether to show Flutter's performance overlay.
  final bool showPerformanceOverlay;

  /// Whether to show what a screen reader reads.
  final bool showSemanticsDebugger;

  /// Whether a debug build shows the DEBUG banner.
  final bool debugShowCheckedModeBanner;

  /// The keyboard shortcuts, in place of `WidgetsApp.defaultShortcuts`; null
  /// keeps those.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The actions, in place of `WidgetsApp.defaultActions`; null keeps those.
  final Map<Type, Action<Intent>>? actions;

  /// The id for restoring the app's state; null restores nothing.
  final String? restorationScopeId;

  /// How scroll views behave; [MinimalScrollBehavior] when null.
  final ScrollBehavior? scrollBehavior;

  @override
  State<MinimalApp> createState() => _MinimalAppState();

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
        DiagnosticsProperty<List<NavigatorObserver>>(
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
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        ObjectFlagProperty<GenerateAppTitle>.has(
          'onGenerateTitle',
          onGenerateTitle,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalThemeData>(
          'light',
          light,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalThemeData>('dark', dark, defaultValue: null),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<MinimalDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<
          MinimalThemeData Function(MinimalThemeData theme)
        >.has('customize', customize),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null))
      ..add(
        DiagnosticsProperty<Iterable<LocalizationsDelegate<dynamic>>>(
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
      ..add(
        IterableProperty<Locale>(
          'supportedLocales',
          supportedLocales,
          defaultValue: const <Locale>[Locale('en', 'US')],
        ),
      )
      ..add(
        FlagProperty(
          'showPerformanceOverlay',
          value: showPerformanceOverlay,
          ifTrue: 'showPerformanceOverlay',
        ),
      )
      ..add(
        FlagProperty(
          'showSemanticsDebugger',
          value: showSemanticsDebugger,
          ifTrue: 'showSemanticsDebugger',
        ),
      )
      ..add(
        FlagProperty(
          'debugShowCheckedModeBanner',
          value: debugShowCheckedModeBanner,
          ifFalse: 'no banner',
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

class _MinimalAppState extends State<MinimalApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's words first, so its own translations win; then ui_core's for
  // Minimal's parts and Flutter's widgets words in ui_core's languages, so a
  // right-to-left locale reads right to left.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  // Minimal over the app's navigator: the app's own builder under the theme,
  // so what it builds reads Minimal, and its scroll behaviour inside
  // Minimal's.
  Widget _mount(BuildContext context, Widget? navigator) {
    Widget app = navigator ?? const SizedBox.shrink();
    if (widget.scrollBehavior case final behavior?) {
      app = ScrollConfiguration(behavior: behavior, child: app);
    }
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return MinimalHost(
      light: widget.light,
      dark: widget.dark,
      brightness: widget.brightness,
      density: widget.density,
      device: widget.device,
      customize: widget.customize,
      child: FocusTraversalGroup(policy: _order, child: app),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ?? (widget.light ?? MinimalThemeData.standard()).primary;
    return HeroControllerScope(
      controller: _heroes,
      child: _usesRouter
          ? WidgetsApp.router(
              key: GlobalObjectKey(this),
              routeInformationProvider: widget.routeInformationProvider,
              routeInformationParser: widget.routeInformationParser,
              routerDelegate: widget.routerDelegate,
              routerConfig: widget.routerConfig,
              backButtonDispatcher: widget.backButtonDispatcher,
              onNavigationNotification: widget.onNavigationNotification,
              builder: _mount,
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
              // A route plays the page change the host's theme installs:
              // Minimal's push on every platform, with iOS's swipe back.
              pageRouteBuilder: <T>(
                RouteSettings settings,
                WidgetBuilder builder,
              ) => MinimalPageRoute<T>(settings: settings, builder: builder),
              home: widget.home,
              routes: widget.routes!,
              initialRoute: widget.initialRoute,
              onGenerateRoute: widget.onGenerateRoute,
              onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
              onUnknownRoute: widget.onUnknownRoute,
              onNavigationNotification: widget.onNavigationNotification,
              builder: _mount,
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
            ),
    );
  }
}
