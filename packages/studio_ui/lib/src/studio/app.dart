/// What the pages of an app stand in: [StudioApp], [StudioHost], [StudioScreen]
/// and its routes, a page that is loading or has failed, and [StudioAppShell]
/// for the navigation.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show FlexParentData, RenderFlex;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'actions.dart';
import 'device.dart';
import 'feedback.dart';
import 'parts/page_measure.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'select.dart' show StudioListBezel;
import 'surface.dart';
import 'theme.dart';
import 'transitions.dart';
import 'words.dart';
import 'lettering.dart';

/// An app in Studio, as `CupertinoApp` is one in Cupertino. It uses [theme] or
/// [darkTheme], as [brightness] or the platform says, and brings the
/// background, the toasts, Studio's page transitions and scroll behaviour.
///
/// The components' own texts are in the user's language, with its reading
/// direction. For Material or Cupertino widgets, add their delegates to
/// [localizationsDelegates].
///
/// [StudioApp.router] takes a [RouterConfig], as of go_router. Use [StudioPage]
/// for its pages.
///
/// ```dart
/// const StudioApp(home: StudioScreen(topBar: StudioAppBar(title: Text('Episodes')), body: StudioListTile(title: Text('Room tone'))))
/// ```
class StudioApp extends StatefulWidget {
  /// An app that opens with [home], or with [initialRoute] from [routes].
  const StudioApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    this.device,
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
    this.device,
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

  /// The theme in light mode; null uses [StudioThemeData.light].
  final StudioThemeData? theme;

  /// The theme in dark mode; null uses [StudioThemeData.dark].
  final StudioThemeData? darkTheme;

  /// Whether it is in light or dark mode; null follows the platform.
  final Brightness? brightness;

  /// The density for both themes; null keeps that of each.
  final StudioDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `StudioDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [StudioTheme] around it.
  final StudioDevice? device;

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

  /// Builds something round all pages, inside [StudioTheme].
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's app switcher; null uses the light
  /// theme's [StudioColors.indicator].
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

  /// How the app's scroll views scroll; null uses [StudioScrollBehavior].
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
      ..add(EnumProperty<StudioDevice>('device', device, defaultValue: null))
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
    StudioLocalizations.delegate,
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
      device: widget.device,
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

/// How scroll views behave in Studio. [StudioApp] uses it. On a desktop they
/// have a thin scroll bar, which shows while they scroll or the pointer is over
/// them; on Android they stretch at the end; elsewhere they behave as on the
/// platform.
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
          thumbColor: StudioGroundScope.of(context) == StudioGround.glass
              ? StudioTheme.of(context).colors.onDisplayMuted
              : StudioTheme.of(context).colors.slot,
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

/// Gives an app Studio's theme, background and toasts. It uses [theme] or
/// [darkTheme], as [brightness] or the platform says, and changes between them
/// smoothly, or at once with Reduce Motion.
///
/// [StudioApp] already has one. In a `WidgetsApp`, `MaterialApp` or
/// `CupertinoApp`, put it in the `builder:`.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFFFFAE3A), pageRouteBuilder: <T>(settings, page) => StudioPageRoute<T>(settings: settings, builder: page), builder: (context, child) => StudioHost(child: child!), home: const StudioScreen(body: SizedBox()))
/// ```
class StudioHost extends StatelessWidget {
  /// Studio for [child].
  const StudioHost({
    super.key,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    this.device,
    required this.child,
  });

  /// The theme in light mode; null uses [StudioThemeData.light].
  final StudioThemeData? theme;

  /// The theme in dark mode; null uses [StudioThemeData.dark].
  final StudioThemeData? darkTheme;

  /// Whether it is in light or dark mode; null follows the platform.
  final Brightness? brightness;

  /// The density for both themes, whatever the width of the window; null keeps
  /// that of each.
  ///
  /// ```dart
  /// StudioHost(density: StudioDensity.compact, child: child!)
  /// ```
  final StudioDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `StudioDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [StudioTheme] around it.
  final StudioDevice? device;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final built =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        StudioThemeData.anodised(wanted);
    final density = this.density;
    final data = density == null && device == null
        ? built
        : built.copyWith(density: density, device: device);
    return RawGradientHost(
      child: AnimatedStudioTheme(
        data: data,
        child: StudioToaster(
          child: Builder(
            builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: _statusBarOver(context.studioTheme.colors.chassis),
              child: ColoredBox(
                color: context.studioTheme.colors.chassis,
                child: RawDrawAhead(pieces: const [_drawnAhead], child: child),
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
      ..add(EnumProperty<StudioDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<StudioDensity>(
          'density',
          density,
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

/// A page: a metal panel with [topBar], [body] and [footer]. In a wide window,
/// the content of all three stands in one column in the middle, at most
/// [maxWidth] wide. In a sheet it is only as high as its content.
///
/// ```dart
/// StudioScreen(topBar: const StudioAppBar(title: Text('Episode')), body: const Text('Recorded in one take.'))
/// ```
class StudioScreen extends StatelessWidget {
  /// A page with [body].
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
  final StudioStyle? style;

  /// The content of the page.
  final Widget body;

  /// The bar at the top, usually a [StudioAppBar]; null has none.
  final Widget? topBar;

  /// What stands fixed at the bottom, usually the page's main action.
  final Widget? footer;

  /// Whether the page scrolls. When false, [body] gets the height that is left
  /// and can scroll by itself.
  final bool scroll;

  /// Whether [body] fills the width, without the margins of the page.
  final bool fullBleed;

  /// The page's scroll controller.
  final ScrollController? scrollController;

  /// The largest width of the content in a wide window. For a form, 600 is
  /// good.
  final double maxWidth;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.screen,
    child: RawStatusBarScrollToTop(child: _build(context)),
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
    Widget stack(bool hug) => _BarOverPage(
      hasBar: bar != null,
      mainAxisSize: hug ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (bar != null) StudioPageMeasure(maxWidth: maxWidth, child: bar),
        if (hug) Flexible(child: content) else Expanded(child: content),
        if (foot != null)
          // The foot: a strip of the bar's metal, its action at the end
          // on a desk, the width of the page on a phone. What fills a
          // width, a field, fills the page's column there, 360 of it on a
          // desk. A toast stands above it, as a Scaffold keeps a snackbar
          // above its persistent footer buttons.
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
                              constraints: BoxConstraints(
                                maxWidth: width < StudioMetrics.desk
                                    ? double.infinity
                                    : 360,
                              ),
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

// A page's bar, body and foot, one under the other. The bar is painted last:
// the line and the shadow under its edge fall on what scrolls there.
class _BarOverPage extends Flex {
  const _BarOverPage({required this.hasBar, super.mainAxisSize, super.children})
    : super(
        direction: Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.stretch,
      );

  /// Whether the first child is the bar.
  final bool hasBar;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderBarOverPage(
    hasBar: hasBar,
    mainAxisSize: mainAxisSize,
    crossAxisAlignment: crossAxisAlignment,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderBarOverPage renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject.hasBar = hasBar;
  }
}

class _RenderBarOverPage extends RenderFlex {
  _RenderBarOverPage({
    required this._hasBar,
    required super.mainAxisSize,
    required super.crossAxisAlignment,
  }) : super(direction: Axis.vertical);

  bool _hasBar;
  set hasBar(bool value) {
    if (value == _hasBar) return;
    _hasBar = value;
    markNeedsPaint();
  }

  @override
  void defaultPaint(PaintingContext context, Offset offset) {
    final bar = _hasBar ? firstChild : null;
    var child = bar == null ? firstChild : childAfter(bar);
    while (child != null) {
      context.paintChild(child, _offsetOf(child) + offset);
      child = childAfter(child);
    }
    if (bar != null) context.paintChild(bar, _offsetOf(bar) + offset);
  }

  Offset _offsetOf(RenderBox child) =>
      (child.parentData! as FlexParentData).offset;
}

/// A page for a router that opens with Studio's transition
/// ([StudioPageTransitionsBuilder]). On iOS a swipe from the edge goes back. In
/// go_router, return it from `pageBuilder` with `state.pageKey`.
///
/// ```dart
/// StudioPage<void>(key: state.pageKey, child: const EpisodePage())
/// ```
class StudioPage<T> extends Page<T> {
  /// A page with [child].
  const StudioPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The content, usually a [StudioScreen].
  final Widget child;

  /// Whether it comes up from the bottom as a dialog over the whole screen,
  /// with a close button in place of a back button.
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

/// A route that opens a page with Studio's transition
/// ([StudioPageTransitionsBuilder]). On iOS a swipe from the edge goes back.
/// [StudioApp] uses it for its routes, and [StudioPage] is the same for a
/// router.
///
/// ```dart
/// Navigator.of(context).push(StudioPageRoute<void>(builder: (context) => const StudioScreen(topBar: StudioAppBar(title: Text('Episode')), body: Text('Recorded in one take.'))))
/// ```
class StudioPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route to the page that [builder] builds.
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
  Duration get motionDuration => _change.transitionDuration;

  @override
  Duration get reverseMotionDuration => _change.reverseTransitionDuration;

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
  ) => (RawPlatformScope.of(context) == TargetPlatform.iOS ? _swipe : _change)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}

/// An app's navigation: a bar at the bottom on a phone, a rail on a tablet and
/// a sidebar on a desktop, with the app's main [action] as a floating button.
///
/// [StudioAppShell.branches] gives each destination its own pages. A page
/// opened there covers the bar on a phone and stands beside the rail or the
/// sidebar.
///
/// ```dart
/// StudioAppShell(destinations: const [StudioDestination(icon: Icon(LucideIcons.house), label: Text('Home')), StudioDestination(icon: Icon(LucideIcons.mic), label: Text('Record'))], selectedIndex: 0, onSelected: (i) {}, child: const HomePage())
/// ```
class StudioAppShell extends StatelessWidget {
  /// Navigation with [destinations] for [child].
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
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// Navigation in which each destination keeps its own pages, starting with
  /// its page in [branches]. The main [action] shows on these first pages only.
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

  /// The destinations, in order.
  final List<StudioDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onSelected;

  /// The page, or your own navigator; null with [branches].
  final Widget? child;

  /// The first page of each destination; null with [child].
  final List<WidgetBuilder>? branches;

  /// A key for the navigator of each destination, to open a page there from
  /// outside; null makes them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// The app's main action.
  final StudioShellAction? action;

  /// The app's name, at the top of the rail or the sidebar.
  final Widget? brand;

  /// Whether the bar shows on a phone. Set it to false while another page
  /// covers [child]; [StudioAppShell.branches] does that by itself.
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

/// The app's name at the top of the navigation, in a smaller text on a rail.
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

/// A first page with the app's main action over its bottom end.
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

/// The app's main action as a floating button. It looks as the main button does
/// when [StudioShellAction.accent] is true.
class _ActKey extends StatelessWidget {
  const _ActKey(this.action);

  final StudioShellAction action;

  /// The width and height of the button.
  static const double side = 56;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return KeyedSubtree(
      key: action.key,
      child: StudioFloatingKey(
        icon: action.icon,
        tooltip: action.label ?? StudioLocalizations.of(context).newActionLabel,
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

/// The app's main action in a [StudioAppShell]: a floating button over the
/// bottom end of the first pages.
///
/// ```dart
/// StudioShellAction(icon: const Icon(LucideIcons.mic), accent: true, onPressed: (context) => startRecording(context))
/// ```
@immutable
class StudioShellAction with Diagnosticable {
  /// An action with [icon].
  const StudioShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = true,
    this.key,
  });

  /// Its icon, usually an [Icon], which gets the button's size and colour.
  final Widget icon;

  /// Called when pressed, with a context below the app's navigator.
  final void Function(BuildContext context) onPressed;

  /// Its name, for the tooltip and a screen reader; null says "New" in the
  /// user's language.
  final String? label;

  /// Whether it looks as the main button does.
  final bool accent;

  /// The key of the floating button.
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

/// A page that is loading: a spinner over a text, in the middle.
///
/// ```dart
/// const StudioLoadingState()
/// ```
class StudioLoadingState extends StatelessWidget {
  /// A page that is loading.
  const StudioLoadingState({super.key, this.label, this.style});

  /// Its style, over [StudioComponentThemes.loadingState].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The text below the spinner, which a screen reader reads too; null says
  /// "Loading" in the user's language.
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

/// A page that could not load: what happened, and a button to try again or
/// another [action].
///
/// ```dart
/// StudioErrorState(title: Text('Could not load'), message: Text('Check your connection.'), onRetry: reload)
/// ```
class StudioErrorState extends StatelessWidget {
  /// A page that failed.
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
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// What happened, in short.
  final Widget title;

  /// What to do about it.
  final Widget? message;

  /// Called by the button to try again; null shows no button.
  final VoidCallback? onRetry;

  /// The label of the button to try again; null says "Try again" in the user's
  /// language.
  final Widget? retryLabel;

  /// A button of your own, in place of the one to try again.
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

// The panels of two open lists. A browser compiles a program for a part that fades in as a
// whole, and one for the shadows of several parts drawn together. It would stop for them as
// the first menu or sheet opens.
Widget _drawnAhead(BuildContext context) => const Align(
  alignment: Alignment.topLeft,
  child: Wrap(
    // Clear of each other's shadows.
    spacing: 64,
    runSpacing: 64,
    children: [
      StudioListBezel(child: SizedBox(width: 48, height: 48)),
      StudioListBezel(child: SizedBox(width: 48, height: 48)),
    ],
  ),
);
