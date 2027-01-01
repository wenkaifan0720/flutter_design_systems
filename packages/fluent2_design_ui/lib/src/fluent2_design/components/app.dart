import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../parts/layer.dart';
import '../theme.dart';
import 'host.dart';
import 'page_motion.dart';

/// An app with Fluent 2, as [WidgetsApp] with the theme, the page transitions,
/// the scroll bars and the texts of the components.
///
/// [light] and [dark] are its themes. For more languages, set
/// [localizationsDelegates] and [supportedLocales]. In a `MaterialApp` or
/// another app, use [Fluent2Host] instead.
///
/// ```dart
/// void main() => runApp(
///   const Fluent2App(
///     home: Fluent2Scaffold(
///       topBar: Fluent2AppBar(title: Text('Books')),
///       body: Fluent2ListItem(title: Text('Middlemarch'), subtitle: Text('George Eliot')),
///     ),
///   ),
/// );
/// ```
class Fluent2App extends StatefulWidget {
  /// An app with a [Navigator].
  const Fluent2App({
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
    this.light,
    this.dark,
    this.brightness,
    this.platform,
    this.density,
    this.device,
    @Deprecated('Use device. It goes in 6.0.') this.flavor,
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

  /// An app with a [Router], from [routerConfig] or [routerDelegate].
  const Fluent2App.router({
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
    this.light,
    this.dark,
    this.brightness,
    this.platform,
    this.density,
    this.device,
    @Deprecated('Use device. It goes in 6.0.') this.flavor,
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
  }) : assert(routerDelegate != null || routerConfig != null),
       navigatorKey = null,
       home = null,
       routes = null,
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = null;

  /// The key of the navigator, as [WidgetsApp.navigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page, as [WidgetsApp.home].
  final Widget? home;

  /// The named pages, as [WidgetsApp.routes].
  final Map<String, WidgetBuilder>? routes;

  /// The name of the first page, as [WidgetsApp.initialRoute].
  final String? initialRoute;

  /// Makes a route that isn't in [routes], as [WidgetsApp.onGenerateRoute].
  final RouteFactory? onGenerateRoute;

  /// Makes the first routes, as [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Makes the route for an unknown name, as [WidgetsApp.onUnknownRoute].
  final RouteFactory? onUnknownRoute;

  /// Called with the navigator's notifications, as
  /// [WidgetsApp.onNavigationNotification].
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The observers of the navigator, as [WidgetsApp.navigatorObservers].
  final List<NavigatorObserver>? navigatorObservers;

  /// As [WidgetsApp.routeInformationProvider].
  final RouteInformationProvider? routeInformationProvider;

  /// As [WidgetsApp.routeInformationParser].
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages, as [WidgetsApp.routerDelegate].
  final RouterDelegate<Object>? routerDelegate;

  /// As [WidgetsApp.backButtonDispatcher].
  final BackButtonDispatcher? backButtonDispatcher;

  /// The configuration of the router, such as a `GoRouter`; as
  /// [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// Puts a widget around the navigator, as [WidgetsApp.builder]. It can read
  /// the theme.
  final TransitionBuilder? builder;

  /// The name of the app for the system, as [WidgetsApp.title].
  final String title;

  /// Returns the name in the app's language, as [WidgetsApp.onGenerateTitle].
  final GenerateAppTitle? onGenerateTitle;

  /// The colour of the app for the system; the theme's brand colour when null.
  final Color? color;

  /// The theme in light mode; Fluent's own when null.
  final Fluent2ThemeData? light;

  /// The theme in dark mode; Fluent's own when null.
  final Fluent2ThemeData? dark;

  /// Light or dark mode; the system's setting when null.
  final Brightness? brightness;

  /// The platform whose behaviour to follow; the device's when null. See
  /// [Fluent2Host.platform].
  final TargetPlatform? platform;

  /// How compact the controls are; when null, each theme's own. See
  /// [Fluent2Host.density].
  final Fluent2Density? density;

  /// The design for the web, for Windows or for phones; when null, each theme's
  /// own. See [Fluent2Host.device].
  final Fluent2Device? device;

  /// The old name of [device].
  @Deprecated('Use device. It goes in 6.0.')
  final Fluent2Device? flavor;

  /// Changes both themes. See [Fluent2Host.customize].
  final Fluent2ThemeData Function(Fluent2ThemeData theme)? customize;

  /// The language, as [WidgetsApp.locale]; the device's when null.
  final Locale? locale;

  /// The translations of the app, as [WidgetsApp.localizationsDelegates]. The
  /// components bring their own.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Chooses the language from the device's list, as
  /// [WidgetsApp.localeListResolutionCallback].
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the language, as [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app, as [WidgetsApp.supportedLocales]. Only English
  /// unless you set it.
  final Iterable<Locale> supportedLocales;

  /// As [WidgetsApp.showPerformanceOverlay].
  final bool showPerformanceOverlay;

  /// As [WidgetsApp.showSemanticsDebugger].
  final bool showSemanticsDebugger;

  /// As [WidgetsApp.debugShowCheckedModeBanner].
  final bool debugShowCheckedModeBanner;

  /// The keyboard shortcuts, as [WidgetsApp.shortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The actions, as [WidgetsApp.actions].
  final Map<Type, Action<Intent>>? actions;

  /// As [WidgetsApp.restorationScopeId].
  final String? restorationScopeId;

  /// How the scroll views behave; a [Fluent2ScrollBehavior] when null.
  final ScrollBehavior? scrollBehavior;

  @override
  State<Fluent2App> createState() => _Fluent2AppState();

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
        DiagnosticsProperty<Fluent2ThemeData>(
          'light',
          light,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2ThemeData>('dark', dark, defaultValue: null),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Fluent2Density>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<Fluent2Device>('device', device, defaultValue: null))
      ..add(
        ObjectFlagProperty<Fluent2ThemeData Function(Fluent2ThemeData)>.has(
          'customize',
          customize,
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

class _Fluent2AppState extends State<Fluent2App> {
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

  // The app's words first, so its own override Fluent's and ui_core's; then
  // ui_core's words and Flutter's widget words, both in ui_core's languages,
  // and Fluent's own.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
    Fluent2Localizations.delegate,
  ];

  // Fluent 2 over the app's navigator: the app's own builder under the
  // theme, so what it builds reads Fluent 2, and its scroll behaviour inside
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
    return Fluent2Host(
      light: widget.light,
      dark: widget.dark,
      brightness: widget.brightness,
      platform: widget.platform,
      density: widget.density,
      // ignore: deprecated_member_use_from_same_package
      device: widget.device ?? widget.flavor,
      customize: widget.customize,
      child: FocusTraversalGroup(policy: _order, child: app),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ??
        (widget.light ?? Fluent2ThemeData.lapis()).colors.brandBackground;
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
            ) => Fluent2PageRoute<T>(settings: settings, builder: builder),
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

/// A page with Fluent's transition. [Fluent2App] uses it for its own pages; use
/// it for a page you push.
///
/// ```dart
/// Navigator.of(context).push(
///   Fluent2PageRoute<void>(builder: (context) => const FilePage()),
/// );
/// ```
class Fluent2PageRoute<T> extends PageRoute<T> {
  /// A page that [builder] builds.
  Fluent2PageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.barrierDismissible,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  // The theme's motion tokens where the navigator stands under a Fluent 2
  // theme, else Fluent's own.
  Fluent2MotionTokens get _motion {
    final at = navigator?.context;
    return (at == null ? null : Fluent2Theme.maybeOf(at)?.motion) ??
        Fluent2MotionTokens.standard;
  }

  @override
  Duration get transitionDuration => _motion.gentle;

  @override
  Duration get reverseTransitionDuration => _motion.normal;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is PageRoute && !nextRoute.fullscreenDialog;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: ColoredBox(
      color: Fluent2Layer.backgroundOf(context),
      child: builder(context),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      (fluent2PageTransitions[RawPlatformScope.of(context)] ??
              const Fluent2PageTransitionsBuilder())
          .buildTransitions<T>(
            this,
            context,
            animation,
            secondaryAnimation,
            child,
          );

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

/// Shows Fluent's thin scroll bar on a computer. [Fluent2Host] and [Fluent2App]
/// set it for the app.
class Fluent2ScrollBehavior extends ScrollBehavior {
  /// Fluent's scroll behaviour.
  const Fluent2ScrollBehavior();

  /// The platform of the nearest [Fluent2Host], else the device's.
  @override
  TargetPlatform getPlatform(BuildContext context) =>
      RawPlatformScope.of(context);

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => RawScrollbar(
      controller: details.controller,
      thumbColor: Fluent2Theme.of(context).colors.neutralStrokeAccessible,
      thickness: 6,
      radius: const Radius.circular(3),
      crossAxisMargin: 3,
      child: child,
    ),
    _ => child,
  };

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
