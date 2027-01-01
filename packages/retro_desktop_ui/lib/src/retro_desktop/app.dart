/// The app, and Retro Desktop inside another app.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawNamedPalette,
        RawPlatformScope,
        RawReadingOrderTraversalPolicy,
        RawWidgetsLocalizations;

import 'behavior.dart' show RetroDesktopPageRoute;
import 'localizations.dart' show RetroDesktopLocalizations;
import 'raised.dart' show RetroDesktopToaster;
import 'parts/status_bar.dart';
import 'theme.dart';
import 'desk.dart' show RetroDesktopDesk;
import 'device.dart';
import 'tokens.dart' show RetroDesktopDensity;

/// Gives an app Retro Desktop's theme, its desktop background and its toasts, for an app without [RetroDesktopApp].
///
/// Put it once into the `builder` of a `MaterialApp`, a `CupertinoApp` or a [WidgetsApp]. In light mode it takes
/// [theme], in dark mode [darkTheme]; one you don't give is made from [palette] and [density], which change nothing in
/// a theme that you do give.
///
/// ```dart
/// WidgetsApp(color: RetroDesktopThemeData.classic().colors.highlight, pageRouteBuilder: <T>(settings, builder) => RetroDesktopPageRoute<T>(settings: settings, builder: builder), builder: (context, child) => RetroDesktopHost(child: child!), home: const Text('Shelf'))
/// ```
class RetroDesktopHost extends StatelessWidget {
  /// Gives [child] Retro Desktop's theme.
  const RetroDesktopHost({
    super.key,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.duration = Duration.zero,
    this.density,
    this.device,
    required this.child,
  });

  /// The palette of the themes you don't give; null takes [RetroDesktopThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// The light theme; null makes it from [palette].
  final RetroDesktopThemeData? theme;

  /// The dark theme; null makes it from [palette].
  final RetroDesktopThemeData? darkTheme;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The platform the components behave like; null takes the device's.
  final TargetPlatform? platform;

  /// The app.
  final Widget child;

  /// How long the change to another theme takes; it is immediate by default.
  final Duration duration;

  /// How much space there is in the themes you don't give; null follows the device.
  final RetroDesktopDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `RetroDesktopDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [RetroDesktopTheme] around it.
  final RetroDesktopDevice? device;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final given =
        (wanted == Brightness.dark ? darkTheme : theme) ?? _built(wanted);
    final data = device == null ? given : given.copyWith(device: device);
    // Behaviour follows the host's platform when given one (a preview's), else the one in force above, else the
    // device's.
    return RawPlatformScope(
      platform: platform ?? RawPlatformScope.of(context),
      child: AnimatedRetroDesktopTheme(
        data: data,
        duration: duration,
        child: Builder(
          builder: (context) {
            final colors = RetroDesktopTheme.of(context).colors;
            final ink = retroDesktopDeskInk(colors);
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: retroDesktopStatusBarOver(colors.desktop),
              child: RetroDesktopDesk(
                // Words and icons straight on the desk, with no window round them, take whichever of the window's two
                // extremes reads on it (in light mode the classic desk's indigo is too deep for the ink, so the paper's
                // white); every window, panel and row sets its own again.
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: ink),
                  child: IconTheme.merge(
                    data: IconThemeData(color: ink),
                    // The look's notices stand over the app, above its bars (showRetroDesktopSnackBar).
                    child: RetroDesktopToaster(child: child),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  RetroDesktopThemeData _built(Brightness brightness) {
    final built = RetroDesktopThemeData.fromPalette(
      palette ?? RetroDesktopThemeData.defaultPalette,
      brightness,
    );
    return density == null ? built : built.copyWith(density: density);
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
        DiagnosticsProperty<RetroDesktopThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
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
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        EnumProperty<RetroDesktopDevice>('device', device, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// How the lists of an app scroll: they stop at their end, a mouse can't drag them, and a desktop has a scroll bar.
///
/// [RetroDesktopApp] has it by itself. To hide the scroll bars, give it a copy with `scrollbars: false`.
///
/// ```dart
/// ScrollConfiguration(behavior: const RetroDesktopScrollBehavior(), child: ListView(children: const [Text('Stoner')]))
/// ```
class RetroDesktopScrollBehavior extends ScrollBehavior {
  /// Retro Desktop's scroll behaviour.
  const RetroDesktopScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// An app in Retro Desktop, in place of a `MaterialApp`.
///
/// It brings the themes, the desktop background, toasts, page routes and the components' texts in 30 languages. For an
/// app with Material or Cupertino widgets, use a [RetroDesktopHost]. Put each page into a [RetroDesktopWindow] or a
/// [RetroDesktopSurface]: a text directly on the desktop has another colour.
///
/// ```dart
/// RetroDesktopApp(title: 'Shelf', home: const Center(child: Text('Stoner')))
/// ```
class RetroDesktopApp extends StatefulWidget {
  /// An app with a [Navigator]: [home], [routes] and [onGenerateRoute] are its pages.
  const RetroDesktopApp({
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
    this.platform,
    this.density,
    this.device,
    this.duration = Duration.zero,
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

  /// An app with a router, such as go_router: [routerConfig], or [routerDelegate] with its parser and provider.
  const RetroDesktopApp.router({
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
    this.platform,
    this.density,
    this.device,
    this.duration = Duration.zero,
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

  /// The pages by name, each in a [RetroDesktopPageRoute].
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

  /// Builds what goes around all pages, such as a provider; it can read the theme.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the task switcher; null takes the theme's accent colour.
  final Color? color;

  /// The light theme; null makes it from [palette].
  final RetroDesktopThemeData? theme;

  /// The dark theme; null makes it from [palette].
  final RetroDesktopThemeData? darkTheme;

  /// The palette of the themes you don't give; null takes [RetroDesktopThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The platform the components behave like; null takes the device's.
  final TargetPlatform? platform;

  /// How much space there is in the themes you don't give; null follows the device.
  final RetroDesktopDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `RetroDesktopDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [RetroDesktopTheme] around it.
  final RetroDesktopDevice? device;

  /// How long the change to another theme takes; it is immediate by default.
  final Duration duration;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// The texts of the app and of other packages. Those of Retro Desktop and ui_core are added to them.
  ///
  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// As [WidgetsApp.localeResolutionCallback]; [localeListResolutionCallback] is asked first.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app. `RawWidgetsLocalizations.supportedLocales` has the 30 that the components' texts are in.
  ///
  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Whether to show Flutter's performance overlay.
  final bool showPerformanceOverlay;

  /// Whether to show what a screen reader reads.
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How the app scrolls; null takes [RetroDesktopScrollBehavior].
  final ScrollBehavior? scrollBehavior;

  @override
  State<RetroDesktopApp> createState() => _RetroDesktopAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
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
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      )
      ..add(
        EnumProperty<RetroDesktopDevice>('device', device, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: Duration.zero,
        ),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null))
      ..add(
        DiagnosticsProperty<ScrollBehavior>(
          'scrollBehavior',
          scrollBehavior,
          defaultValue: null,
        ),
      )
      // What it hands WidgetsApp, as WidgetsApp would describe it.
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
      ..add(
        ObjectFlagProperty<GenerateAppTitle>.has(
          'onGenerateTitle',
          onGenerateTitle,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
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
          ifFalse: 'no checked mode banner',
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
      );
  }
}

class _RetroDesktopAppState extends State<RetroDesktopApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  // The app's delegates first (the first of a type is the one loaded), then ui_core's words (Flutter's widget words
  // among them, in the locale's direction) and the look's dates and numbers.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
    RetroDesktopLocalizations.delegate,
  ];

  Color get _color =>
      widget.color ??
      (widget.theme ??
              RetroDesktopThemeData.fromPalette(
                widget.palette ?? RetroDesktopThemeData.defaultPalette,
                Brightness.light,
              ))
          .colors
          .highlight;

  Widget _host(BuildContext context, Widget? child) {
    final own = widget.builder;
    final page = child ?? const SizedBox.shrink();
    return RetroDesktopHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      platform: widget.platform,
      density: widget.density,
      device: widget.device,
      duration: widget.duration,
      child: FocusTraversalGroup(
        policy: _order,
        child: own == null
            ? page
            : Builder(builder: (context) => own(context, page)),
      ),
    );
  }

  // A page the navigator builds (home, a named route): the look's.
  PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
      RetroDesktopPageRoute<T>(settings: settings, builder: builder);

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
      behavior: widget.scrollBehavior ?? const RetroDesktopScrollBehavior(),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}
