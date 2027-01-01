/// [CyberdeckApp], the app widget, and [CyberdeckHost], for an app with another
/// one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'fonts.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// The theme of Cyberpunk in light and dark mode, and its toasts, for an app
/// that needs another app widget. Put it into the `builder` of that widget. A
/// [CyberdeckApp] has one already.
///
/// ```dart
/// MaterialApp(builder: (context, child) => CyberdeckHost(child: child!))
/// ```
class CyberdeckHost extends StatelessWidget {
  /// Cyberpunk for [child].
  const CyberdeckHost({
    super.key,
    required this.child,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
    this.effects = CyberdeckEffects.full,
  });

  /// The app.
  final Widget child;

  /// The palette of both themes; null takes
  /// [CyberdeckThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// The light theme; null takes that of the [palette].
  final CyberdeckThemeData? theme;

  /// The dark theme; null takes that of the [palette].
  final CyberdeckThemeData? darkTheme;

  /// Whether it is light or dark; null follows the device.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `CyberdeckDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [CyberdeckTheme] around it.
  final CyberdeckDevice? device;

  /// The decorations of the themes that are made from the [palette].
  final CyberdeckEffects effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final given =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        CyberdeckThemeData.fromPalette(
          palette ?? CyberdeckThemeData.defaultPalette,
          wanted,
          effects: effects,
        );
    final data = device == null ? given : given.copyWith(device: device);
    return RawGradientHost(
      child: AnimatedCyberdeckTheme(
        data: data,
        // The look's ground under every page, so a page that paints none (a
        // bare Text, a route mid-transition) reads on it, not on the window's
        // black.
        child: Builder(
          builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(CyberdeckTheme.of(context).colors.background),
            child: ColoredBox(
              color: CyberdeckTheme.of(context).colors.background,
              child: CyberdeckToaster(child: child),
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
      ..add(EnumProperty<CyberdeckDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckEffects>(
          'effects',
          effects,
          defaultValue: CyberdeckEffects.full,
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

/// An app in Cyberpunk, with light and dark mode, its pages and its toasts. It
/// needs no `MaterialApp` and no `CupertinoApp`.
///
/// Its components are in the languages of ui_core. If you use Material or
/// Cupertino widgets too, add their delegates to [localizationsDelegates].
/// [CyberdeckApp.router] takes a router in place of [home] and [routes]. Only a
/// widget test has to load the fonts, with [cyberdeckLoadFonts].
///
/// ```dart
/// CyberdeckApp(title: 'Shelf', home: const Text('Shelf'))
/// ```
class CyberdeckApp extends StatefulWidget {
  /// An app that starts with [home], and opens the pages of [routes] and
  /// [onGenerateRoute] by their names.
  const CyberdeckApp({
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
    this.device,
    this.effects = CyberdeckEffects.full,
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

  /// An app whose pages come from a router, given as [routerConfig] or as
  /// [routerDelegate].
  const CyberdeckApp.router({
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
    this.device,
    this.effects = CyberdeckEffects.full,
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

  /// The key of the app's [Navigator], for opening a page from outside.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The pages by their names.
  final Map<String, WidgetBuilder>? routes;

  /// The name of the first page.
  final String? initialRoute;

  /// Builds a page whose name isn't in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds the first pages from [initialRoute].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds a page for a name that nothing else knows.
  final RouteFactory? onUnknownRoute;

  /// Called when it changes whether the app can go back.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// Observers of the app's [Navigator].
  final List<NavigatorObserver>? navigatorObservers;

  /// Builds what is around every page. [CyberdeckTheme] is available in it.
  final TransitionBuilder? builder;

  /// The app's name for the system, such as in the list of open apps.
  final String? title;

  /// The app's name in the app's language, in place of [title].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour for the system; null takes [CyberdeckColors.fill].
  final Color? color;

  /// The light theme; null takes that of the [palette].
  final CyberdeckThemeData? theme;

  /// The dark theme; null takes that of the [palette].
  final CyberdeckThemeData? darkTheme;

  /// The palette of both themes; null takes
  /// [CyberdeckThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Whether the app is light or dark; null follows the device.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `CyberdeckDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [CyberdeckTheme] around it.
  final CyberdeckDevice? device;

  /// The decorations of the themes that are made from the [palette].
  final CyberdeckEffects effects;

  /// The language; null takes the device's, if it is one of [supportedLocales].
  final Locale? locale;

  /// The app's texts. They come before those of Cyberpunk.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Chooses the language from those of the device.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the language from the first one of the device.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app has.
  final Iterable<Locale> supportedLocales;

  /// Whether the performance overlay is shown.
  final bool showPerformanceOverlay;

  /// Whether the semantics are shown in place of the app.
  final bool showSemanticsDebugger;

  /// Whether the debug banner is shown in a debug build.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts, in place of [WidgetsApp.defaultShortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions, in place of [WidgetsApp.defaultActions].
  final Map<Type, Action<Intent>>? actions;

  /// The id for restoring the state of the app.
  final String? restorationScopeId;

  /// How scroll views scroll; null has a thin scroll bar on a desktop, and
  /// stretches at the ends on Android.
  final ScrollBehavior? scrollBehavior;

  /// As [WidgetsApp.routeInformationProvider].
  final RouteInformationProvider? routeInformationProvider;

  /// As [WidgetsApp.routeInformationParser].
  final RouteInformationParser<Object>? routeInformationParser;

  /// As [WidgetsApp.routerDelegate].
  final RouterDelegate<Object>? routerDelegate;

  /// As [WidgetsApp.backButtonDispatcher].
  final BackButtonDispatcher? backButtonDispatcher;

  /// The router with all its settings.
  final RouterConfig<Object>? routerConfig;

  @override
  State<CyberdeckApp> createState() => _CyberdeckAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<CyberdeckThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckThemeData>(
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
      ..add(EnumProperty<CyberdeckDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null));
  }
}

class _CyberdeckAppState extends State<CyberdeckApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

  final HeroController _heroController = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  // The app's delegates first (the first of a type is the one loaded), then
  // ui_core's words and Flutter's widget words, both in ui_core's languages.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return CyberdeckHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      device: widget.device,
      effects: widget.effects,
      child: FocusTraversalGroup(
        policy: _order,
        child: builder == null
            ? child ?? const SizedBox.shrink()
            : Builder(builder: (context) => builder(context, child)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? widget.darkTheme : widget.theme) ??
        CyberdeckThemeData.fromPalette(
          widget.palette ?? CyberdeckThemeData.defaultPalette,
          wanted,
          effects: widget.effects,
        );
    final color = widget.color ?? data.colors.fill;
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
            textStyle: data.textTheme.body,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeResolutionCallback: widget.localeResolutionCallback,
            localeListResolutionCallback: widget.localeListResolutionCallback,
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
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => CyberdeckPageRoute<T>(settings: settings, builder: builder),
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
            textStyle: data.textTheme.body,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeResolutionCallback: widget.localeResolutionCallback,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
    return ScrollConfiguration(
      behavior: widget.scrollBehavior ?? const _CyberdeckScrollBehavior(),
      child: HeroControllerScope(controller: _heroController, child: app),
    );
  }
}

// A list's end stretches on Android, as Material's does; nothing glows. On a
// desktop a scroll view takes Cyberdeck's bar: a flat, square block in the
// frame's ink, the thumb of a [CyberdeckScrollArea] without its well.
class _CyberdeckScrollBehavior extends ScrollBehavior {
  const _CyberdeckScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final controller = details.controller;
    if (controller == null) return child;
    switch (getPlatform(context)) {
      case TargetPlatform.linux ||
          TargetPlatform.macOS ||
          TargetPlatform.windows:
        final c = CyberdeckTheme.of(context).colors;
        return RawScrollbar(
          controller: controller,
          thumbColor: c.edge,
          thickness: 6,
          radius: Radius.zero,
          minThumbLength: 24,
          child: child,
        );
      case TargetPlatform.android ||
          TargetPlatform.fuchsia ||
          TargetPlatform.iOS:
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
