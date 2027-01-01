import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'first_use.dart';
import 'page_route.dart';
import 'parts/page_order.dart';
import 'parts/scroll_behavior.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/shape.dart';
import 'theme/theme.dart';

/// An app in Nothing OS, with light and dark mode, its pages and its toasts.
///
/// ```dart
/// void main() => runApp(
///   const NothingApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class NothingApp extends StatefulWidget {
  /// An app that opens on [home].
  const NothingApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.onNavigationNotification,
    this.navigatorObservers = const [],
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.device,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const [Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const NothingScrollBehavior(),
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages a router chooses: [routerConfig], or a
  /// [routerDelegate] with what it needs.
  const NothingApp.router({
    super.key,
    this.routerConfig,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.onNavigationNotification,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.device,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const [Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const NothingScrollBehavior(),
  }) : assert(
         routerConfig != null || routerDelegate != null,
         'a router needs a routerConfig or a routerDelegate',
       ),
       navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = const [];

  /// As [WidgetsApp.navigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The pages by name.
  final Map<String, WidgetBuilder> routes;

  /// The name of the first page.
  final String? initialRoute;

  /// As [WidgetsApp.onGenerateRoute].
  final RouteFactory? onGenerateRoute;

  /// As [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// As [WidgetsApp.onUnknownRoute].
  final RouteFactory? onUnknownRoute;

  /// As [WidgetsApp.onNavigationNotification].
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// As [WidgetsApp.navigatorObservers].
  final List<NavigatorObserver> navigatorObservers;

  /// As [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// As [WidgetsApp.routeInformationProvider].
  final RouteInformationProvider? routeInformationProvider;

  /// As [WidgetsApp.routeInformationParser].
  final RouteInformationParser<Object>? routeInformationParser;

  /// As [WidgetsApp.routerDelegate].
  final RouterDelegate<Object>? routerDelegate;

  /// As [WidgetsApp.backButtonDispatcher].
  final BackButtonDispatcher? backButtonDispatcher;

  /// Builds what is around every page, inside the theme.
  final TransitionBuilder? builder;

  /// The app's name for the system, such as in the list of open apps.
  final String title;

  /// The app's name in the app's language, in place of [title].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour for the system; null takes the page's in light mode.
  final Color? color;

  /// The light theme; null takes [NothingThemeData.light].
  final NothingThemeData? theme;

  /// The dark theme; null takes [NothingThemeData.dark].
  final NothingThemeData? darkTheme;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `NothingDevice.adaptive(context)` is the one that the
  /// app runs on. When null, it is that of the theme.
  ///
  /// For a part of a page put a [NothingTheme] around it, with `device` in its
  /// theme.
  final NothingDevice? device;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The language; null takes the device's.
  final Locale? locale;

  /// The texts of the app, before ui_core's.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// As [WidgetsApp.localeListResolutionCallback].
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// As [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app has.
  final Iterable<Locale> supportedLocales;

  /// As [WidgetsApp.showPerformanceOverlay].
  final bool showPerformanceOverlay;

  /// As [WidgetsApp.showSemanticsDebugger].
  final bool showSemanticsDebugger;

  /// As [WidgetsApp.debugShowCheckedModeBanner].
  final bool debugShowCheckedModeBanner;

  /// As [WidgetsApp.shortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// As [WidgetsApp.actions].
  final Map<Type, Action<Intent>>? actions;

  /// As [WidgetsApp.restorationScopeId].
  final String? restorationScopeId;

  /// How the app's scroll views scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<NothingApp> createState() => _NothingAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(EnumProperty<NothingDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _NothingAppState extends State<NothingApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return NothingHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      device: widget.device,
      brightness: widget.brightness,
      scrollBehavior: widget.scrollBehavior,
      child: builder == null
          ? child ?? const SizedBox()
          : Builder(builder: (context) => builder(context, child)),
    );
  }

  @override
  Widget build(BuildContext context) =>
      HeroControllerScope(controller: _heroes, child: _app());

  Widget _app() {
    final delegates = [
      ...?widget.localizationsDelegates,
      ...RawWidgetsLocalizations.delegates,
    ];
    final color = widget.color ?? NothingColors.light.page;
    if (widget.routerConfig != null || widget.routerDelegate != null) {
      return WidgetsApp.router(
        key: GlobalObjectKey(this),
        routerConfig: widget.routerConfig,
        routeInformationProvider: widget.routeInformationProvider,
        routeInformationParser: widget.routeInformationParser,
        routerDelegate: widget.routerDelegate,
        backButtonDispatcher: widget.backButtonDispatcher,
        onNavigationNotification: widget.onNavigationNotification,
        builder: _host,
        title: widget.title,
        onGenerateTitle: widget.onGenerateTitle,
        color: color,
        locale: widget.locale,
        localizationsDelegates: delegates,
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
    }
    return WidgetsApp(
      key: GlobalObjectKey(this),
      navigatorKey: widget.navigatorKey,
      navigatorObservers: widget.navigatorObservers,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          NothingPageRoute<T>(settings: settings, builder: builder),
      home: widget.home,
      routes: widget.routes,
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
      localizationsDelegates: delegates,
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
  }
}

/// Nothing OS for an app that needs another app widget: its theme, its
/// background, its toasts and its scroll bar. Put one around all pages, in the
/// `builder` of that widget.
///
/// The components are in the app's language if it has
/// [RawWidgetsLocalizations.delegates], and in English otherwise.
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFFF0F0F0),
///   localizationsDelegates: RawWidgetsLocalizations.delegates,
///   pageRouteBuilder: <T>(settings, builder) =>
///       NothingPageRoute<T>(settings: settings, builder: builder),
///   builder: (context, page) => NothingHost(child: page!),
///   home: const Today(),
/// )
/// ```
///
/// {@category App}
class NothingHost extends StatefulWidget {
  /// Nothing OS around [child].
  const NothingHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.device,
    this.brightness,
    this.scrollBehavior = const NothingScrollBehavior(),
  });

  /// The app's pages.
  final Widget child;

  /// The light theme; null takes [NothingThemeData.light].
  final NothingThemeData? theme;

  /// The dark theme; null takes [NothingThemeData.dark].
  final NothingThemeData? darkTheme;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `NothingDevice.adaptive(context)` is the one that the
  /// app runs on. When null, it is that of the theme.
  ///
  /// For a part of a page put a [NothingTheme] around it, with `device` in its
  /// theme.
  final NothingDevice? device;

  /// Whether it is light or dark; null follows the device.
  final Brightness? brightness;

  /// How the scroll views in it scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<NothingHost> createState() => _NothingHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NothingDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _NothingHostState extends State<NothingHost> {
  // Tab brings the control it goes to into view, whichever way that is.
  final FocusTraversalPolicy _order = NothingTraversalPolicy();

  NothingThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data = wanted == Brightness.dark
        ? widget.darkTheme ?? NothingThemeData.dark()
        : widget.theme ?? NothingThemeData.light();
    final device = widget.device;
    return device == null ? data : data.copyWith(device: device);
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeIn(context);
    return RawGradientHost(
      child: ScrollConfiguration(
        behavior: widget.scrollBehavior,
        child: NothingTheme(
          data: data,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(data.colors.page),
            child: RawDrawAhead(
              pieces: nothingDrawnAhead,
              child: RawBackdropScope(
                color: data.colors.page,
                child: NothingToaster(
                  child: FocusTraversalGroup(
                    policy: _order,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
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
