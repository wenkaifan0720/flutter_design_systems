/// Studio's app frame: what an app's pages stand in. [StudioApp], the app
/// itself, on Flutter's widgets layer; [StudioHost] once over the navigator
/// of any other app; [StudioScreen] round each page, a panel of brushed metal;
/// [StudioPage] the route a push slides one in on (a sheet's is
/// `StudioSheetPage`); [StudioLoadingState] and [StudioErrorState] a page
/// whose data is on its way or lost; [StudioAppShell] and
/// [StudioShellAction] an app's places and its one act.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'actions.dart';
import 'feedback.dart';
import 'parts/page_measure.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'surface.dart';
import 'theme.dart';
import 'transitions.dart';
import 'words.dart';
import 'lettering.dart';

import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;

/// An app in Studio on Flutter's widgets layer, as `CupertinoApp` is an app
/// in Cupertino: it installs everything an app needs from the look, so
/// nothing else is set up.
///
/// - **The look.** A [StudioHost] under the navigator: [theme] in light mode and
///   [darkTheme] in dark mode (Studio's own when null), picked by [brightness]
///   or the device, moving between them smoothly, both at [density] when
///   one is given, the chassis under every page, the text's style and
///   colour, and the toasts.
/// - **Pages.** [home], [routes] and named routes change in Studio's way
///   (the next panel slides in over the last, iOS's edge swipe included).
/// - **Scrolling.** [StudioScrollBehavior], unless [scrollBehavior] is given.
/// - **Words.** ui_core's text ([RawWidgetsLocalizations]) and Studio's own
///   ([StudioLocalizations]) in the app's [locale], its reading direction
///   (right to left in Arabic, Hebrew, Persian, Urdu and the other languages
///   written so), and the text a text field's selection menu says;
///   until 5.0, Material's and Cupertino's English words for the app's own
///   Material or Cupertino widgets (5.0 leaves them to the app's
///   delegates). A delegate in [localizationsDelegates] wins over these.
///
/// [StudioApp.router] takes a [RouterConfig] (go_router's, say), or a
/// [Router]'s delegates, in place of the navigator's routes; a router's
/// pages change in Studio's way with [StudioPage].
///
/// ```dart
/// const StudioApp(home: StudioScreen(topBar: StudioAppBar(title: Text('Episodes')), body: StudioListTile(title: Text('Room tone'))))
/// ```
class StudioApp extends StatefulWidget {
  /// An app whose navigator opens on [home], or on [initialRoute] among
  /// [routes].
  const StudioApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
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
  const StudioApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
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

  /// The theme in light mode; Studio's own ([StudioThemeData.light]) when null.
  final StudioThemeData? theme;

  /// The theme in dark mode; Studio's own ([StudioThemeData.dark]) when null.
  final StudioThemeData? darkTheme;

  /// Light or dark, whatever the device says; the device's when null.
  final Brightness? brightness;

  /// How tight the controls stand, in light and dark mode alike; each theme's
  /// own when null.
  final StudioDensity? density;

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

  /// Wraps the navigator (or the router's pages) under Studio's host: its
  /// context reads [StudioTheme].
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's task switcher; the light theme's
  /// indicator when null.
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

  /// How the app's scroll views scroll; [StudioScrollBehavior] when null.
  final ScrollBehavior? scrollBehavior;

  @override
  State<StudioApp> createState() => _StudioAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<StudioThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<StudioThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<StudioDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

class _StudioAppState extends State<StudioApp> {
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
    StudioLocalizations.delegate,
    const _ReadingDirection(),
  ];

  Color get _color =>
      widget.color ??
      widget.theme?.colors.indicator ??
      const StudioColors.light().indicator;

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    final app = child ?? const SizedBox.shrink();
    return StudioHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      density: widget.density,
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
                StudioPageRoute<T>(settings: settings, builder: page),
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
      behavior: widget.scrollBehavior ?? const StudioScrollBehavior(),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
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

/// Studio's scroll behaviour, the one [StudioApp] installs: on a desktop a
/// fine thumb in the slot's tone along a scroll view's edge, standing while
/// it scrolls or a pointer is over it; on Android the page stretching at
/// its end; elsewhere the platform's own. A [StudioScrollArea] draws its own
/// slot and cap in place of it.
///
/// ```dart
/// const StudioApp(scrollBehavior: StudioScrollBehavior(), home: StudioScreen(body: SizedBox()))
/// ```
class StudioScrollBehavior extends ScrollBehavior {
  /// Studio's scroll behaviour.
  const StudioScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    switch (getPlatform(context)) {
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return RawScrollbar(
          controller: details.controller,
          thickness: 6,
          radius: const Radius.circular(3),
          mainAxisMargin: 2,
          crossAxisMargin: 2,
          thumbColor: StudioTheme.of(context).colors.slot,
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

/// Studio for [child] by the light it is read in: [theme] in light mode,
/// [darkTheme] in dark mode (the platform's, a preview frame's, or [brightness]
/// when given), each Studio's own ([StudioThemeData.light],
/// [StudioThemeData.dark]) when left out, with its toasts and the chassis
/// under every page. It sets both at [density] when one is given, and moves
/// to a new brightness or theme smoothly, every colour at once
/// ([AnimatedStudioTheme]; at once under Reduce Motion).
///
/// [StudioApp] puts it under its navigator; an app on `WidgetsApp`,
/// `MaterialApp` or `CupertinoApp` puts it in their `builder:`.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFFFFAE3A), pageRouteBuilder: <T>(settings, page) => StudioPageRoute<T>(settings: settings, builder: page), builder: (context, child) => StudioHost(child: child!), home: const StudioScreen(body: SizedBox()))
/// ```
class StudioHost extends StatelessWidget {
  /// Hosts [child] in [theme] or [darkTheme], as [brightness] (or the
  /// platform) asks.
  const StudioHost({
    super.key,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    required this.child,
  });

  /// The theme in light mode; Studio's own ([StudioThemeData.light]) when null.
  final StudioThemeData? theme;

  /// The theme in dark mode; Studio's own ([StudioThemeData.dark]) when null.
  final StudioThemeData? darkTheme;

  /// The brightness to draw in; null follows the preview's or the
  /// platform's.
  final Brightness? brightness;

  /// How tight the controls stand, in light and dark mode alike, whatever the
  /// window's width; null keeps each theme's own.
  ///
  /// ```dart
  /// StudioHost(density: StudioDensity.compact, child: child!)
  /// ```
  final StudioDensity? density;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final built =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        StudioThemeData.anodised(wanted);
    final density = this.density;
    final data = density == null ? built : built.copyWith(density: density);
    return AnimatedStudioTheme(
      data: data,
      child: StudioToaster(
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.studioTheme.colors.chassis,
            child: child,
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
        DiagnosticsProperty<StudioThemeData>(
          'light',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<StudioThemeData>(
          'dark',
          darkTheme,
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
      ..add(
        DiagnosticsProperty<StudioDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// A page: a panel of brushed metal with its [topBar] (a pushed page's way
/// back stands in it), its [body] in the page's margins on the 4 px grid, no
/// wider than [maxWidth], and its [footer] fixed at its foot on the bar's
/// metal. On a wide window the bar's title and actions, the body and the
/// footer's action share that one centred column. In a sheet it is as tall
/// as its content allows and stands on the sheet's own panel.
///
/// ```dart
/// StudioScreen(topBar: const StudioAppBar(title: Text('Episode')), body: const Text('Recorded in one take.'))
/// ```
class StudioScreen extends StatelessWidget {
  /// A page of [body].
  const StudioScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.scrollController,
    this.maxWidth = 1200,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.screen].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The page's content.
  final Widget body;

  /// The bar over it, usually a [StudioAppBar]; null on a root that opens
  /// on its own head.
  final Widget? topBar;

  /// What stands fixed at the foot: the page's one action.
  final Widget? footer;

  /// Whether the page scrolls; false gives [body] the height left, to
  /// scroll itself.
  final bool scroll;

  /// Whether [body] takes the whole width with no margins of the page's.
  final bool fullBleed;

  /// The page's scroll controller.
  final ScrollController? scrollController;

  /// The page's measure: the widest its column stands on a wide window, the
  /// bar's title and actions, the body and the footer's action on it. A
  /// form's page might take 600.
  final double maxWidth;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.screen,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final width = MediaQuery.widthOf(context);
    final padding = MediaQuery.paddingOf(context);
    final margin = StudioSpacing.pageMargin(width);
    final sheet =
        RawRoutePresentation.of(context) == RawRoutePresentation.sheet;
    final bar = topBar;
    final foot = footer;
    // What the page keeps clear: the status bar with no bar over it, the
    // shell's act over a root, the home indicator with no footer under it.
    final top = bar == null && !sheet ? padding.top : 0.0;
    final bottom = foot == null ? padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              StudioSpacing.large + top,
              margin,
              StudioSpacing.huge + RawShellInsets.of(context) + bottom,
            ),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: Alignment.topCenter,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth + 2 * margin),
              child: page,
            ),
          );
    final Widget content = scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    final framed = width >= StudioMetrics.tablet && !sheet;
    // A drawer sheet hugs its content; a tall sheet, a whole-page one and a
    // page fill their room, the footer at the foot.
    Widget stack(bool hug) => Column(
      mainAxisSize: hug ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bar != null) StudioPageMeasure(maxWidth: maxWidth, child: bar),
        if (hug) Flexible(child: content) else Expanded(child: content),
        if (foot != null)
          // The foot: a strip of the bar's metal, its action at the end
          // on a desk, the width of the page on a phone. A toast stands
          // above it, as a Scaffold keeps a snackbar above its persistent
          // footer buttons.
          RawToasterKeepClear(
            child: StudioSurface(
              decoration:
                  RawStyleOf([
                    style,
                    StudioTheme.of(context).components.screen,
                  ], const {}).reliefOn(
                    StudioDecoration(
                      fill: c.bar,
                      fillLow: c.barLow,
                      depth: StudioDepth.level,
                      radius: 0,
                      brushed: !sheet,
                    ),
                  ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  StudioSpacing.medium,
                  margin,
                  StudioSpacing.medium + padding.bottom,
                ),
                child: framed
                    // At the end of the page's column, under the body's end.
                    ? Center(
                        heightFactor: 1,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 360),
                              child: foot,
                            ),
                          ),
                        ),
                      )
                    : foot,
              ),
            ),
          ),
      ],
    );
    final Widget frame = Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: sheet
          ? LayoutBuilder(
              builder: (context, constraints) =>
                  stack(!constraints.hasTightHeight),
            )
          : stack(false),
    );
    if (sheet) return frame;
    return StudioSurface(
      decoration: StudioDecoration(
        fill: c.panel,
        fillLow: c.panelLow,
        depth: StudioDepth.level,
        radius: 0,
        brushed: true,
        foreground: c.legend,
      ),
      child: frame,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: 1200))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      );
  }
}

/// The router's page for a route pushed over a root: its screen slid in on
/// its rails in Studio's way ([StudioPageTransitionsBuilder]), the page it
/// covers dimming; going back is the reverse. On iOS it pops with iOS's
/// swipe back from the leading edge too. A go_router route's `pageBuilder`
/// returns it with the route's `state.pageKey`.
///
/// ```dart
/// StudioPage<void>(key: state.pageKey, child: const EpisodePage())
/// ```
class StudioPage<T> extends Page<T> {
  /// A page of [child].
  const StudioPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page's screen, usually a [StudioScreen].
  final Widget child;

  /// Whether it is raised as a whole-screen dialog (rising from below),
  /// closed rather than gone back from.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) {
    Widget current(BuildContext context) {
      // The page as it stands now: a router that updates it in place hands
      // the route the new one.
      final page = ModalRoute.of(context)?.settings;
      return ColoredBox(
        color: StudioTheme.of(context).colors.panel,
        child: page is StudioPage ? page.child : child,
      );
    }

    return StudioPageRoute<T>(
      settings: this,
      fullscreenDialog: fullscreenDialog,
      builder: current,
    );
  }
}

/// A page pushed in Studio's way: the next panel slides in over the last
/// ([StudioPageTransitionsBuilder]), iOS's swipe back from the leading edge
/// round it, whatever theme an app's other libraries keep. [StudioApp]
/// opens its routes and named routes on it, [StudioPage] is its page for a
/// router, and an app pushes one with `Navigator.push`.
///
/// ```dart
/// Navigator.of(context).push(StudioPageRoute<void>(builder: (context) => const StudioScreen(topBar: StudioAppBar(title: Text('Episode')), body: Text('Recorded in one take.'))))
/// ```
class StudioPageRoute<T> extends PageRoute<T> {
  /// A route to the page [builder] builds.
  StudioPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  static const _change = StudioPageTransitionsBuilder();

  // On iOS, the swipe back from the leading edge round it.
  static const _swipe = SwipeBackPageTransitionsBuilder(_change);

  @override
  Duration get transitionDuration => _change.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _change.reverseTransitionDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is PageRoute && !nextRoute.fullscreenDialog;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => (defaultTargetPlatform == TargetPlatform.iOS ? _swipe : _change)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}

/// The app's navigation shell (a bottom bar, a rail or a sidebar, and a
/// floating main action): its places and its one act round its pages:
/// [StudioScaffold]'s key bank on a phone, its rail on a tablet, its side
/// panel on a desk, and
/// the act a [StudioFloatingKey] over a root page's bottom end, which the
/// page's [StudioScreen] keeps clear.
///
/// [StudioAppShell.branches] gives each place a navigator of its own: a page
/// pushed on one keeps the rail or the side panel while the phone's key bank
/// steps away for it, and back pops it before it leaves the place. The plain
/// constructor stands [child], the app's own page or navigator, beside the
/// places.
///
/// ```dart
/// StudioAppShell(destinations: const [StudioDestination(icon: Icon(LucideIcons.house), label: Text('Home')), StudioDestination(icon: Icon(LucideIcons.mic), label: Text('Record'))], selectedIndex: 0, onSelected: (i) {}, child: const HomePage())
/// ```
class StudioAppShell extends StatelessWidget {
  /// [child] with the app's [destinations].
  const StudioAppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required Widget this.child,
    this.action,
    this.brand,
    this.showPlaces = true,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// Its style, over [StudioComponentThemes.screen].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// A shell whose places each keep a navigator of their own, starting on
  /// its [branches] page; the act stands over each place's first page.
  ///
  /// ```dart
  /// StudioAppShell.branches(destinations: const [StudioDestination(icon: Icon(LucideIcons.house), label: Text('Home')), StudioDestination(icon: Icon(LucideIcons.mic), label: Text('Record'))], selectedIndex: 0, onSelected: (i) {}, branches: [(context) => const HomePage(), (context) => const RecordPage()])
  /// ```
  const StudioAppShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.action,
    this.brand,
    this.style,
  }) : child = null,
       showPlaces = true;

  /// The app's places, each a [StudioDestination]: its glyph (a Widget, an
  /// [Icon] of [LucideIcons] as Studio's own), its name and its key.
  final List<StudioDestination> destinations;

  /// The place shown.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onSelected;

  /// The page, or the app's own navigator; null with [branches].
  final Widget? child;

  /// Each place's first page; null with [child].
  final List<WidgetBuilder>? branches;

  /// The places' navigators' keys, to push onto a place from outside it;
  /// null keeps the shell's own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a place's first page.
  final RawBranchBackBehavior backBehavior;

  /// The app's one act.
  final StudioShellAction? action;

  /// The app's name, at the head of the rail or the side panel.
  final Widget? brand;

  /// Whether a phone's key bank stands: false while a page pushed over the
  /// root covers it (a rail or a side panel stays). The branches form steps
  /// it away itself.
  final bool showPlaces;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.screen,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final width = MediaQuery.widthOf(context);
    final phone = width < StudioMetrics.tablet;
    final places = showPlaces || !phone;
    final name = brand;
    final head = name == null ? null : _Brand(name);
    final branches = this.branches;
    if (branches != null) {
      return StudioScaffold.branches(
        destinations: destinations,
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        header: head,
        navigatorKeys: navigatorKeys,
        backBehavior: backBehavior,
        branches: [
          for (final first in branches)
            (context) => _ActOverRoot(action: action, child: first(context)),
        ],
      );
    }
    return StudioScaffold(
      destinations: places ? destinations : const [],
      selectedIndex: selectedIndex,
      onDestinationSelected: places ? onSelected : null,
      header: head,
      body: _ActOverRoot(action: places ? action : null, child: child!),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<StudioDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onSelected', onSelected))
      ..add(
        DiagnosticsProperty<StudioShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('brand', studioPlainText(brand), defaultValue: null))
      ..add(FlagProperty('showPlaces', value: showPlaces, ifTrue: 'showPlaces'))
      ..add(
        FlagProperty('branches', value: branches != null, ifTrue: 'branches'),
      );
  }
}

/// The app's name at the head of its places: engraved in the title type on
/// a side panel, its first letter where a rail is too narrow for it.
class _Brand extends StatelessWidget {
  const _Brand(this.name);

  final Widget name;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 120;
        return Semantics(
          header: true,
          label: studioPlainText(name),
          child: ExcludeSemantics(
            excluding: studioPlainText(name) != null,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: StudioSpacing.small,
              ),
              // At a rail's width the whole name, set as a legend and made
              // smaller still if it must, to fit the rail's head.
              child: narrow
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: StudioSlotText(
                        name,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.label.copyWith(
                          color: theme.colors.legend,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : StudioSlotText(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.title.copyWith(
                        color: theme.colors.legend,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// A root page with the shell's act over its bottom end, the page keeping
/// clear of it.
class _ActOverRoot extends StatelessWidget {
  const _ActOverRoot({required this.action, required this.child});

  final StudioShellAction? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final act = action;
    final margin = StudioSpacing.pageMargin(MediaQuery.widthOf(context));
    return Stack(
      children: [
        Positioned.fill(
          child: RawShellInsets(
            bottomInset: act == null ? 0 : _ActKey.side + StudioSpacing.regular,
            child: child,
          ),
        ),
        if (act != null)
          PositionedDirectional(
            end: margin,
            bottom: StudioSpacing.regular,
            child: _ActKey(act),
          ),
      ],
    );
  }
}

/// The shell's act: the graphite floating key, its glyph and lamp lit, when
/// it is the app's standing invitation ([StudioShellAction.accent]); an
/// aluminium one, unlit, when not.
class _ActKey extends StatelessWidget {
  const _ActKey(this.action);

  final StudioShellAction action;

  /// The key's side.
  static const double side = 56;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return KeyedSubtree(
      key: action.key,
      child: StudioFloatingKey(
        icon: action.icon,
        tooltip: action.label ?? 'New',
        onPressed: () => action.onPressed(context),
        style: action.accent
            ? null
            : StudioStyle(
                backgroundColor: WidgetStatePropertyAll(c.key),
                foregroundColor: WidgetStatePropertyAll(c.onKey),
              ),
      ),
    );
  }
}

/// The app's primary action (a floating action button).
/// The app's one act beside its places (record, write, add): the graphite
/// floating key over a root page's bottom end, lit when [accent], an
/// aluminium one when not.
///
/// ```dart
/// StudioShellAction(icon: const Icon(LucideIcons.mic), accent: true, onPressed: (context) => startRecording(context))
/// ```
@immutable
class StudioShellAction with Diagnosticable {
  /// An act wearing [icon].
  const StudioShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = true,
    this.key,
  });

  /// The glyph it wears: a Widget, usually an [Icon] (Studio's own glyphs
  /// are [LucideIcons]), sized and coloured by the key's [IconTheme].
  final Widget icon;

  /// What it does, run with a context under the app's navigator.
  final void Function(BuildContext context) onPressed;

  /// Its text, its tooltip and its spoken name; null says "New".
  final String? label;

  /// Whether it is the app's standing invitation: the graphite key, lit.
  final bool accent;

  /// The key on its floating key.
  final Key? key;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('accent', value: accent, ifFalse: 'not accent'));
  }
}

/// While a page's data is on its way: the chasing lamps over their word,
/// centred.
///
/// ```dart
/// const StudioLoadingState()
/// ```
class StudioLoadingState extends StatelessWidget {
  /// The page waiting.
  const StudioLoadingState({super.key, this.label, this.style});

  /// Its style, over [StudioComponentThemes.loadingState].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The word under the lamps, which a screen reader says too; null takes
  /// Studio's label ("Loading").
  final Widget? label;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.loadingState,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final words =
        label ?? Text(RawWidgetsLocalizations.of(context).loadingLabel);
    final said = studioPlainText(words);
    return Center(
      child: Semantics(
        liveRegion: true,
        label: said,
        child: ExcludeSemantics(
          excluding: said != null,
          child: Padding(
            padding: const EdgeInsets.all(StudioSpacing.huge),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StudioSpinner(size: 32),
                const SizedBox(height: StudioSpacing.regular),
                StudioSlotText(
                  words,
                  style: theme.textTheme.caption.copyWith(
                    color: theme.colors.legendMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      StringProperty('label', studioPlainText(label), defaultValue: null),
    );
  }
}

/// When a page's data could not load: what happened, and one way forward
/// ([onRetry]'s key, or an [action] of the app's), in a [StudioStatusView]'s
/// dish with its red lamp.
///
/// ```dart
/// StudioErrorState(title: Text('Could not load'), message: Text('Check your connection.'), onRetry: reload)
/// ```
class StudioErrorState extends StatelessWidget {
  /// The page that failed.
  const StudioErrorState({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.action,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.errorState].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// What happened, in a few words.
  final Widget title;

  /// What to do about it.
  final Widget? message;

  /// Tries again; null draws no retry.
  final VoidCallback? onRetry;

  /// The retry's label; null takes Studio's ("Try again").
  final Widget? retryLabel;

  /// An action of the app's in place of the retry.
  final Widget? action;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.errorState,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final retry = onRetry;
    final own = action;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: StudioMetrics.readingWidth),
        child: Padding(
          padding: const EdgeInsets.all(StudioSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StudioStatusView.error(
                title: title,
                message: message,
                actionLabel: own == null && retry != null
                    ? retryLabel ??
                          Text(
                            RawWidgetsLocalizations.of(context)
                                .retryButtonLabel,
                          )
                    : null,
                onAction: own == null ? retry : null,
              ),
              if (own != null) ...[
                const SizedBox(height: StudioSpacing.regular),
                Center(child: own),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        StringProperty(
          'retryLabel',
          studioPlainText(retryLabel),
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
