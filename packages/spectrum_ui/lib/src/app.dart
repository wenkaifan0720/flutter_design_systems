import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'first_use.dart';
import 'page_route.dart';
import 'parts/page_order.dart';
import 'parts/scroll_behavior.dart';
import 'parts/toast.dart';
import 'theme/scale.dart';
import 'theme/strong.dart';
import 'theme/theme.dart';

/// An app with the Spectrum theme: a [WidgetsApp] with light and dark mode,
/// page transitions and toasts.
///
/// ```dart
/// void main() => runApp(
///   const SpectrumApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class SpectrumApp extends StatefulWidget {
  /// An app that starts with [home].
  const SpectrumApp({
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
    this.scrollBehavior = const SpectrumScrollBehavior(),
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages come from a router: give [routerConfig], or
  /// [routerDelegate] and what it needs.
  const SpectrumApp.router({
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
    this.scrollBehavior = const SpectrumScrollBehavior(),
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

  /// The light theme; [SpectrumThemeData.light] when null.
  final SpectrumThemeData? theme;

  /// The dark theme; [SpectrumThemeData.dark] when null.
  final SpectrumThemeData? darkTheme;

  /// The device whose sizes the components have, in both themes: a computer's, or
  /// those of a phone and a tablet. `SpectrumDevice.adaptive(context)` is the one
  /// that the app runs on. When null, it is that of the theme.
  ///
  /// For a part of a page put a [SpectrumTheme] around it, with `device` in its
  /// theme.
  final SpectrumDevice? device;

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
  State<SpectrumApp> createState() => _SpectrumAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(EnumProperty<SpectrumDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _SpectrumAppState extends State<SpectrumApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return SpectrumHost(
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
          SpectrumPageRoute<T>(settings: settings, builder: builder),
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

/// Gives an app that isn't a [SpectrumApp] what it needs for these components:
/// the theme, the background, toasts and the scroll bar.
///
/// Put it around every page, in the app's `builder`.
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFFFFFFFF),
///   localizationsDelegates: RawWidgetsLocalizations.delegates,
///   pageRouteBuilder: <T>(settings, builder) =>
///       SpectrumPageRoute<T>(settings: settings, builder: builder),
///   builder: (context, page) => SpectrumHost(child: page!),
///   home: const Today(),
/// )
/// ```
///
/// The texts in components are in the app's language when the app has
/// [RawWidgetsLocalizations.delegates], and English without it.
///
/// {@category App}
class SpectrumHost extends StatefulWidget {
  /// Gives [child] what the components need.
  const SpectrumHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.device,
    this.brightness,
    this.scrollBehavior = const SpectrumScrollBehavior(),
  });

  /// The app's pages.
  final Widget child;

  /// The light theme; [SpectrumThemeData.light] when null.
  final SpectrumThemeData? theme;

  /// The dark theme; [SpectrumThemeData.dark] when null.
  final SpectrumThemeData? darkTheme;

  /// The device whose sizes the components have, in both themes: a computer's, or
  /// those of a phone and a tablet. `SpectrumDevice.adaptive(context)` is the one
  /// that the app runs on. When null, it is that of the theme.
  ///
  /// For a part of a page put a [SpectrumTheme] around it, with `device` in its
  /// theme.
  final SpectrumDevice? device;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// How the scroll views in the app scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<SpectrumHost> createState() => _SpectrumHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _SpectrumHostState extends State<SpectrumHost> {
  // Tab brings the control it goes to into view, whichever way that is.
  final FocusTraversalPolicy _order = SpectrumTraversalPolicy();

  SpectrumThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data = wanted == Brightness.dark
        ? widget.darkTheme ?? SpectrumThemeData.dark()
        : widget.theme ?? SpectrumThemeData.light();
    final device = widget.device;
    return device == null ? data : spectrumAt(data, device.scale);
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeIn(context);
    return ScrollConfiguration(
      behavior: widget.scrollBehavior,
      child: SpectrumTheme(
        data: data,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: _statusBarOver(data.colors.base),
          child: ColoredBox(
            color: data.colors.base,
            child: RawDrawAhead(
              pieces: spectrumDrawnAhead,
              windowPieces: spectrumDrawnAheadOnWindow,
              child: SpectrumToaster(
                child: FocusTraversalGroup(policy: _order, child: widget.child),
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
