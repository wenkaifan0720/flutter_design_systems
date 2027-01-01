import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawPageRouteTimes,
        RawPlatformScope,
        RawReadingOrderTraversalPolicy,
        RawShapeScheme,
        RawWidgetsLocalizations;

import 'app_host.dart';
import 'device.dart';
import 'knobs.dart' show NeumorphicDensity;
import 'localizations.dart';
import 'theme.dart';

/// An app in Neumorphism, as `CupertinoApp` is one in Cupertino. It uses
/// [theme] or [darkTheme], as [brightness] or the platform says, and brings the
/// background, the toasts, Neumorphism's page transitions and scrolling, and
/// the texts of its components in the app's [locale].
///
/// [NeumorphicApp.router] is for an app with a router, such as go_router; its
/// pages get Neumorphism's transitions with [NeumorphicPage].
///
/// If you use Material or Cupertino widgets inside it, add their localizations
/// to [localizationsDelegates].
///
/// ```dart
/// const NeumorphicApp(title: 'Shelf', home: BooksPage())
/// ```
class NeumorphicApp extends StatefulWidget {
  /// An app that opens with [home], or with [initialRoute] from [routes].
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
    this.device,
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

  /// An app whose pages come from a [Router], with a [routerConfig] or a
  /// [routerDelegate].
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
    this.device,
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

  /// The key of the app's navigator, to open pages from outside the widget
  /// tree.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The named pages. Each opens with Neumorphism's page transition.
  final Map<String, WidgetBuilder>? routes;

  /// The name of the first route.
  final String? initialRoute;

  /// Builds a route that [routes] doesn't name.
  final RouteFactory? onGenerateRoute;

  /// The first routes, as in [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds the route for a name that nothing else builds.
  final RouteFactory? onUnknownRoute;

  /// The observers of the app's navigator.
  final List<NavigatorObserver>? navigatorObservers;

  /// Where the router gets the route from, such as the address in a browser.
  final RouteInformationProvider? routeInformationProvider;

  /// Reads the route for the router.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages of a router.
  final RouterDelegate<Object>? routerDelegate;

  /// Gives the system's back button to the router.
  final BackButtonDispatcher? backButtonDispatcher;

  /// Everything for a router in one, such as that of go_router.
  final RouterConfig<Object>? routerConfig;

  /// Builds what goes between Neumorphism and the pages, such as a provider or
  /// a banner. The theme can be read there.
  final TransitionBuilder? builder;

  /// The app's name for the platform, such as in the app switcher. For a name
  /// in the user's language, use [onGenerateTitle].
  final String? title;

  /// Builds the [title] in the user's language.
  final GenerateAppTitle? onGenerateTitle;

  /// Called when a navigator inside the app says whether it can go back.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The app's colour in the platform's app switcher; null uses the accent
  /// colour of [theme].
  final Color? color;

  /// The theme in light mode; null uses [NeumorphicThemeData.light].
  final NeumorphicThemeData? theme;

  /// The theme in dark mode; null uses [NeumorphicThemeData.dark].
  final NeumorphicThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How much space the controls take, in light and dark mode; null uses the
  /// themes'.
  final NeumorphicDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `NeumorphicDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [NeumorphicTheme] around it.
  final NeumorphicDevice? device;

  /// The corners, and how far surfaces are raised, in light and dark mode; null
  /// uses the themes'.
  final RawShapeScheme? shapeScheme;

  /// The app's language; null follows the device.
  final Locale? locale;

  /// Your own localizations. They come before those of ui_core and Neumorphism.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Picks the language from the languages of the device.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the language from the first language of the device.
  /// [localeListResolutionCallback] comes first.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app. For all languages of ui_core, use
  /// `RawWidgetsLocalizations.supportedLocales`.
  final Iterable<Locale> supportedLocales;

  /// Whether Flutter's performance overlay shows.
  final bool showPerformanceOverlay;

  /// Whether to show what a screen reader reads, over the app.
  final bool showSemanticsDebugger;

  /// Whether the debug banner shows in a debug build.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts, in place of Flutter's.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions for shortcuts, in place of Flutter's.
  final Map<Type, Action<Intent>>? actions;

  /// The name under which the app's state is saved and restored; null saves
  /// nothing.
  final String? restorationScopeId;

  /// How the app's scroll views scroll; null uses [NeumorphicScrollBehavior].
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
        EnumProperty<NeumorphicDevice>('device', device, defaultValue: null),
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
      device: widget.device,
      shapeScheme: widget.shapeScheme,
      child: FocusTraversalGroup(
        policy: _order,
        child: ScrollConfiguration(
          behavior: widget.scrollBehavior ?? const NeumorphicScrollBehavior(),
          child: app,
        ),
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

/// A route that opens a page with Neumorphism's transition. On iOS a swipe from
/// the edge goes back. [NeumorphicApp] uses it for its routes; for a router,
/// use [NeumorphicPage].
///
/// ```dart
/// Navigator.of(context).push(NeumorphicPageRoute<void>(builder: (context) => const BooksPage()))
/// ```
class NeumorphicPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route to the page that [builder] builds.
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

  /// The page without its transition.
  @protected
  Widget buildContent(BuildContext context) => builder(context);

  // The look's page change, whatever theme stands above.
  static PageTransitionsBuilder _motion(BuildContext context) =>
      NeumorphicTheme.of(context)
          .pageTransitionBuilders[RawPlatformScope.of(context)]!;

  @override
  Duration get motionDuration => _motion(navigator!.context).transitionDuration;

  @override
  Duration get reverseMotionDuration =>
      _motion(navigator!.context).reverseTransitionDuration;

  // The controller is made once: a theme that changed since gives its
  // duration here, and RawPageRouteTimes gives it the way back.
  @override
  TickerFuture didPush() {
    controller?.duration = transitionDuration;
    return super.didPush();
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

/// How scroll views behave in Neumorphism; [NeumorphicApp] uses it. On a
/// desktop they have a thin scroll bar; on a phone they are as the platform's.
/// A `NeumorphicScrollArea` has a scroll bar of its own.
class NeumorphicScrollBehavior extends ScrollBehavior {
  /// Neumorphism's scroll behaviour.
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
