import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawPageRouteTimes,
        RawReadingOrderTraversalPolicy,
        RawWidgetsLocalizations;

import '../density.dart';
import '../device.dart';
import '../page_motion.dart';
import '../theme.dart';
import 'host.dart';
import 'route_motion.dart';

/// A whole Ledger app: the theme, the pages, toasts and the texts of the
/// components in 30 languages.
///
/// [LedgerApp.router] is for an app with a router. In an app that has a
/// `MaterialApp`, `CupertinoApp` or `WidgetsApp`, put a [LedgerHost] into its
/// `builder` instead.
///
/// ```dart
/// const LedgerApp(currency: 'EUR', title: 'Quill', home: HomePage())
/// ```
class LedgerApp extends StatefulWidget {
  /// An app with a [Navigator]: [home], [routes] and the functions that build
  /// routes.
  const LedgerApp({
    required this.currency,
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
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.density,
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

  /// An app with a router, such as go_router: [routerConfig], or
  /// [routerDelegate] with its parser and provider.
  ///
  /// ```dart
  /// LedgerApp.router(currency: 'EUR', title: 'Quill', routerConfig: router)
  /// ```
  const LedgerApp.router({
    required this.currency,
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
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.density,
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
  }) : assert(
         routerDelegate != null || routerConfig != null,
         'LedgerApp.router takes a routerConfig or a routerDelegate.',
       ),
       navigatorKey = null,
       home = null,
       routes = null,
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = null;

  /// The currency of every amount, as an ISO 4217 code such as 'EUR'.
  final String currency;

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

  /// What is told about every change of page.
  final List<NavigatorObserver>? navigatorObservers;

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

  /// Builds what goes around all pages, such as a provider; it can read the
  /// theme.
  final TransitionBuilder? builder;

  /// The name of the app for the task switcher and the browser's tab.
  /// [onGenerateTitle] gives it in the app's language.
  final String? title;

  /// The name of the app in its language, in place of [title].
  final GenerateAppTitle? onGenerateTitle;

  /// As `WidgetsApp.onNavigationNotification`.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The app's colour in the task switcher; null takes the light theme's accent
  /// colour.
  final Color? color;

  /// The light theme; null takes [LedgerThemeData.light].
  final LedgerThemeData? theme;

  /// The dark theme; null takes [LedgerThemeData.dark].
  final LedgerThemeData? darkTheme;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The platform the app behaves like; null takes the device's.
  final TargetPlatform? platform;

  /// How high buttons, fields and rows are, in both themes; null takes each
  /// theme's own.
  final LedgerDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `LedgerDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [LedgerTheme] around it.
  final LedgerDevice? device;

  /// The language; null follows the device.
  final Locale? locale;

  /// The texts of the app and of other packages. Those of ui_core are added to
  /// them.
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

  /// How the app scrolls; null takes [LedgerScrollBehavior].
  final ScrollBehavior? scrollBehavior;

  @override
  State<LedgerApp> createState() => _LedgerAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('currency', currency))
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
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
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

class _LedgerAppState extends State<LedgerApp> {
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
  // Ledger's parts, and Flutter's widgets words with the reading direction,
  // so a right-to-left locale reads right to left. ui_core's word the copy
  // and paste menu.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  // Ledger over the app's navigator: the app's own builder under the host,
  // so what it builds reads Ledger, and its scroll behaviour inside
  // Ledger's.
  Widget _mount(BuildContext context, Widget? navigator) {
    Widget app = navigator ?? const SizedBox.shrink();
    if (widget.scrollBehavior case final behavior?) {
      app = ScrollConfiguration(behavior: behavior, child: app);
    }
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return LedgerHost(
      currency: widget.currency,
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      platform: widget.platform,
      density: widget.density,
      device: widget.device,
      child: FocusTraversalGroup(policy: _order, child: app),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ?? (widget.theme ?? LedgerThemeData.light()).accent;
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
              // A route plays the page motion the host's theme installs:
              // Ledger's on every platform, with iOS's edge swipe back.
              pageRouteBuilder: <T>(
                RouteSettings settings,
                WidgetBuilder builder,
              ) => LedgerPageRoute<T>(settings: settings, builder: builder),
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

/// A route with Ledger's page transition ([ledgerPageTransitions]), for
/// [Navigator.push].
///
/// ```dart
/// Navigator.of(context).push(LedgerPageRoute<void>(builder: (context) => const AccountPage()))
/// ```
class LedgerPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, LedgerRouteMotion<T> {
  /// A route to the page that [builder] builds.
  LedgerPageRoute({
    required this.builder,
    super.settings,
    super.requestFocus,
    this.maintainState = true,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.barrierDismissible,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Widget buildContent(BuildContext context) => ColoredBox(
    color: context.ledgerTheme.background,
    child: builder(context),
  );

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}
