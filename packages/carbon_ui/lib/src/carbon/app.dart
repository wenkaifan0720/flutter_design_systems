/// [CarbonApp]: an app in Carbon on Flutter's widgets layer; [CarbonHost]:
/// Carbon installed in one widget, by day or by night.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core/host.dart';

import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// An app in Carbon on Flutter's widgets layer, as `CupertinoApp` is an app
/// in Cupertino: it installs everything an app needs from the look, so
/// nothing else is set up.
///
/// - **The look.** A [CarbonHost] under the navigator: [theme] by day and
///   [darkTheme] by night (Carbon's own inks when null), picked by
///   [brightness] or the device, moving between them on a calm spring,
///   the ground, the words' style and colour, and the toasts.
/// - **Pages.** [home], [routes] and named routes change in Carbon's way
///   ([CarbonPageRoute], iOS's edge swipe included).
/// - **Scrolling.** [CarbonScrollBehavior], unless [scrollBehavior] is given.
/// - **Words.** ui_core's words ([RawWidgetsLocalizations]) in the app's
///   [locale], its reading direction (right to left in Arabic, Hebrew,
///   Persian, Urdu and the other languages written so), and the words a
///   text field's selection menu says. A delegate in
///   [localizationsDelegates] wins over these.
///
/// [CarbonApp.router] takes a [RouterConfig] (go_router's, say), or a
/// [Router]'s delegates, in place of the navigator's routes; a router's
/// pages change in Carbon's way with [CarbonPage].
///
/// ```dart
/// CarbonApp(home: const CarbonScreen(topBar: CarbonAppBar(title: Text('Books')), body: CarbonListTile(title: Text('Stoner'))))
/// ```
///
/// {@category Shell and navigation}
class CarbonApp extends StatefulWidget {
  /// An app whose navigator opens on [home], or on [initialRoute] among
  /// [routes].
  const CarbonApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.theme,
    this.darkTheme,
    this.brightness,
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

  /// An app whose pages a [Router] gives: [routerConfig], or
  /// [routerDelegate] with the parts that go with it.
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

  /// The theme by day; Carbon's own ([CarbonThemeData.light]) when null.
  final CarbonThemeData? theme;

  /// The theme by night; Carbon's own ([CarbonThemeData.dark]) when null.
  final CarbonThemeData? darkTheme;

  /// Day or night, whatever the device says; the device's when null.
  final Brightness? brightness;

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

  /// Wraps the navigator (or the router's pages) under Carbon's host: its
  /// context reads [CarbonTheme].
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's task switcher; the day theme's
  /// accent when null.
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

  /// How the app's scroll views scroll; [CarbonScrollBehavior] when null.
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
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _CarbonAppState extends State<CarbonApp> {
  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's delegates first: the first of a type is the one loaded.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    const _ReadingDirection(),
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
      child: builder == null
          ? app
          : Builder(builder: (context) => builder(context, child)),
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

// The reading direction in the app's language: right to left in the
// languages written so, which Flutter's widgets layer alone reads as left
// to right. An app's own WidgetsLocalizations delegate comes first and wins.
class _ReadingDirection extends LocalizationsDelegate<WidgetsLocalizations> {
  const _ReadingDirection();

  static const _rightToLeft = {
    'ar',
    'ckb',
    'dv',
    'fa',
    'he',
    'iw',
    'ks',
    'ps',
    'sd',
    'ug',
    'ur',
    'yi',
  };

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _rightToLeft.contains(locale.languageCode)
            ? const _RightToLeftWords()
            : const DefaultWidgetsLocalizations(),
      );

  @override
  bool shouldReload(_ReadingDirection old) => false;
}

class _RightToLeftWords extends DefaultWidgetsLocalizations {
  const _RightToLeftWords();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}

/// Carbon's scroll behaviour, the one [CarbonApp] installs (and
/// [CarbonHost] under another app): on a desktop a thin square thumb at a
/// vertical scroll view's edge, on Android the page stretching
/// at its end, elsewhere the platform's own. A `ScrollConfiguration` of the
/// app's own below the host wins.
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

/// Carbon for [child] by the light it is read in: [theme] by day,
/// [darkTheme] by night (the platform's, a preview frame's, or
/// [brightness] when given), each Carbon's own inks when left out, moving
/// between them, with a [CarbonToaster] over it. [CarbonApp] puts it under
/// its navigator; an app on `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp` puts it in their `builder:`.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF2453C0), builder: (context, child) => CarbonHost(child: child!), home: const CarbonScreen(topBar: CarbonAppBar(title: Text('Books')), body: SizedBox()))
/// ```
///
/// {@category Shell and navigation}
class CarbonHost extends StatelessWidget {
  /// Carbon for [child].
  const CarbonHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
  });

  /// The app.
  final Widget child;

  /// The theme by day; Carbon's own ([CarbonThemeData.light]) when null.
  final CarbonThemeData? theme;

  /// The theme by night; Carbon's own ([CarbonThemeData.dark]) when null.
  final CarbonThemeData? darkTheme;

  /// Day or night, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        CarbonThemeData.of(wanted);
    final themed = AnimatedCarbonTheme(
      data: data,
      child: CarbonToaster(child: child),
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
