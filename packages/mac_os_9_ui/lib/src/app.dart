import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'page_route.dart';
import 'parts/scroll_behavior.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/device.dart';
import 'theme/theme.dart';

/// An app with the package's theme: a [WidgetsApp] with its pages, its scroll bars
/// and its background.
///
/// ```dart
/// void main() => runApp(const MacOs9App(title: 'Books', home: BooksPage()));
/// ```
///
/// {@category App}
class MacOs9App extends StatefulWidget {
  /// An app that starts with [home].
  const MacOs9App({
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
    this.brightness,
    this.device,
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
    this.scrollBehavior = const MacOs9ScrollBehavior(),
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages come from a router: give [routerConfig], or
  /// [routerDelegate] and what it needs.
  const MacOs9App.router({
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
    this.brightness,
    this.device,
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
    this.scrollBehavior = const MacOs9ScrollBehavior(),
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

  /// The pages by their name.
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

  /// Builds something around every page, inside the theme.
  final TransitionBuilder? builder;

  /// The name of the app, for the system.
  final String title;

  /// The name of the app in its language, instead of [title].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour for the system; that of a window when null.
  final Color? color;

  /// The theme in light mode; [MacOs9ThemeData.light] when null.
  final MacOs9ThemeData? theme;

  /// The theme in dark mode; [theme] with [MacOs9Colors.dark] and its own accent
  /// when null.
  final MacOs9ThemeData? darkTheme;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. When null, it is that of the theme, or the one that the app
  /// runs on.
  ///
  /// For a part of a page, set `device` in the theme of a [MacOs9Theme] around it.
  final MacOs9Device? device;

  /// The language; the device's when null.
  final Locale? locale;

  /// The app's own translations, used before those of ui_core.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// As [WidgetsApp.localeListResolutionCallback].
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// As [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app.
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

  /// How the scroll views in the app scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<MacOs9App> createState() => _MacOs9AppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<MacOs9Device>('device', device, defaultValue: null));
  }
}

class _MacOs9AppState extends State<MacOs9App> {
  final HeroController _heroes = HeroController();
  final GlobalKey _pages = GlobalKey();
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return MacOs9Host(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      device: widget.device,
      scrollBehavior: widget.scrollBehavior,
      // Tab brings a control into view also where it goes back up the page.
      child: FocusTraversalGroup(
        policy: _order,
        child: builder == null
            ? child ?? const SizedBox()
            : Builder(
                builder: (context) => builder(
                  context,
                  child == null
                      ? null
                      : Builder(builder: (c) => _inSize(c, child)),
                ),
              ),
      ),
    );
  }

  // The pages in a text size that the builder has set, as an app with a setting
  // of its own does.
  Widget _inSize(BuildContext context, Widget child) {
    final pages = KeyedSubtree(key: _pages, child: child);
    return MediaQuery.textScalerOf(context) == TextScaler.noScaling
        ? pages
        : MacOs9Theme(data: MacOs9Theme.of(context), child: pages);
  }

  @override
  Widget build(BuildContext context) =>
      HeroControllerScope(controller: _heroes, child: _app());

  Widget _app() {
    final delegates = [
      ...?widget.localizationsDelegates,
      ...RawWidgetsLocalizations.delegates,
    ];
    final color = widget.color ?? const MacOs9Colors.light().face;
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
          MacOs9PageRoute<T>(settings: settings, builder: builder),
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

/// Gives an app that isn't a [MacOs9App] what it needs for these components:
/// the theme, the background, the scroll bars and a [MacOs9Toaster].
///
/// Put it around every page, in the app's `builder`.
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFFC0C0C0),
///   localizationsDelegates: RawWidgetsLocalizations.delegates,
///   pageRouteBuilder: <T>(settings, builder) =>
///       MacOs9PageRoute<T>(settings: settings, builder: builder),
///   builder: (context, page) => MacOs9Host(child: page!),
///   home: const Today(),
/// )
/// ```
///
/// The texts in components are in the app's language when the app has
/// [RawWidgetsLocalizations.delegates], and English without it.
///
/// {@category App}
class MacOs9Host extends StatelessWidget {
  /// Gives [child] what the components need.
  const MacOs9Host({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
    this.scrollBehavior = const MacOs9ScrollBehavior(),
  });

  /// The app's pages.
  final Widget child;

  /// The theme in light mode; [MacOs9ThemeData.light] when null.
  final MacOs9ThemeData? theme;

  /// The theme in dark mode; [theme] with [MacOs9Colors.dark] and its own accent
  /// when null.
  final MacOs9ThemeData? darkTheme;

  /// Whether it is light or dark; null follows the device.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes. When null, it is
  /// that of the theme, or the one that the app runs on.
  final MacOs9Device? device;

  /// How the scroll views in the app scroll.
  final ScrollBehavior scrollBehavior;

  @override
  Widget build(BuildContext context) {
    final light = theme ?? MacOs9ThemeData.light();
    final data =
        (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark
        ? darkTheme ??
              light.copyWith(
                colors: MacOs9Colors.dark(accent: light.colors.accent),
              )
        : light;
    return ScrollConfiguration(
      behavior: scrollBehavior,
      child: MacOs9Theme(
        data: device == null ? data : data.copyWith(device: device),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: _statusBarOver(data.colors.face),
          child: ColoredBox(
            color: data.colors.face,
            child: MacOs9Toaster(child: child),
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
