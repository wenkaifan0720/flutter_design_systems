import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../parts/layer.dart';
import '../theme.dart';
import 'host.dart';
import 'page_motion.dart';

/// A Fluent 2 app: a [WidgetsApp] with Fluent 2 installed, as `CupertinoApp`
/// is Cupertino's. One import draws an app, with no Material app around it.
///
/// It mounts a [Fluent2Host] over its navigator (the theme in light and
/// dark mode, the background, the toasts, the tap targets, the text scale's cap),
/// pushes its [routes] and named routes on a [Fluent2PageRoute] (Fluent 2's
/// page motion), draws Fluent's thin scroll bar on a desktop
/// ([Fluent2ScrollBehavior]), and gives every part its text: ui_core's
/// [RawWidgetsLocalizations], Fluent's own [Fluent2Localizations], and the
/// words a text field's copy and paste menu reads. An app adds its languages
/// through [localizationsDelegates] and [supportedLocales]
/// (`RawWidgetsLocalizations.supportedLocales` holds ui_core's 30).
///
/// [light] and [dark] are the themes in light and dark mode (Fluent 2's own,
/// [Fluent2ThemeData.lapis], when null; an app's own from
/// [Fluent2ThemeData.from]); the platform's appearance picks one unless
/// [brightness] pins it.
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
///
/// A `MaterialApp`, a `CupertinoApp` or a `WidgetsApp` takes Fluent 2 as
/// well: put a [Fluent2Host] in its `builder:`.
class Fluent2App extends StatefulWidget {
  /// A Fluent 2 app on a [Navigator]: [home], [routes] and the route
  /// callbacks are [WidgetsApp]'s.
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
    this.flavor,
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

  /// A Fluent 2 app on a [Router] ([routerConfig], or [routerDelegate] with
  /// its parser and provider), as `WidgetsApp.router` is.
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
    this.flavor,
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

  /// The navigator's key, as [WidgetsApp.navigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page, as [WidgetsApp.home].
  final Widget? home;

  /// The named pages, as [WidgetsApp.routes]: each pushed on a
  /// [Fluent2PageRoute].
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

  /// What stands between Fluent 2 and the app's navigator or router (a
  /// provider, a banner), as [WidgetsApp.builder]: built under the
  /// [Fluent2Host], so it reads the theme.
  final TransitionBuilder? builder;

  /// The app's name to the platform, as [WidgetsApp.title].
  final String title;

  /// Builds [title] in the app's language, as [WidgetsApp.onGenerateTitle].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour to the platform (its task switcher); null is the
  /// theme's brand colour.
  final Color? color;

  /// The theme in light mode; null is Fluent 2's own ([Fluent2ThemeData.lapis]).
  final Fluent2ThemeData? light;

  /// The theme in dark mode; null is Fluent 2's own ([Fluent2ThemeData.lapis]).
  final Fluent2ThemeData? dark;

  /// Pins the appearance; null follows the platform's.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows, as [Fluent2Host.platform];
  /// null follows the ambient one.
  final TargetPlatform? platform;

  /// How compact the controls stand, as [Fluent2Host.density].
  final Fluent2Density? density;

  /// Which Fluent 2 the themes draw, as [Fluent2Host.flavor].
  final Fluent2Flavor? flavor;

  /// What the app changes in both appearances' themes (its own corners, its
  /// typeface), as [Fluent2Host.customize].
  final Fluent2ThemeData Function(Fluent2ThemeData theme)? customize;

  /// The app's language, as [WidgetsApp.locale]; null follows the device.
  final Locale? locale;

  /// The app's own words, before the ones the app adds itself (ui_core's,
  /// Fluent's), as [WidgetsApp.localizationsDelegates].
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

  /// How the app's scroll views scroll and show their bar; null is the
  /// host's, [Fluent2ScrollBehavior].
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
      ..add(EnumProperty<Fluent2Flavor>('flavor', flavor, defaultValue: null))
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
  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's words first, so its own override Fluent's and ui_core's; then
  // each language's reading direction (Flutter's widget words are English
  // alone, and read left to right in any language). The platform's own
  // words, for a text field's copy and paste menu, the theme gives where the
  // app gives none.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    Fluent2Localizations.delegate,
    _ReadingDirection.delegate,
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
      flavor: widget.flavor,
      customize: widget.customize,
      child: app,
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

/// A page pushed as Fluent 2 pushes one: [Fluent2PageTransitionsBuilder]'s
/// motion (on iOS with the swipe back from the screen's leading edge), the
/// page standing on the background. [Fluent2App] pushes its routes and named
/// routes on it; push one yourself as `CupertinoPageRoute` is pushed.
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
      (fluent2PageTransitions[Theme.of(context).platform] ??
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

/// How a scroll looks in a Fluent 2 app: on a desktop a thin bar in the
/// theme's accessible stroke, with round ends, as [Fluent2ScrollArea] draws
/// its thumb; the stretch at an edge on Android; the platform's physics and
/// drag devices. [Fluent2Host] installs it, under [Fluent2App] or an app's
/// `MaterialApp`, so a scroll view the app builds itself shows Fluent's bar,
/// never Material's; a [Fluent2ScrollArea] draws its own and turns this one
/// off for its view.
class Fluent2ScrollBehavior extends ScrollBehavior {
  /// Fluent 2's scroll behaviour.
  const Fluent2ScrollBehavior();

  /// The platform of the Material theme Fluent 2 builds (the device's, or the
  /// one its host was given), as the rest of Fluent 2 reads it.
  @override
  TargetPlatform getPlatform(BuildContext context) =>
      Theme.of(context).platform;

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
