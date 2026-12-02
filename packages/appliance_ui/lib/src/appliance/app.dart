/// Appliance's app: [ApplianceApp], or [ApplianceHost] once over the
/// navigator of any other app widget; [AppliancePageRoute] for
/// `Navigator.push`, [AppliancePage] in a router's list.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core/host.dart';

import 'shared/platform_words.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// The app's host, mounted once over its navigator (`WidgetsApp.builder`).
/// It installs Appliance's theme in [palette] for the brightness asked for
/// (the platform's when null). It moves between day and night, and from one
/// palette to the next, on the lamp's spring. It holds the toasts.
///
/// A [light] or a [dark] given stands in for that brightness's palette
/// theme, and [palette] builds the other. [density] sets the theme's density
/// at every window width; unset, the density is the theme's own, the
/// platform's (standard on a phone, compact on a desktop). The window's
/// width changes neither.
///
/// ```dart
/// MaterialApp(builder: (context, child) => ApplianceHost(child: child!))
/// ```
class ApplianceHost extends StatelessWidget {
  /// Appliance over [child].
  const ApplianceHost({
    super.key,
    required this.child,
    this.palette,
    this.light,
    this.dark,
    this.brightness,
    this.density,
  });

  /// The app.
  final Widget child;

  /// The palette both brightnesses are built from: an app's own
  /// ([ApplianceThemeData.fromPalette]); null, Appliance's own
  /// ([ApplianceThemeData.defaultPalette]).
  final RawNamedPalette? palette;

  /// The theme by day; null builds [palette]'s.
  final ApplianceThemeData? light;

  /// The theme by night; null builds [palette]'s.
  final ApplianceThemeData? dark;

  /// Day or night; a preview frame's, else the platform's, when null.
  final Brightness? brightness;

  /// The density of both brightnesses, at every window width; null keeps
  /// the theme's own (the platform's, unless [light] or [dark] sets one).
  ///
  /// ```dart
  /// MaterialApp(builder: (context, child) => ApplianceHost(density: RawDensity.compact, child: child!))
  /// ```
  final RawDensity? density;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final built =
        (wanted == Brightness.dark ? dark : light) ??
        ApplianceThemeData.fromPalette(
          palette ?? ApplianceThemeData.defaultPalette,
          wanted,
        );
    final density = this.density;
    final data = density == null ? built : built.copyWith(density: density);
    return AnimatedApplianceTheme(
      data: data,
      child: ApplianceToaster(child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawDensity>('density', density, defaultValue: null),
      );
  }
}

/// An Appliance app: Flutter's [WidgetsApp] with what Appliance asks of it, as
/// `CupertinoApp` is Cupertino's. It hosts the app in [ApplianceHost] (the theme
/// for the brightness in force and the layer toasts show in), raises
/// each route and named route in Appliance's page change (the iOS swipe back
/// included), gives Hero flights their controller, scrolls with Appliance's bar
/// ([ApplianceScrollBehavior]), and gives the parts their words: ui_core's
/// [RawWidgetsLocalizations] in the reader's language, and the Material and
/// Cupertino words a text field's selection menu reads. An app needs no
/// other app widget and no Material import.
///
/// [theme] and [darkTheme] are the themes by day and by night; either left
/// out is [palette] in that brightness (Appliance's own, warm, when [palette]
/// is null). [brightness] pins one; null follows the device. [density], when
/// given, stands over both.
///
/// `MaterialApp`, `CupertinoApp` or [WidgetsApp] with
/// `builder: (context, child) => ApplianceHost(child: child!)` hosts Appliance too.
///
/// ```dart
/// ApplianceApp(home: const ApplianceScreen(topBar: ApplianceAppBar(title: Text('Kitchen')), body: Text('Kettle')))
/// ```
class ApplianceApp extends StatefulWidget {
  /// An app whose navigator opens on [home] or [initialRoute] and builds
  /// [routes] and [onGenerateRoute]'s pages in Appliance's page change.
  const ApplianceApp({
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
  /// [routeInformationProvider]. Its pages are the router's; a [AppliancePage]
  /// raises one in Appliance's page change.
  const ApplianceApp.router({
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

  /// The app's named routes, each raised in Appliance's page change.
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

  /// Builds over the navigator, inside Appliance's host: [ApplianceTheme.of] and
  /// `showApplianceToast` work from it.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the operating system's task switcher; null, the
  /// accent by day.
  final Color? color;

  /// The theme by day; null, [palette] by day.
  final ApplianceThemeData? theme;

  /// The theme by night; null, [palette] by night.
  final ApplianceThemeData? darkTheme;

  /// The palette by day and by night where [theme] or [darkTheme] is null:
  /// the app's own (built with `RawNamedPalette`); null, Appliance's own.
  final RawNamedPalette? palette;

  /// The brightness to draw in; null follows the device.
  final Brightness? brightness;

  /// How tight the controls stand, by day and by night; null keeps the
  /// theme's own.
  final RawDensity? density;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// The app's own delegates, ahead of Appliance's: one for a type Appliance also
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

  /// How the app's scroll views scroll; null, [ApplianceScrollBehavior]: Appliance's
  /// thin bar on a desktop, the stretch on Android.
  final ScrollBehavior? scrollBehavior;

  @override
  State<ApplianceApp> createState() => _ApplianceAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ApplianceThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ApplianceThemeData>(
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
        DiagnosticsProperty<RawDensity>('density', density, defaultValue: null),
      );
  }
}

class _ApplianceAppState extends State<ApplianceApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  // The app's delegates first (the first of a type is the one loaded), then
  // ui_core's words and the Material and Cupertino words Appliance's text field
  // and its selection menu read.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    applianceWidgetsWords,
    applianceMaterialWords,
    applianceCupertinoWords,
  ];

  Color get _color =>
      widget.color ??
      (widget.theme ??
              ApplianceThemeData.fromPalette(
                widget.palette ?? ApplianceThemeData.defaultPalette,
                Brightness.light,
              ))
          .colors
          .signal;

  Widget _host(BuildContext context, Widget? child) {
    final page = child ?? const SizedBox.shrink();
    final behavior = widget.scrollBehavior;
    // An app's own behaviour stands under the theme's, which would hide it.
    final app = behavior == null
        ? page
        : ScrollConfiguration(behavior: behavior, child: page);
    final own = widget.builder;
    return ApplianceHost(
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

  // A route the navigator builds (home, a named route): a Appliance page.
  PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
      AppliancePageRoute<T>(settings: settings, builder: builder);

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
    return ScrollConfiguration(
      behavior:
          widget.scrollBehavior ??
          ApplianceScrollBehavior(
            (widget.theme?.colors ?? ApplianceColors.light).printMuted,
          ),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}
