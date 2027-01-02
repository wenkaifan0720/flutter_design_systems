/// An app in Sketch ([SketchApp]), and Sketch for an app that you already have
/// ([SketchHost]).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'effects.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'pencil.dart';
import 'theme.dart';

/// An app in Sketch, as `CupertinoApp` is one in Cupertino. It uses [theme] or
/// [darkTheme], as [brightness] or the platform says, and brings the
/// background, the toasts, Sketch's page transitions and scrolling, and the
/// texts of its components in the app's [locale].
///
/// [SketchApp.router] is for an app with a router, such as go_router; its pages
/// get Sketch's transitions with [SketchPage].
///
/// If you use Material or Cupertino widgets inside it, add their localizations
/// to [localizationsDelegates].
///
/// ```dart
/// SketchApp(home: const SketchScreen(topBar: SketchAppBar(title: Text('Books')), body: SketchListTile(title: Text('Stoner'))))
/// ```
///
/// {@category Shell and navigation}
class SketchApp extends StatefulWidget {
  /// An app that opens with [home], or with [initialRoute] from [routes].
  const SketchApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
    this.effects,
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

  /// An app whose pages come from a [Router], with a [routerConfig] or a
  /// [routerDelegate].
  const SketchApp.router({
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
    this.effects,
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

  /// The theme in light mode; null uses [SketchThemeData.light].
  final SketchThemeData? theme;

  /// The theme in dark mode; null uses [SketchThemeData.dark].
  final SketchThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `SketchDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [SketchTheme] around it.
  final SketchDevice? device;

  /// The effects in place of those of the themes, such as
  /// [SketchEffects.quiet]; null keeps the themes'.
  final SketchEffects? effects;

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

  /// Builds a widget round all pages, inside [SketchTheme].
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's app switcher; null uses the accent
  /// colour of [theme].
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

  /// How the app's scroll views scroll; null uses [SketchScrollBehavior].
  final ScrollBehavior? scrollBehavior;

  @override
  State<SketchApp> createState() => _SketchAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<SketchThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<SketchDevice>('device', device, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<SketchEffects>(
          'effects',
          effects,
          defaultValue: null,
        ),
      );
  }
}

class _SketchAppState extends State<SketchApp> {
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

  // The app's delegates first: the first of a type is the one loaded.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Color get _color =>
      widget.color ?? widget.theme?.colors.accent ?? SketchColors.light.accent;

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    final app = child ?? const SizedBox.shrink();
    return SketchHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      device: widget.device,
      effects: widget.effects,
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
                SketchPageRoute<T>(settings: settings, builder: page),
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
      behavior: widget.scrollBehavior ?? const SketchScrollBehavior(),
      child: _AppScroll(
        child: HeroControllerScope(controller: _heroes, child: app),
      ),
    );
  }
}

// Marks a SketchApp's scroll behaviour, so its host leaves it standing.
class _AppScroll extends InheritedWidget {
  const _AppScroll({required super.child});

  @override
  bool updateShouldNotify(_AppScroll old) => false;
}

/// How scroll views behave in Sketch; [SketchApp] and [SketchHost] use it. On a
/// desktop they have a thin scroll bar, on Android they stretch at the end, and
/// elsewhere they are the platform's.
///
/// To change it for some pages, put a `ScrollConfiguration` round them.
///
/// ```dart
/// SketchApp(scrollBehavior: const SketchScrollBehavior(), home: const SketchScreen(topBar: SketchAppBar(title: Text('Notes')), body: SizedBox()))
/// ```
///
/// {@category Shell and navigation}
class SketchScrollBehavior extends ScrollBehavior {
  /// Sketch's scroll behaviour.
  const SketchScrollBehavior();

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
        final theme = SketchTheme.of(context);
        return RawScrollbar(
          controller: details.controller,
          thickness: 6,
          // Clear of a pencil edge the scroll view runs up to (a menu's, a
          // sheet's): the line and its wobble take about 3 px.
          mainAxisMargin: 4,
          crossAxisMargin: 4,
          thumbColor: theme.colors.disabledLine,
          shape: _HandThumb(theme.effects.line),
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

// A scroll thumb's pill laid by hand: paper with no line, its long sides
// wandering a little; a true pill when the wobble is off.
class _HandThumb extends OutlinedBorder {
  const _HandThumb(this.roughness);

  final double roughness;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  _HandThumb copyWith({BorderSide? side}) => this;

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final pill = RRect.fromRectAndRadius(
      Offset.zero & rect.size,
      Radius.circular(rect.shortestSide / 2),
    );
    if (roughness <= 0 || rect.isEmpty) {
      return Path()..addRRect(pill.shift(rect.topLeft));
    }
    final fill = Path();
    SketchPencil.loop(
      0x7468,
      pill,
      wobble:
          math.min(1.2, SketchMetrics.wobbleShare * rect.shortestSide * 4) *
          roughness,
      over: 0,
      fill: fill,
    );
    return fill.shift(rect.topLeft);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  bool operator ==(Object other) =>
      other is _HandThumb && other.roughness == roughness;

  @override
  int get hashCode => roughness.hashCode;
}

/// Gives an app Sketch's theme, background and toasts. [SketchApp] has it
/// already; in a `MaterialApp`, `CupertinoApp` or `WidgetsApp`, return it from
/// the app's `builder`.
///
/// It uses [theme] or [darkTheme], as [brightness] or the platform says.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF2453C0), builder: (context, child) => SketchHost(child: child!), home: const SketchScreen(topBar: SketchAppBar(title: Text('Books')), body: SizedBox()))
/// ```
///
/// {@category Shell and navigation}
class SketchHost extends StatelessWidget {
  /// Sketch for [child].
  const SketchHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The theme in light mode; null uses [SketchThemeData.light].
  final SketchThemeData? theme;

  /// The theme in dark mode; null uses [SketchThemeData.dark].
  final SketchThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `SketchDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [SketchTheme] around it.
  final SketchDevice? device;

  /// The effects in place of those of the theme, such as [SketchEffects.quiet];
  /// null keeps the theme's.
  final SketchEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        SketchThemeData.of(wanted);
    final fx = effects;
    final shown = fx == null && device == null
        ? data
        : data.copyWith(effects: fx, device: device);
    final themed = AnimatedSketchTheme(
      data: shown,
      child: Builder(
        builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: _statusBarOver(SketchTheme.of(context).colors.paper),
          child: ColoredBox(
            color: SketchTheme.of(context).colors.paper,
            child: SketchToaster(child: child),
          ),
        ),
      ),
    );
    // Under SketchApp its scroll behaviour stands (Sketch's, or the app's
    // own); under another app (MaterialApp's builder) the host gives every
    // scroll view Sketch's thumb, never the app's bar beside it.
    if (context.getInheritedWidgetOfExactType<_AppScroll>() != null) {
      return themed;
    }
    return ScrollConfiguration(
      behavior: const SketchScrollBehavior(),
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SketchDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchEffects>(
          'effects',
          effects,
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
