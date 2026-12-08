import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawShapeScheme, RawWidgetsLocalizations;

import 'app_host.dart';
import 'knobs.dart' show NeumorphicDensity;
import 'localizations.dart';
import 'theme.dart';

/// A Neumorphism app, as `CupertinoApp` is Cupertino's: a [WidgetsApp] with
/// Neumorphism mounted over its navigator, so an app depends on Neumorphism
/// alone.
///
/// It mounts a [NeumorphicHost] (the theme in light and dark mode, the wall,
/// the toasts) above the app's navigator or router, and with it the look's
/// scroll bar ([NeumorphicScrollBehavior]) and its body style for text that
/// sets none. A page the navigator pushes for
/// [routes], [onGenerateRoute] or [Navigator.push] changes with the look's
/// page change ([NeumorphicPageRoute]), with iOS's swipe back, and a [Hero]
/// flies between pages. ui_core's text and Neumorphism's own come in the
/// language in force ([RawWidgetsLocalizations], [NeumorphicLocalizations]),
/// with Flutter's widgets words in ui_core's languages. An app with Material
/// or Cupertino widgets of its own gives their words itself.
///
/// [NeumorphicApp.router] takes a [Router]'s config (a go_router) for the
/// navigator. An app on `MaterialApp`, `CupertinoApp` or `WidgetsApp`
/// mounts Neumorphism in its `builder:` with a [NeumorphicHost] instead.
///
/// ```dart
/// const NeumorphicApp(title: 'Shelf', home: BooksPage())
/// ```
class NeumorphicApp extends StatefulWidget {
  /// An app whose pages a [Navigator] holds: [home], [routes] and the
  /// route factories.
  const NeumorphicApp({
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
    this.density,
    this.shapeScheme,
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
  const NeumorphicApp.router({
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
    this.density,
    this.shapeScheme,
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
         'NeumorphicApp.router takes a routerConfig or a routerDelegate.',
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

  /// The app's named pages, each pushed with the look's page change.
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

  /// What stands between Neumorphism and the app's navigator or router (a
  /// provider, a banner): it is built under the theme, so it reads the look.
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

  /// The app's colour in the task switcher; null is the light theme's accent.
  final Color? color;

  /// The theme in light mode; null is Neumorphism's own,
  /// [NeumorphicThemeData.porcelain] (an app's own colours:
  /// [NeumorphicThemeData.from]).
  final NeumorphicThemeData? theme;

  /// The theme in dark mode; null is Porcelain in dark mode.
  final NeumorphicThemeData? darkTheme;

  /// Pins the appearance; null follows the platform's light or dark.
  final Brightness? brightness;

  /// How tight the controls stand, in light and dark mode; null keeps the
  /// theme's own (the platform's: compact with a pointer, standard on touch).
  final NeumorphicDensity? density;

  /// The corners and the depth, in light and dark mode; null keeps the theme's
  /// own. Drawn as given ([NeumorphicThemeData.shapeRanges] names the look's
  /// own ranges).
  final RawShapeScheme? shapeScheme;

  /// The language the app is in; null follows the device, as resolved
  /// against [supportedLocales].
  final Locale? locale;

  /// The app's own text and the languages it adds. ui_core's text and
  /// Neumorphism's come after them, so the app's own translations win.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Picks the language from the device's list, as
  /// `WidgetsApp.localeListResolutionCallback`.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the language from the device's first, as
  /// `WidgetsApp.localeResolutionCallback`.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app is in, the first the fallback
  /// (`RawWidgetsLocalizations.supportedLocales` for every language ui_core
  /// speaks).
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

  /// How the app's scroll views scroll and show their bars; null is the
  /// look's ([NeumorphicScrollBehavior]).
  final ScrollBehavior? scrollBehavior;

  @override
  State<NeumorphicApp> createState() => _NeumorphicAppState();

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
      ..add(DiagnosticsProperty<Widget>('home', home, defaultValue: null))
      ..add(StringProperty('initialRoute', initialRoute, defaultValue: null))
      ..add(
        DiagnosticsProperty<RouterConfig<Object>>(
          'routerConfig',
          routerConfig,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<NeumorphicThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<NeumorphicDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawShapeScheme>(
          'shapeScheme',
          shapeScheme,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null))
      ..add(
        IterableProperty<Locale>(
          'supportedLocales',
          supportedLocales,
          defaultValue: const <Locale>[Locale('en', 'US')],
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
      )
      ..add(
        IterableProperty<String>(
          'routes',
          routes?.keys,
          defaultValue: const <String>[],
        ),
      )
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
        IterableProperty<NavigatorObserver>(
          'navigatorObservers',
          navigatorObservers,
          defaultValue: const <NavigatorObserver>[],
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
      ..add(ObjectFlagProperty<TransitionBuilder>.has('builder', builder))
      ..add(
        ObjectFlagProperty<GenerateAppTitle>.has(
          'onGenerateTitle',
          onGenerateTitle,
        ),
      )
      ..add(
        IterableProperty<LocalizationsDelegate<Object?>>(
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
      );
  }
}

class _NeumorphicAppState extends State<NeumorphicApp> {
  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's words first, so its own translations win; then ui_core's and
  // Neumorphism's for the look's parts, and Flutter's widgets words in
  // ui_core's languages, so a right-to-left locale reads right to left.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
    NeumorphicLocalizations.delegate,
  ];

  // Neumorphism over the app's navigator: the app's own builder under the
  // theme, so what it builds reads the look, and the look's scroll bar
  // unless the app gives a behaviour of its own.
  Widget _mount(BuildContext context, Widget? navigator) {
    Widget app = navigator ?? const SizedBox.shrink();
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return NeumorphicHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      density: widget.density,
      shapeScheme: widget.shapeScheme,
      child: ScrollConfiguration(
        behavior: widget.scrollBehavior ?? const NeumorphicScrollBehavior(),
        child: app,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ??
        (widget.theme ?? NeumorphicThemeData.porcelain()).colors.accent;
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
              title: widget.title ?? '',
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
              // A route plays the look's page change on every platform, with
              // iOS's swipe back.
              pageRouteBuilder: <T>(
                RouteSettings settings,
                WidgetBuilder builder,
              ) => NeumorphicPageRoute<T>(settings: settings, builder: builder),
              home: widget.home,
              routes: widget.routes!,
              initialRoute: widget.initialRoute,
              onGenerateRoute: widget.onGenerateRoute,
              onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
              onUnknownRoute: widget.onUnknownRoute,
              onNavigationNotification: widget.onNavigationNotification,
              builder: _mount,
              title: widget.title ?? '',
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

/// A page pushed with the look's page change, as `MaterialPageRoute` is
/// Material's: the look's change (the page rises from the wall, with iOS's
/// swipe back from the leading edge) whatever theme stands above, for
/// [Navigator.push] in an app on [NeumorphicApp], which builds its named
/// routes with it too. Under Reduce Motion the page changes still.
///
/// ```dart
/// Navigator.of(context).push(NeumorphicPageRoute<void>(builder: (context) => const BooksPage()))
/// ```
class NeumorphicPageRoute<T> extends PageRoute<T> {
  /// A route showing what [builder] builds.
  NeumorphicPageRoute({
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

  /// The page, without its transition.
  @protected
  Widget buildContent(BuildContext context) => builder(context);

  // The look's page change, whatever theme stands above.
  static PageTransitionsBuilder _motion(BuildContext context) =>
      NeumorphicTheme.of(context)
          .pageTransitionBuilders[defaultTargetPlatform]!;

  @override
  Duration get transitionDuration =>
      _motion(navigator!.context).transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _motion(navigator!.context).reverseTransitionDuration;

  // The controller is made once: a theme that changed since gives its
  // durations here.
  @override
  TickerFuture didPush() {
    controller?.duration = transitionDuration;
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _delegated;

  static Widget? _delegated(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) => _motion(context).delegatedTransition
      ?.call(context, animation, secondaryAnimation, allowSnapshotting, child);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _motion(context)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);

  // The page under this one plays its exit as the next comes in, unless the
  // next is a full-screen dialog.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) {
    final notFullscreen =
        nextRoute is! PageRoute<T> || !nextRoute.fullscreenDialog;
    final delegated =
        nextRoute is ModalRoute<T> && nextRoute.delegatedTransition != null;
    return notFullscreen && (nextRoute is NeumorphicPageRoute || delegated);
  }

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute && !fullscreenDialog;

  // The page is a route's scope to a screen reader.
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: buildContent(context),
  );

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

/// How a scroll view scrolls under [NeumorphicApp] and shows its bar: with a
/// pointer (a desktop, the web opened on one) a thin bar in the look's quiet
/// mark, rounded as the look's thumbs are; on touch, the platform's own
/// scrolling with no bar, as Flutter's default. A `NeumorphicScrollArea`
/// draws its own bar and hides this one, so a view shows one bar.
class NeumorphicScrollBehavior extends ScrollBehavior {
  /// The look's scroll behaviour.
  const NeumorphicScrollBehavior();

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
      thumbColor: NeumorphicTheme.of(context).colors.quiet,
      thickness: 6,
      radius: const Radius.circular(3),
      child: child,
    ),
    _ => child,
  };
}
