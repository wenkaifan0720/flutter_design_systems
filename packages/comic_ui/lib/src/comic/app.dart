// Comic's app: Flutter's WidgetsApp with what Comic asks of it, and the route its pages are pushed in.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'app_host.dart';
import 'parts/platform_words.dart';
import 'knobs.dart' show ComicDensity;
import 'localizations.dart';
import 'theme.dart';

/// A Comic app: Flutter's [WidgetsApp] with what Comic asks of it, as `CupertinoApp` is Cupertino's. It hosts the app in
/// [ComicHost] (the theme for the brightness in force, the toaster, the page's background and its text), raises each route
/// and named route in Comic's panel wipe ([ComicPageRoute], the iOS swipe back included), gives Hero flights their
/// controller, scrolls with Comic's bar ([ComicScrollBehavior], which the theme installs), and gives the parts their
/// words: ui_core's [RawWidgetsLocalizations] and [ComicLocalizations] in the reader's language, and the Material and
/// Cupertino words a text field's selection menu reads. An app needs no other app widget and no Material import.
///
/// [theme] and [darkTheme] are the themes in light and dark mode; either left out is [palette] in that brightness
/// (Comic's own print run when [palette] is null). [brightness] pins one; null follows the device. [density], when
/// given, stands over the themes built from [palette].
///
/// `MaterialApp`, `CupertinoApp` or [WidgetsApp] with `builder: (context, child) => ComicHost(child: child!)` hosts
/// Comic too.
///
/// ```dart
/// ComicApp(home: const ComicScaffold(topBar: ComicAppBar(title: Text('Books')), body: Text('Stoner')))
/// ```
class ComicApp extends StatefulWidget {
  /// An app whose navigator opens on [home] or [initialRoute] and builds
  /// [routes] and [onGenerateRoute]'s pages in Comic's page change.
  const ComicApp({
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
    this.title,
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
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

  /// An app on a [Router]: [routerConfig] (a go_router's, say), or
  /// [routerDelegate] with [routeInformationParser] and
  /// [routeInformationProvider]. Its pages are the router's; a [ComicPage]
  /// raises one in Comic's page change.
  const ComicApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.onNavigationNotification,
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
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

  /// {@macro flutter.widgets.widgetsApp.navigatorKey}
  final GlobalKey<NavigatorState>? navigatorKey;

  /// {@macro flutter.widgets.widgetsApp.home}
  final Widget? home;

  /// The app's named routes, each raised in Comic's page change.
  ///
  /// {@macro flutter.widgets.widgetsApp.routes}
  final Map<String, WidgetBuilder>? routes;

  /// {@macro flutter.widgets.widgetsApp.initialRoute}
  final String? initialRoute;

  /// {@macro flutter.widgets.widgetsApp.onGenerateRoute}
  final RouteFactory? onGenerateRoute;

  /// {@macro flutter.widgets.widgetsApp.onGenerateInitialRoutes}
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// {@macro flutter.widgets.widgetsApp.onUnknownRoute}
  final RouteFactory? onUnknownRoute;

  /// {@macro flutter.widgets.widgetsApp.onNavigationNotification}
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// {@macro flutter.widgets.widgetsApp.navigatorObservers}
  final List<NavigatorObserver>? navigatorObservers;

  /// {@macro flutter.widgets.widgetsApp.routeInformationProvider}
  final RouteInformationProvider? routeInformationProvider;

  /// {@macro flutter.widgets.widgetsApp.routeInformationParser}
  final RouteInformationParser<Object>? routeInformationParser;

  /// {@macro flutter.widgets.widgetsApp.routerDelegate}
  final RouterDelegate<Object>? routerDelegate;

  /// {@macro flutter.widgets.widgetsApp.backButtonDispatcher}
  final BackButtonDispatcher? backButtonDispatcher;

  /// {@macro flutter.widgets.widgetsApp.routerConfig}
  final RouterConfig<Object>? routerConfig;

  /// Builds over the navigator, inside Comic's host: [ComicTheme.of] and
  /// `showComicToast` work from it.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the operating system's task switcher; null, the
  /// act's colour in light mode.
  final Color? color;

  /// The theme in light mode; null, [palette] in light mode.
  final ComicThemeData? theme;

  /// The theme in dark mode; null, [palette] in dark mode.
  final ComicThemeData? darkTheme;

  /// The palette in light and dark mode where [theme] or [darkTheme] is null:
  /// the app's own (built with `RawNamedPalette`); null, Comic's own.
  final RawNamedPalette? palette;

  /// The brightness to draw in; null follows the device.
  final Brightness? brightness;

  /// How tight the controls stand, in light and dark mode; null keeps the
  /// theme's own.
  final ComicDensity? density;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// The app's own delegates, ahead of Comic's: one for a type Comic also
  /// gives (Material's words, say) is the one used.
  ///
  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the app's locale from the device's first one when
  /// [localeListResolutionCallback] is null or gives none, as
  /// [WidgetsApp.localeResolutionCallback] does.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The locales the app speaks; `RawWidgetsLocalizations.supportedLocales`
  /// is ui_core's thirty.
  ///
  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Whether a performance overlay stands over the app, as
  /// [WidgetsApp.showPerformanceOverlay] shows it.
  final bool showPerformanceOverlay;

  /// Whether the app shows what the semantics tree reports instead of
  /// itself, as [WidgetsApp.showSemanticsDebugger] does.
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How the app's scroll views scroll; null, [ComicScrollBehavior]: Comic's
  /// thin bar on a desktop, the stretch on Android.
  final ScrollBehavior? scrollBehavior;

  @override
  State<ComicApp> createState() => _ComicAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ComicThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ComicThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ComicDensity>(
          'density',
          density,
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

class _ComicAppState extends State<ComicApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  // The app's delegates first (the first of a type is the one loaded), then
  // ui_core's words, Comic's own and the Material and Cupertino words Comic's
  // text field and its selection menu read.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    ComicLocalizations.delegate,
    comicWidgetsLocalizationsDelegate,
    comicMaterialWordsDelegate,
    comicCupertinoWordsDelegate,
  ];

  Color get _color =>
      widget.color ??
      (widget.theme ??
              ComicThemeData.fromPalette(
                widget.palette ?? ComicThemeData.defaultPalette,
                Brightness.light,
              ))
          .colors
          .primary;

  Widget _host(BuildContext context, Widget? child) {
    final page = child ?? const SizedBox.shrink();
    final behavior = widget.scrollBehavior;
    // An app's own behaviour stands under the theme's, which would hide it.
    final app = behavior == null
        ? page
        : ScrollConfiguration(behavior: behavior, child: page);
    final own = widget.builder;
    return ComicHost(
      light: widget.theme,
      dark: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      density: widget.density,
      child: own == null
          ? app
          : Builder(builder: (context) => own(context, app)),
    );
  }

  // A route the navigator builds (home, a named route): a Comic page.
  PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
      ComicPageRoute<T>(settings: settings, builder: builder);

  @override
  Widget build(BuildContext context) {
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
            color: _color,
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
            pageRouteBuilder: _route,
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
            color: _color,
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

/// A Comic page pushed with `Navigator.push`, as `MaterialPageRoute` is a Material app's: an opaque page on Comic's
/// background, turned in by [ComicPageTransitionsBuilder]'s panel wipe (with the swipe back from the leading edge on iOS)
/// whatever an app's Material theme says. [ComicApp] raises its home and its named routes in it, and a [ComicPage] is
/// its page in a router's list.
///
/// ```dart
/// Navigator.of(context).push(ComicPageRoute<void>(builder: (context) => const ComicScaffold(topBar: ComicAppBar(title: Text('Stoner')), body: Text('John Williams'))))
/// ```
class ComicPageRoute<T> extends PageRoute<T> {
  /// A route whose page [builder] builds.
  ComicPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  static const _change = ComicPageTransitionsBuilder();

  // On iOS, the swipe back from the leading edge round it.
  static const _swipe = SwipeBackPageTransitionsBuilder(_change);

  @override
  Duration get transitionDuration => _change.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _change.reverseTransitionDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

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
      color: ComicTheme.of(context).colors.background,
      child: builder(context),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => (defaultTargetPlatform == TargetPlatform.iOS ? _swipe : _change)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
