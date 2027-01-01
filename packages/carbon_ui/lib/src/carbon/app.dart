/// An app with Carbon, and Carbon set up in another app.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// An app with Carbon, as `CupertinoApp` is one with Cupertino. It sets up the
/// theme, light and dark, the pages, the scrolling and the toasts.
///
/// An app that keeps its `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts a
/// [CarbonHost] in its `builder:` instead. Material or Cupertino widgets in a
/// [CarbonApp] need their delegates in [localizationsDelegates].
///
/// ```dart
/// CarbonApp(home: const CarbonScreen(topBar: CarbonAppBar(title: Text('Books')), body: CarbonListTile(title: Text('Stoner'))))
/// ```
///
/// {@category Shell and navigation}
class CarbonApp extends StatefulWidget {
  /// An app with a [Navigator], for [home], [routes] and [onGenerateRoute].
  const CarbonApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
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

  /// An app with a [Router], such as go_router. Give it a [routerConfig] or a
  /// [routerDelegate]; [CarbonPage] is a page with Carbon's transition.
  const CarbonApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
    this.onNavigationNotification,
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.color,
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
       navigatorObservers = null,
       navigatorKey = null,
       onGenerateRoute = null,
       home = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       routes = null,
       initialRoute = null;

  /// {@macro flutter.widgets.widgetsApp.navigatorKey}
  final GlobalKey<NavigatorState>? navigatorKey;

  /// {@macro flutter.widgets.widgetsApp.home}
  final Widget? home;

  /// The theme in light mode; [CarbonThemeData.light] when null.
  final CarbonThemeData? theme;

  /// The theme in dark mode; [CarbonThemeData.dark] when null.
  final CarbonThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `CarbonDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [CarbonTheme] around it.
  final CarbonDevice? device;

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

  /// Wraps all pages, below the theme.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the list of open apps; the light theme's
  /// [CarbonColors.interactive] when null.
  final Color? color;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// {@macro flutter.widgets.LocaleResolutionCallback}
  final LocaleResolutionCallback? localeResolutionCallback;

  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Turns on a performance overlay.
  final bool showPerformanceOverlay;

  /// Turns on an overlay that shows the accessibility information the
  /// framework reports.
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How scroll views behave; [CarbonScrollBehavior] when null.
  final ScrollBehavior? scrollBehavior;

  @override
  State<CarbonApp> createState() => _CarbonAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<CarbonThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CarbonThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<CarbonDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _CarbonAppState extends State<CarbonApp> {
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

  // The app's delegates first (the first of a type is the one loaded), then
  // ui_core's words and Flutter's widget words, both in ui_core's languages.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Color get _color =>
      widget.color ??
      widget.theme?.colors.interactive ??
      CarbonColors.light.interactive;

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    final app = child ?? const SizedBox.shrink();
    return CarbonHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      device: widget.device,
      child: FocusTraversalGroup(
        policy: _order,
        child: builder == null
            ? app
            : Builder(builder: (context) => builder(context, child)),
      ),
    );
  }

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
            pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder page) =>
                CarbonPageRoute<T>(settings: settings, builder: page),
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
      behavior: widget.scrollBehavior ?? const CarbonScrollBehavior(),
      child: _AppScroll(
        child: HeroControllerScope(controller: _heroes, child: app),
      ),
    );
  }
}

// Marks a CarbonApp's scroll behaviour, so its host leaves it standing.
class _AppScroll extends InheritedWidget {
  const _AppScroll({required super.child});

  @override
  bool updateShouldNotify(_AppScroll old) => false;
}

/// How scrolling looks: a thin scroll bar on a desktop, and Android's stretch.
/// [CarbonApp] and [CarbonHost] set it.
///
/// ```dart
/// CarbonApp(scrollBehavior: const CarbonScrollBehavior(), home: const CarbonScreen(topBar: CarbonAppBar(title: Text('Notes')), body: SizedBox()))
/// ```
///
/// {@category Shell and navigation}
class CarbonScrollBehavior extends ScrollBehavior {
  /// Carbon's scroll behaviour.
  const CarbonScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) == Axis.horizontal) {
      return child;
    }
    switch (getPlatform(context)) {
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        final theme = CarbonTheme.of(context);
        return RawScrollbar(
          controller: details.controller,
          thickness: 4,
          mainAxisMargin: 2,
          crossAxisMargin: 2,
          thumbColor: theme.colors.textPlaceholder,
          radius: Radius.zero,
          child: child,
        );
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.iOS:
        return child;
    }
  }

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

/// Sets up Carbon in an app: the theme, the background, the toasts and the
/// status bar. Put it in the `builder:` of a `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp`; a [CarbonApp] has it already.
///
/// It follows the platform's light or dark mode unless [brightness] is set.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF2453C0), builder: (context, child) => CarbonHost(child: child!), home: const CarbonScreen(topBar: CarbonAppBar(title: Text('Books')), body: SizedBox()))
/// ```
///
/// {@category Shell and navigation}
class CarbonHost extends StatelessWidget {
  /// Sets up Carbon for [child].
  const CarbonHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
  });

  /// The app's navigator, as the `builder:` passes it.
  final Widget child;

  /// The theme in light mode; [CarbonThemeData.light] when null.
  final CarbonThemeData? theme;

  /// The theme in dark mode; [CarbonThemeData.dark] when null.
  final CarbonThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `CarbonDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [CarbonTheme] around it.
  final CarbonDevice? device;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final given =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        CarbonThemeData.of(wanted);
    final data = device == null ? given : given.copyWith(device: device);
    final themed = AnimatedCarbonTheme(
      data: data,
      child: Builder(
        builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: _statusBarOver(CarbonTheme.of(context).colors.background),
          child: ColoredBox(
            color: CarbonTheme.of(context).colors.background,
            child: CarbonToaster(child: child),
          ),
        ),
      ),
    );
    // Under CarbonApp its scroll behaviour stands (Carbon's, or the app's
    // own); under another app (MaterialApp's builder) the host gives every
    // scroll view Carbon's thumb, never the app's bar beside it.
    if (context.getInheritedWidgetOfExactType<_AppScroll>() != null) {
      return themed;
    }
    return ScrollConfiguration(
      behavior: const CarbonScrollBehavior(),
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Brightness>(
        'brightness',
        brightness,
        defaultValue: null,
      ),
    );
  }
}

// The phone's status bar over [ground]: light signs over a dark page, dark
// ones over a light page.
SystemUiOverlayStyle _statusBarOver(Color ground) {
  final light = ground.computeLuminance() > .18;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: light ? Brightness.light : Brightness.dark,
    statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  );
}
