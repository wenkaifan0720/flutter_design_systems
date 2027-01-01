import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'first_use.dart';
import 'page_route.dart';
import 'parts/message.dart';
import 'parts/modal.dart';
import 'parts/page_order.dart';
import 'parts/scroll_behavior.dart';
import 'theme/metrics.dart' show AntDevice;
import 'theme/resolve.dart' show antOn;
import 'theme/theme.dart';

/// An app with the Ant Design theme: a [WidgetsApp] with light and dark mode,
/// page transitions and messages.
///
/// ```dart
/// void main() => runApp(
///   const AntApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class AntApp extends StatefulWidget {
  /// An app that starts with [home].
  const AntApp({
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
    this.scrollBehavior = const AntScrollBehavior(),
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages come from a router: give [routerConfig], or
  /// [routerDelegate] and what it needs.
  const AntApp.router({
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
    this.scrollBehavior = const AntScrollBehavior(),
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

  /// The app's colour for the system; white when null.
  final Color? color;

  /// The light theme; [AntThemeData.light] when null.
  final AntThemeData? theme;

  /// The dark theme; [AntThemeData.dark] when null.
  final AntThemeData? darkTheme;

  /// The device whose components are shown, in both themes: a desktop's, a
  /// tablet's or a phone's. `AntDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme, or else a phone's in a window
  /// narrower than 600 and a desktop's in a wider one.
  ///
  /// For a part of a page put an [AntTheme] around it, with `device` in its
  /// theme.
  final AntDevice? device;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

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
  State<AntApp> createState() => _AntAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(EnumProperty<AntDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _AntAppState extends State<AntApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return AntHost(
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
    final color = widget.color ?? const Color(0xFFFFFFFF);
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
          AntPageRoute<T>(settings: settings, builder: builder),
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

/// Gives an app that isn't an [AntApp] what it needs for these components: the
/// theme, the background, messages and the scroll bar.
///
/// Put it around every page, in the app's `builder`.
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFFFFFFFF),
///   localizationsDelegates: RawWidgetsLocalizations.delegates,
///   pageRouteBuilder: <T>(settings, builder) =>
///       AntPageRoute<T>(settings: settings, builder: builder),
///   builder: (context, page) => AntHost(child: page!),
///   home: const Today(),
/// )
/// ```
///
/// The texts in components are in the app's language when the app has
/// [RawWidgetsLocalizations.delegates], and English without it.
///
/// {@category App}
class AntHost extends StatefulWidget {
  /// Gives [child] what the components need.
  const AntHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.device,
    this.brightness,
    this.scrollBehavior = const AntScrollBehavior(),
  });

  /// The app's pages.
  final Widget child;

  /// The light theme; [AntThemeData.light] when null.
  final AntThemeData? theme;

  /// The dark theme; [AntThemeData.dark] when null.
  final AntThemeData? darkTheme;

  /// The device whose components are shown, in both themes: a desktop's, a
  /// tablet's or a phone's. `AntDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme, or else a phone's in a window
  /// narrower than 600 and a desktop's in a wider one.
  ///
  /// For a part of a page put an [AntTheme] around it, with `device` in its
  /// theme.
  final AntDevice? device;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// How the scroll views in the app scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<AntHost> createState() => _AntHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _AntHostState extends State<AntHost> {
  // Tab brings the control it goes to into view, whichever way that is.
  final FocusTraversalPolicy _order = AntTraversalPolicy();

  AntThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data = wanted == Brightness.dark
        ? widget.darkTheme ?? AntThemeData.dark()
        : widget.theme ?? AntThemeData.light();
    final device = widget.device;
    return device == null ? data : antOn(data, device);
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeIn(context);
    return RawGradientHost(
      child: ScrollConfiguration(
        behavior: widget.scrollBehavior,
        child: AntTheme(
          data: data,
          // The signs of a phone's status bar stand out from the page.
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: const Color(0x00000000),
              statusBarBrightness: data.colors.brightness,
              statusBarIconBrightness: data.colors.isDark
                  ? Brightness.light
                  : Brightness.dark,
            ),
            child: ColoredBox(
              color: data.colors.layout,
              child: RawDrawAhead(
                pieces: antDrawnAhead,
                windowPieces: antDrawnOnWindow,
                child: AntMessenger(
                  child: AntPressPlace(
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
      ),
    );
  }
}
