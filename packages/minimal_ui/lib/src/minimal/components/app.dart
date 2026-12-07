import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../helpers/bundled.dart' show minimalWidgetsLocalizationsDelegate;
import '../knobs.dart' show MinimalDensity;
import '../theme.dart';
import 'host.dart';
import 'pages.dart';
import 'routes.dart' show minimalPageTransitions;

/// A Minimal app, as `CupertinoApp` is Cupertino's: a [WidgetsApp] with
/// Minimal mounted over its navigator, so an app depends on Minimal alone.
///
/// It mounts a [MinimalHost] (the theme in light and dark mode, the background,
/// the toasts, the status bar's colour) above the app's navigator or router,
/// and through it Minimal's scroll behaviour, its body style for text that
/// sets none, and the text the platform's own parts say (a text field's
/// copy and paste menu) wherever the app gives none. A page the navigator
/// pushes for [routes], [onGenerateRoute] or [Navigator.push] changes with
/// Minimal's push ([minimalPageTransitions]), and a [Hero] flies between
/// pages. ui_core's words for Minimal's parts come in the language in force
/// ([RawWidgetsLocalizations], 30 languages).
///
/// [MinimalApp.router] takes a [Router]'s config (a go_router) for the
/// navigator. An app on `MaterialApp`, `CupertinoApp` or `WidgetsApp`
/// mounts Minimal in its `builder:` with a [MinimalHost] instead.
///
/// ```dart
/// const MinimalApp(title: 'Shelf', home: ShelfPage())
/// ```
class MinimalApp extends StatefulWidget {
  /// An app whose pages a [Navigator] holds: [home], [routes] and the
  /// route factories.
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

  /// An app whose pages a [Router] holds: [routerConfig] (a go_router), or
  /// [routerDelegate] with its parser and provider.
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

  /// The key of the app's navigator, to push from outside the tree.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The app's first page, at `/`.
  final Widget? home;

  /// The app's named pages, each pushed with Minimal's page change.
  final Map<String, WidgetBuilder>? routes;

  /// The first route the navigator shows.
  final String? initialRoute;

  /// Builds a route [routes] does not name.
  final RouteFactory? onGenerateRoute;

  /// Builds the first routes from [initialRoute].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds the route for a name nothing else built.
  final RouteFactory? onUnknownRoute;

  /// Observers of the app's navigator.
  final List<NavigatorObserver>? navigatorObservers;

  /// Where the router reads the route from (the browser's address).
  final RouteInformationProvider? routeInformationProvider;

  /// Turns route information into the app's state.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the app's navigator from its state.
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the system back button to the router.
  final BackButtonDispatcher? backButtonDispatcher;

  /// The router's four parts in one (a go_router's).
  final RouterConfig<Object>? routerConfig;

  /// What stands between Minimal and the app's navigator or router (a
  /// bloc's provider, a banner): it is built under the theme, so it reads
  /// Minimal.
  final TransitionBuilder? builder;

  /// The app's one-line name for the task switcher; [onGenerateTitle] gives
  /// it in the reader's language.
  final String? title;

  /// The title in the language in force, built under the localizations.
  final GenerateAppTitle? onGenerateTitle;

  /// What happens when a navigator under the app says whether it can pop,
  /// as `WidgetsApp.onNavigationNotification`.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The app's colour in the task switcher; null is the day theme's accent.
  final Color? color;

  /// The theme in light mode; null is Minimal's own, [MinimalThemeData.standard]
  /// (an app's own colours: [MinimalThemeData.from]).
  final MinimalThemeData? light;

  /// The theme in dark mode; null is Minimal's own, [MinimalThemeData.standard].
  final MinimalThemeData? dark;

  /// Pins the appearance; null follows the platform's light or dark.
  final Brightness? brightness;

  /// The density of both appearances, at every window width; null keeps
  /// each theme's own (standard on a phone, compact on a desktop).
  final MinimalDensity? density;

  /// What the app changes in both appearances' themes: its own corners, its
  /// type ([MinimalHost.customize]).
  final MinimalThemeData Function(MinimalThemeData theme)? customize;

  /// The language the app is in; null follows the device, as resolved
  /// against [supportedLocales].
  final Locale? locale;

  /// The app's own words and the languages it adds (Flutter's own,
  /// `GlobalMaterialLocalizations.delegates`, for the text menu's words in
  /// them). ui_core's words for Minimal's parts come after them.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Picks the language from the device's list, as
  /// `WidgetsApp.localeListResolutionCallback`.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the language from the device's first, as
  /// `WidgetsApp.localeResolutionCallback`.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app is in, the first the fallback.
  final Iterable<Locale> supportedLocales;

  /// Shows Flutter's performance overlay.
  final bool showPerformanceOverlay;

  /// Shows what a screen reader reads, over the app.
  final bool showSemanticsDebugger;

  /// Shows the DEBUG banner in a debug build.
  final bool debugShowCheckedModeBanner;

  /// The app's key presses over the defaults, as `WidgetsApp.shortcuts`.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions over the defaults, as `WidgetsApp.actions`.
  final Map<Type, Action<Intent>>? actions;

  /// The id of the app's restoration scope; null restores nothing.
  final String? restorationScopeId;

  /// How the app's scroll views scroll and show their bars; null is
  /// Minimal's ([MinimalScrollBehavior]).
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
  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's words first, so its own translations win; then ui_core's for
  // Minimal's parts, and Flutter's widgets words, so a right-to-left locale
  // reads right to left. The platform's own words (Material's and
  // Cupertino's, for a text field's menu) the host gives where the app gives
  // none.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    minimalWidgetsLocalizationsDelegate,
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
      customize: widget.customize,
      child: app,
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
