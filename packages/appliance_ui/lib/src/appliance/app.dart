/// [ApplianceApp], for an app in Appliance, and [ApplianceHost], for any other app widget.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'material.dart' show ApplianceSurface, ApplianceSurfaceDecoration;
import 'overlays.dart';
import 'page_transitions.dart';
import 'select.dart' show ApplianceMenuPlate, ApplianceMenuReveal;
import 'theme.dart';

/// Appliance in an app that isn't an [ApplianceApp]: put it in the `builder:`. It brings the theme in light or dark
/// mode and the toasts.
///
/// [palette] gives the colours, unless [light] or [dark] gives a whole theme. A change of the theme moves along, and
/// with Reduce Motion it happens at once.
///
/// ```dart
/// MaterialApp(builder: (context, child) => ApplianceHost(child: child!))
/// ```
class ApplianceHost extends StatelessWidget {
  /// Appliance for [child].
  const ApplianceHost({
    super.key,
    required this.child,
    this.palette,
    this.light,
    this.dark,
    this.brightness,
    this.density,
    this.device,
  });

  /// The app.
  final Widget child;

  /// The colours of the app, for both modes; null uses [ApplianceThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// The theme in light mode; null makes it from [palette].
  final ApplianceThemeData? light;

  /// The theme in dark mode; null makes it from [palette].
  final ApplianceThemeData? dark;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How close the controls are, in both modes; null keeps that of the theme, which follows the platform.
  ///
  /// ```dart
  /// MaterialApp(builder: (context, child) => ApplianceHost(density: RawDensity.compact, child: child!))
  /// ```
  final RawDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `ApplianceDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [ApplianceTheme] around it.
  final ApplianceDevice? device;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final built =
        (wanted == Brightness.dark ? dark : light) ??
        ApplianceThemeData.fromPalette(
          palette ?? ApplianceThemeData.defaultPalette,
          wanted,
        );
    final density = this.density;
    final data = density == null && device == null
        ? built
        : built.copyWith(density: density, device: device);
    return RawGradientHost(
      child: AnimatedApplianceTheme(
        data: data,
        child: Builder(
          builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(ApplianceTheme.of(context).colors.housingTop),
            child: ApplianceToaster(
              child: RawDrawAhead(
                pieces: const [_menuAhead, _sheetAhead],
                child: child,
              ),
            ),
          ),
        ),
      ),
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
      ..add(EnumProperty<ApplianceDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawDensity>('density', density, defaultValue: null),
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

/// An app in Appliance, as `CupertinoApp` is one in Cupertino. It uses [theme] or [darkTheme], or makes them from
/// [palette], as [brightness] or the platform says. It also brings the toasts, page transitions and scroll behaviour.
///
/// The components' own texts are in the user's language. For Material or Cupertino widgets, add their delegates to
/// [localizationsDelegates]. In another app widget, use [ApplianceHost].
///
/// ```dart
/// ApplianceApp(home: const ApplianceScreen(topBar: ApplianceAppBar(title: Text('Kitchen')), body: Text('Kettle')))
/// ```
class ApplianceApp extends StatefulWidget {
  /// An app that begins with [home] or [initialRoute].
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
    this.device,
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

  /// An app with a [Router], as of go_router. Use [AppliancePage] for its pages.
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
    this.device,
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

  /// The named routes, each with Appliance's page transition.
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

  /// Builds what stands over the navigator. [ApplianceTheme.of] and `showApplianceToast` work there.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the task switcher; null uses the accent colour.
  final Color? color;

  /// The theme in light mode; null makes it from [palette].
  final ApplianceThemeData? theme;

  /// The theme in dark mode; null makes it from [palette].
  final ApplianceThemeData? darkTheme;

  /// The colours of the app, for both modes, where [theme] or [darkTheme] is null; null uses
  /// [ApplianceThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How close the controls are, in both modes; null keeps that of the theme.
  final RawDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `ApplianceDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [ApplianceTheme] around it.
  final ApplianceDevice? device;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// The app's own delegates. They come before Appliance's.
  ///
  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the app's language from the first one of the device, as [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app. Appliance's own texts come in those of `RawWidgetsLocalizations.supportedLocales`.
  ///
  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Whether Flutter's performance overlay shows, as [WidgetsApp.showPerformanceOverlay].
  final bool showPerformanceOverlay;

  /// Whether the app shows what a screen reader gets, as [WidgetsApp.showSemanticsDebugger].
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How the app's pages scroll; null uses [ApplianceScrollBehavior].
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
      ..add(EnumProperty<ApplianceDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawDensity>('density', density, defaultValue: null),
      );
  }
}

class _ApplianceAppState extends State<ApplianceApp> {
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

  // The app's delegates first (the first of a type is the one loaded), then
  // ui_core's words and Flutter's widget words, both in ui_core's languages.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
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
      device: widget.device,
      child: FocusTraversalGroup(
        policy: _order,
        child: own == null
            ? app
            : Builder(builder: (context) => own(context, app)),
      ),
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
            (widget.theme?.colors ?? ApplianceColors.light).textMuted,
          ),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}

// A browser compiles a program for each kind of drawing the first time it meets one, and
// the page stops for it. These two would do so as the first menu and the first sheet open.

// A menu as it grows: its corners aren't round then.
Widget _menuAhead(BuildContext context) => const Align(
  alignment: Alignment.topLeft,
  child: ApplianceMenuReveal(
    animation: AlwaysStoppedAnimation(0.5),
    child: ApplianceMenuPlate(child: SizedBox(width: 96, height: 48)),
  ),
);

// The face of a sheet, with round corners only at its top.
Widget _sheetAhead(BuildContext context) {
  final theme = ApplianceTheme.of(context);
  return Align(
    alignment: Alignment.topLeft,
    child: ApplianceSurface(
      decoration: ApplianceSurfaceDecoration(
        top: theme.colors.keyTop,
        bottom: theme.colors.surface,
        lift: 1,
        radius: BorderRadius.vertical(top: Radius.circular(theme.radiusLid)),
        foreground: theme.colors.text,
      ),
      child: const SizedBox(width: 96, height: 96),
    ),
  );
}
