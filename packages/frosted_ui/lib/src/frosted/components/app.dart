import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../theme.dart';
import 'host.dart';
import 'routes.dart';

/// A Frosted app: a [WidgetsApp] with Frosted installed, as `CupertinoApp`
/// is Cupertino's. One import draws an app, with no Material app around it.
///
/// It mounts a [FrostedHost] over its navigator (the theme in light and
/// dark mode, the background, the toasts, the tap targets, the text scale's cap),
/// pushes its [routes] and named routes on a [FrostedPageRoute] (Frosted's
/// page motion), draws Frosted's thin scroll bar on a desktop (the theme's
/// [FrostedScrollBehavior]), and gives every part its text: ui_core's
/// [RawWidgetsLocalizations], Frosted's own [FrostedLocalizations], and the
/// words a text field's copy and paste menu reads. An app adds its languages
/// through [localizationsDelegates] and [supportedLocales]
/// (`RawWidgetsLocalizations.supportedLocales` holds ui_core's 30).
///
/// [theme] and [darkTheme] are the themes in light and dark mode (Frosted's
/// own, Opal, when null; an app's own from [FrostedThemeData.from]); the
/// platform's appearance picks one unless [brightness] pins it.
///
/// ```dart
/// void main() => runApp(
///   const FrostedApp(
///     home: FrostedScaffold(
///       topBar: FrostedAppBar(title: Text('Books')),
///       body: FrostedListTile(title: Text('Middlemarch')),
///     ),
///   ),
/// );
/// ```
///
/// A `MaterialApp`, a `CupertinoApp` or a `WidgetsApp` takes Frosted as
/// well: put a [FrostedHost] in its `builder:`.
class FrostedApp extends StatefulWidget {
  /// A Frosted app on a [Navigator]: [home], [routes] and the route
  /// callbacks are [WidgetsApp]'s.
  const FrostedApp({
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

  /// A Frosted app on a [Router] ([routerConfig], or [routerDelegate] with
  /// its parser and provider), as `WidgetsApp.router` is.
  const FrostedApp.router({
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

  /// The named pages, as [WidgetsApp.routes]: each pushed on a
  /// [FrostedPageRoute].
  final Map<String, WidgetBuilder>? routes;

  /// The first route's name, as [WidgetsApp.initialRoute].
  final String? initialRoute;

  /// Builds a route [routes] does not name, as [WidgetsApp.onGenerateRoute].
  final RouteFactory? onGenerateRoute;

  /// The first routes, as [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// The route for a name nothing else builds, as
  /// [WidgetsApp.onUnknownRoute].
  final RouteFactory? onUnknownRoute;

  /// Hears the navigator's notifications, as
  /// [WidgetsApp.onNavigationNotification].
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The navigator's observers, as [WidgetsApp.navigatorObservers].
  final List<NavigatorObserver>? navigatorObservers;

  /// Where the router learns the route, as
  /// [WidgetsApp.routeInformationProvider].
  final RouteInformationProvider? routeInformationProvider;

  /// Reads the route, as [WidgetsApp.routeInformationParser].
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages, as [WidgetsApp.routerDelegate].
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the system's back to the router, as
  /// [WidgetsApp.backButtonDispatcher].
  final BackButtonDispatcher? backButtonDispatcher;

  /// The router's parts in one (a go_router's config), as
  /// [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// What stands between Frosted and the app's navigator or router (a
  /// provider, a banner), as [WidgetsApp.builder]: built under the
  /// [FrostedHost], so it reads the theme.
  final TransitionBuilder? builder;

  /// The app's name to the platform, as [WidgetsApp.title].
  final String title;

  /// Builds [title] in the app's language, as [WidgetsApp.onGenerateTitle].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour to the platform (its task switcher); null is the
  /// theme's brand colour.
  final Color? color;

  /// The theme in light mode; null is Frosted's own, Opal ([FrostedThemeData.opal]).
  final FrostedThemeData? theme;

  /// The theme in dark mode; null is [theme]'s night ([FrostedThemeData.darkTwin]),
  /// else Opal's.
  final FrostedThemeData? darkTheme;

  /// Pins the appearance; null follows the platform's.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows, as [FrostedHost.platform];
  /// null follows the ambient one.
  final TargetPlatform? platform;

  /// How compact the controls stand, as [FrostedHost.density].
  final FrostedDensity? density;

  /// The app's language, as [WidgetsApp.locale]; null follows the device.
  final Locale? locale;

  /// The app's own words, before the ones the app adds itself (ui_core's,
  /// Frosted's), as [WidgetsApp.localizationsDelegates].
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
  /// drag them); the bar stays Frosted's ([FrostedScrollBehavior]).
  final ScrollBehavior? scrollBehavior;

  @override
  State<FrostedApp> createState() => _FrostedAppState();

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
        DiagnosticsProperty<FrostedThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedThemeData>(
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
      ..add(
        DiagnosticsProperty<FrostedDensity>(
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

class _FrostedAppState extends State<FrostedApp> {
  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's words first, so its own override Frosted's and ui_core's; then
  // each language's reading direction (Flutter's widget words are English
  // alone, and read left to right in any language). The platform's own
  // words, for a text field's copy and paste menu, the theme gives where the
  // app gives none.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    FrostedLocalizations.delegate,
    _ReadingDirection.delegate,
  ];

  // Frosted over the app's navigator: the app's own builder under the
  // theme, so what it builds reads Frosted, and its scroll behaviour inside
  // the host's.
  Widget _host(BuildContext context, Widget? navigator) {
    Widget app = navigator ?? const SizedBox.shrink();
    if (widget.scrollBehavior case final behavior?) {
      app = ScrollConfiguration(behavior: behavior, child: app);
    }
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return FrostedHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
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
        (widget.theme ?? FrostedThemeData.opal()).colorScheme.accent;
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
            ) => FrostedPageRoute<T>(settings: settings, builder: builder),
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
    return HeroControllerScope(controller: _heroes, child: app);
  }
}

// Flutter's English widget words, read in the language's own direction.
class _ReadingDirection extends DefaultWidgetsLocalizations {
  const _ReadingDirection(this.textDirection);

  @override
  final TextDirection textDirection;

  static const Set<String> _rightToLeft = {'ar', 'fa', 'he', 'ps', 'sd', 'ur'};

  static const LocalizationsDelegate<WidgetsLocalizations> delegate =
      _ReadingDirectionDelegate();
}

class _ReadingDirectionDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _ReadingDirectionDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _ReadingDirection(
          _ReadingDirection._rightToLeft.contains(locale.languageCode)
              ? TextDirection.rtl
              : TextDirection.ltr,
        ),
      );

  @override
  bool shouldReload(_ReadingDirectionDelegate old) => false;
}
