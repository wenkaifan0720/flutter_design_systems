/// [SketchApp]: an app in Sketch on Flutter's widgets layer; [SketchHost]:
/// Sketch installed in one widget, in light or dark mode.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'effects.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'pencil.dart';
import 'theme.dart';

import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;

/// An app in Sketch on Flutter's widgets layer, as `CupertinoApp` is an app
/// in Cupertino: it installs everything an app needs from the look, so
/// nothing else is set up.
///
/// - **The look.** A [SketchHost] under the navigator: [theme] in light mode and
///   [darkTheme] in dark mode (Sketch's own colours when null), picked by
///   [brightness] or the device, moving between them on a calm spring,
///   [effects] over either, the paper, the text's style and colour, and
///   the toasts.
/// - **Pages.** [home], [routes] and named routes change in Sketch's way
///   ([SketchPageRoute], iOS's edge swipe included).
/// - **Scrolling.** [SketchScrollBehavior], unless [scrollBehavior] is given.
/// - **Labels.** ui_core's localizations ([RawWidgetsLocalizations]) in the app's
///   [locale], its reading direction (right to left in Arabic, Hebrew,
///   Persian, Urdu and the other languages written so), and the text a
///   text field's selection menu says; until 5.0, Material's and
///   Cupertino's English words for the app's own Material or Cupertino
///   widgets (5.0 leaves them to the app's delegates). A delegate in
///   [localizationsDelegates] wins over these.
///
/// [SketchApp.router] takes a [RouterConfig] (go_router's, say), or a
/// [Router]'s delegates, in place of the navigator's routes; a router's
/// pages change in Sketch's way with [SketchPage].
///
/// ```dart
/// SketchApp(home: const SketchScreen(topBar: SketchAppBar(title: Text('Books')), body: SketchListTile(title: Text('Stoner'))))
/// ```
///
/// {@category Shell and navigation}
class SketchApp extends StatefulWidget {
  /// An app whose navigator opens on [home], or on [initialRoute] among
  /// [routes].
  const SketchApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.theme,
    this.darkTheme,
    this.brightness,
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

  /// An app whose pages a [Router] gives: [routerConfig], or
  /// [routerDelegate] with the parts that go with it.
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

  /// The theme in light mode; Sketch's own ([SketchThemeData.light]) when null.
  final SketchThemeData? theme;

  /// The theme in dark mode; Sketch's own ([SketchThemeData.dark]) when null.
  final SketchThemeData? darkTheme;

  /// Light or dark, whatever the device says; the device's when null.
  final Brightness? brightness;

  /// The look's effects ([SketchEffects.quiet], [SketchEffects.plain], a
  /// mix) over either theme's; the theme's own when null.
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

  /// Wraps the navigator (or the router's pages) under Sketch's host: its
  /// context reads [SketchTheme].
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's task switcher; the light theme's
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

  /// How the app's scroll views scroll; [SketchScrollBehavior] when null.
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
    // Material's and Cupertino's English words, for the app's own Material
    // or Cupertino widgets: given until 5.0, which leaves them to the app.
    const _EveryLocale<MaterialLocalizations>(
      DefaultMaterialLocalizations.load,
    ),
    const _EveryLocale<CupertinoLocalizations>(
      DefaultCupertinoLocalizations.load,
    ),
    const _ReadingDirection(),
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
      effects: widget.effects,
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

/// Sketch's scroll behaviour, the one [SketchApp] installs (and
/// [SketchHost] under another app): on a desktop a soft pencil thumb laid
/// by hand at a vertical scroll view's edge, on Android the page stretching
/// at its end, elsewhere the platform's own. A `ScrollConfiguration` of the
/// app's own below the host wins.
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

/// Sketch for [child] by the light it is read in: [theme] in light mode,
/// [darkTheme] in dark mode (the platform's, a preview frame's, or
/// [brightness] when given), each Sketch's own colours when left out, moving
/// between them on a calm spring, with a [SketchToaster] over it;
/// [effects], when given, over either theme's. [SketchApp] puts it under
/// its navigator; an app on `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp` puts it in their `builder:`.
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
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The theme in light mode; Sketch's own ([SketchThemeData.light]) when null.
  final SketchThemeData? theme;

  /// The theme in dark mode; Sketch's own ([SketchThemeData.dark]) when null.
  final SketchThemeData? darkTheme;

  /// Light or dark, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  /// The look's effects ([SketchEffects.quiet], [SketchEffects.plain], a
  /// mix) over the theme's; the theme's own ([SketchEffects.full]) when
  /// null.
  final SketchEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        SketchThemeData.of(wanted);
    final fx = effects;
    final themed = AnimatedSketchTheme(
      data: fx == null ? data : data.copyWith(effects: fx),
      child: SketchToaster(child: child),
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

// A delegate for every language, loading with [_load].
class _EveryLocale<T> extends LocalizationsDelegate<T> {
  const _EveryLocale(this._load);

  final Future<T> Function(Locale locale) _load;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => _load(locale);

  @override
  bool shouldReload(_EveryLocale<T> old) => false;
}
