import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show MaterialRouteTransitionMixin;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../density.dart';
import '../parts/direction_words.dart';
import '../page_motion.dart';
import '../theme.dart';
import 'host.dart';
import '../parts/behaviour_platform.dart';
import '../parts/platform_words.dart';

/// A Ledger app, as `CupertinoApp` is Cupertino's: a [WidgetsApp] with
/// Ledger mounted over its navigator, so an app depends on Ledger alone.
///
/// It mounts a [LedgerHost] (the theme in light and dark mode, the paper
/// background, the toasts, the status bar's colour, the app's [currency]) above the
/// app's navigator or router, and through it Ledger's scroll behaviour
/// ([LedgerScrollBehavior]: the margin rule for a bar on a desktop), its
/// body style for text that sets none, and, until 5.0, Material's and
/// Cupertino's words for the app's own Material or Cupertino widgets, in the
/// app's language where material_ui and cupertino_ui translate it (5.0 leaves
/// them to the app's delegates). A page the navigator pushes for [routes], [onGenerateRoute] or
/// [Navigator.push] is laid down in Ledger's page motion
/// ([LedgerPageRoute]), and a [Hero] flies between pages. ui_core's text
/// for Ledger's parts come in the language in force
/// ([RawWidgetsLocalizations], 30 languages), and a right-to-left language
/// lays the app out right to left.
///
/// [LedgerApp.router] takes a [Router]'s config (a go_router) for the
/// navigator. An app on `MaterialApp`, `CupertinoApp` or `WidgetsApp`
/// mounts Ledger in its `builder:` with a [LedgerHost] instead.
///
/// ```dart
/// const LedgerApp(currency: 'EUR', title: 'Quill', home: HomePage())
/// ```
class LedgerApp extends StatefulWidget {
  /// An app whose pages a [Navigator] holds: [home], [routes] and the
  /// route factories.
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

  /// The app's currency, as an ISO 4217 code ('EUR', 'USD', 'JPY'): every
  /// amount Ledger prints is in it ([LedgerHost.currency]).
  final String currency;

  /// The key of the app's navigator, to push from outside the tree.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The app's first page, at `/`.
  final Widget? home;

  /// The app's named pages, each pushed in Ledger's page motion.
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

  /// What stands between Ledger and the app's navigator or router (a bloc's
  /// provider, an account scope): it is built under the host, so it reads
  /// Ledger.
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

  /// The theme in light mode; null is Ledger's own book, [LedgerThemeData.light]
  /// (an app's own colours: [LedgerThemeData.from]).
  final LedgerThemeData? theme;

  /// The theme in dark mode; null is Ledger's own book by lamplight,
  /// [LedgerThemeData.dark].
  final LedgerThemeData? darkTheme;

  /// Pins the appearance; null follows the platform's light or dark.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows, as [LedgerHost.platform];
  /// null follows the device's.
  final TargetPlatform? platform;

  /// How tightly controls and rows are set, in light and dark mode; null keeps
  /// each theme's own (compact on a desktop).
  final LedgerDensity? density;

  /// The language the app is in; null follows the device, as resolved
  /// against [supportedLocales].
  final Locale? locale;

  /// The app's own text and the languages it adds (its
  /// [LedgerLocalizations], Flutter's own translations). ui_core's text
  /// for Ledger's parts come after them.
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
  /// Ledger's ([LedgerScrollBehavior]).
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
    RawWidgetsLocalizations.delegate,
    ledgerWidgetsLocalizationsDelegate,
    // Material's and Cupertino's words, for the app's own Material or
    // Cupertino widgets: given until 5.0, which leaves them to the app.
    // ignore: deprecated_member_use_from_same_package
    ledgerMaterialWords,
    // ignore: deprecated_member_use_from_same_package
    ledgerCupertinoWords,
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
      child: app,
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

/// A page pushed in Ledger's page motion, as `MaterialPageRoute` is
/// Material's: the leaf laid down ([ledgerPageTransitions], with iOS's edge
/// swipe back), whatever theme stands above, standing on the
/// theme's paper, for [Navigator.push] in any app under a [LedgerHost].
/// [LedgerApp] builds its named routes with it too.
///
/// ```dart
/// Navigator.of(context).push(LedgerPageRoute<void>(builder: (context) => const AccountPage()))
/// ```
class LedgerPageRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T> {
  /// A route showing what [builder] builds.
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

  // Ledger's motion for the host's platform, whatever Material theme stands
  // above: the mixin would read it from the nearest one.
  static PageTransitionsBuilder _motion(BuildContext context) =>
      ledgerPageTransitions[LedgerBehaviourPlatform.of(context)]!;

  @override
  Duration get transitionDuration =>
      _motion(navigator!.context).transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _motion(navigator!.context).reverseTransitionDuration;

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

  @override
  Widget buildContent(BuildContext context) => ColoredBox(
    color: context.ledgerTheme.background,
    child: builder(context),
  );

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}
