/// The app and its pages: [GlossApp], or [GlossHost] in another app;
/// [GlossAppShell] for navigation; [GlossScreen] for each page; [GlossPage] and
/// [GlossPageRoute] to push one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'display.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'parts/part_style.dart';
import 'surface.dart' show GlossSurface, GlossSurfaceDecoration;
import 'theme.dart';

/// An app in Gloss: a [WidgetsApp] with the theme, toasts and page transitions.
///
/// [theme] and [darkTheme] are Gloss's own when null. The platform chooses one
/// of them unless [brightness] is set.
///
/// For more languages set [supportedLocales] to
/// `RawWidgetsLocalizations.supportedLocales`. An app that also uses Material
/// or Cupertino widgets adds their delegates to [localizationsDelegates].
///
/// ```dart
/// void main() => runApp(
///   const GlossApp(
///     home: GlossScreen(
///       topBar: GlossTopBar(title: Text('Recipes')),
///       body: GlossListTile(title: Text('Risotto')),
///     ),
///   ),
/// );
/// ```
class GlossApp extends StatefulWidget {
  /// An app with a [Navigator]: [home], [routes] and the route callbacks, as in
  /// [WidgetsApp].
  const GlossApp({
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
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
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

  /// An app with a [Router], as `WidgetsApp.router`.
  const GlossApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.onNavigationNotification,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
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

  /// The navigator's key, as [WidgetsApp.navigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page, as [WidgetsApp.home].
  final Widget? home;

  /// The named pages, as [WidgetsApp.routes]: each pushed on a
  /// [GlossPageRoute].
  final Map<String, WidgetBuilder>? routes;

  /// The first route's name, as [WidgetsApp.initialRoute].
  final String? initialRoute;

  /// Builds a route [routes] does not name, as [WidgetsApp.onGenerateRoute].
  final RouteFactory? onGenerateRoute;

  /// The first routes, as [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// The route for a name nothing else builds, as
  /// [WidgetsApp.onUnknownRoute].
  final RouteFactory? onUnknownRoute;

  /// Hears the navigator's notifications, as
  /// [WidgetsApp.onNavigationNotification].
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The navigator's observers, as [WidgetsApp.navigatorObservers].
  final List<NavigatorObserver>? navigatorObservers;

  /// Where the router learns the route, as
  /// [WidgetsApp.routeInformationProvider].
  final RouteInformationProvider? routeInformationProvider;

  /// Reads the route, as [WidgetsApp.routeInformationParser].
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages, as [WidgetsApp.routerDelegate].
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the system's back to the router, as
  /// [WidgetsApp.backButtonDispatcher].
  final BackButtonDispatcher? backButtonDispatcher;

  /// Everything for a router in one, as a go_router; see
  /// [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// Builds what goes between Gloss and the pages, such as a provider or a
  /// banner. The theme can be read there.
  final TransitionBuilder? builder;

  /// The app's name to the platform, as [WidgetsApp.title].
  final String title;

  /// Builds [title] in the app's language, as [WidgetsApp.onGenerateTitle].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour for the platform, as in the task switcher; the accent
  /// colour when null.
  final Color? color;

  /// The theme in light mode; [GlossThemeData.light] when null.
  final GlossThemeData? theme;

  /// The theme in dark mode; [GlossThemeData.dark] when null.
  final GlossThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How tall controls are; see [GlossHost.density].
  final GlossDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `GlossDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [GlossTheme] around it.
  final GlossDevice? device;

  /// The app's language, as [WidgetsApp.locale]; null follows the device.
  final Locale? locale;

  /// Your own localizations, in front of ui_core's.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Picks the language from the device's list, as
  /// [WidgetsApp.localeListResolutionCallback].
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the language, as [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app speaks, as [WidgetsApp.supportedLocales].
  final Iterable<Locale> supportedLocales;

  /// Shows the performance overlay, as [WidgetsApp.showPerformanceOverlay].
  final bool showPerformanceOverlay;

  /// Shows the semantics tree, as [WidgetsApp.showSemanticsDebugger].
  final bool showSemanticsDebugger;

  /// Shows the debug banner in a debug build, as
  /// [WidgetsApp.debugShowCheckedModeBanner].
  final bool debugShowCheckedModeBanner;

  /// The app's key bindings, as [WidgetsApp.shortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions, as [WidgetsApp.actions].
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope's id, as [WidgetsApp.restorationScopeId].
  final String? restorationScopeId;

  /// How scroll views scroll. Gloss's own when null: a thin scroll bar on a
  /// desktop, stretching at the end on Android.
  final ScrollBehavior? scrollBehavior;

  @override
  State<GlossApp> createState() => _GlossAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<GlobalKey<NavigatorState>>(
          'navigatorKey',
          navigatorKey,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<String, WidgetBuilder>>(
          'routes',
          routes,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initialRoute', initialRoute, defaultValue: null))
      ..add(
        ObjectFlagProperty<RouteFactory>.has(
          'onGenerateRoute',
          onGenerateRoute,
        ),
      )
      ..add(
        ObjectFlagProperty<InitialRouteListFactory>.has(
          'onGenerateInitialRoutes',
          onGenerateInitialRoutes,
        ),
      )
      ..add(
        ObjectFlagProperty<RouteFactory>.has('onUnknownRoute', onUnknownRoute),
      )
      ..add(
        ObjectFlagProperty<
          NotificationListenerCallback<NavigationNotification>
        >.has('onNavigationNotification', onNavigationNotification),
      )
      ..add(
        IterableProperty<NavigatorObserver>(
          'navigatorObservers',
          navigatorObservers,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouteInformationProvider>(
          'routeInformationProvider',
          routeInformationProvider,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouteInformationParser<Object>>(
          'routeInformationParser',
          routeInformationParser,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouterDelegate<Object>>(
          'routerDelegate',
          routerDelegate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BackButtonDispatcher>(
          'backButtonDispatcher',
          backButtonDispatcher,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RouterConfig<Object>>(
          'routerConfig',
          routerConfig,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<TransitionBuilder>.has('builder', builder))
      ..add(StringProperty('title', title, defaultValue: ''))
      ..add(
        ObjectFlagProperty<GenerateAppTitle>.has(
          'onGenerateTitle',
          onGenerateTitle,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<GlossThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<GlossThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<GlossDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<GlossDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null))
      ..add(
        IterableProperty<LocalizationsDelegate<dynamic>>(
          'localizationsDelegates',
          localizationsDelegates,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<LocaleListResolutionCallback>.has(
          'localeListResolutionCallback',
          localeListResolutionCallback,
        ),
      )
      ..add(
        ObjectFlagProperty<LocaleResolutionCallback>.has(
          'localeResolutionCallback',
          localeResolutionCallback,
        ),
      )
      ..add(IterableProperty<Locale>('supportedLocales', supportedLocales))
      ..add(
        FlagProperty(
          'showPerformanceOverlay',
          value: showPerformanceOverlay,
          ifTrue: 'performance overlay',
        ),
      )
      ..add(
        FlagProperty(
          'showSemanticsDebugger',
          value: showSemanticsDebugger,
          ifTrue: 'semantics debugger',
        ),
      )
      ..add(
        FlagProperty(
          'debugShowCheckedModeBanner',
          value: debugShowCheckedModeBanner,
          ifFalse: 'no debug banner',
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ShortcutActivator, Intent>>(
          'shortcuts',
          shortcuts,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, Action<Intent>>>(
          'actions',
          actions,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'restorationScopeId',
          restorationScopeId,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollBehavior>(
          'scrollBehavior',
          scrollBehavior,
          defaultValue: null,
        ),
      );
  }
}

class _GlossAppState extends State<GlossApp> {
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

  // The app's words first, so its own override ui_core's; then ui_core's
  // and Flutter's widget words in ui_core's languages.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  // Gloss over the app's navigator: the app's own builder under the
  // theme, so what it builds reads Gloss, and its scroll behaviour inside
  // the host's.
  Widget _host(BuildContext context, Widget? navigator) {
    Widget app = ScrollConfiguration(
      behavior: widget.scrollBehavior ?? const _GlossScrollBehavior(),
      child: navigator ?? const SizedBox.shrink(),
    );
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return GlossHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      density: widget.density,
      device: widget.device,
      child: FocusTraversalGroup(policy: _order, child: app),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ?? (widget.theme ?? GlossThemeData.light()).colors.jade;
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
            color: color,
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
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => GlossPageRoute<T>(settings: settings, builder: builder),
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
            color: color,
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
    return HeroControllerScope(controller: _heroes, child: app);
  }
}

/// Gloss's theme, page background, text colour and toasts for the app in
/// [child]. [GlossApp] includes one; in a `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp` put it in the `builder:`.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF0E7652), pageRouteBuilder: <T>(settings, builder) => GlossPageRoute<T>(settings: settings, builder: builder), builder: (context, child) => GlossHost(child: child!), home: const HomePage())
/// ```
class GlossHost extends StatelessWidget {
  /// Shows [child] in [theme] or [darkTheme].
  const GlossHost({
    super.key,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    this.device,
    required this.child,
  });

  /// The theme in light mode; [GlossThemeData.light] when null.
  final GlossThemeData? theme;

  /// The theme in dark mode; [GlossThemeData.dark] when null.
  final GlossThemeData? darkTheme;

  /// Light or dark; null follows the platform, or the preview it is in.
  final Brightness? brightness;

  /// How tall controls are, in both modes; null keeps the theme's.
  final GlossDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `GlossDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [GlossTheme] around it.
  final GlossDevice? device;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final chosen =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        GlossThemeData.jade(wanted);
    final tight = density;
    final data = tight == null && device == null
        ? chosen
        : chosen.copyWith(density: tight, device: device);
    // Light to dark, one palette to another: the app moves to the new theme
    // (at once under Reduce Motion), as MaterialApp's theme does.
    return RawGradientHost(
      child: AnimatedGlossTheme(
        data: data,
        child: GlossToaster(
          // The porcelain page, and the ink an app's own bare text reads in
          // (as CupertinoApp gives its theme's text style), each easing with
          // the theme.
          child: Builder(
            builder: (context) {
              final eased = GlossTheme.of(context);
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: _statusBarOver(eased.colors.page),
                child: eased.pageTexture.page(
                  eased.colors.page,
                  DefaultTextStyle(
                    style: eased.textTheme.body.copyWith(
                      color: eased.colors.text,
                    ),
                    child: RawDrawAhead(
                      pieces: const [_drawnAhead],
                      child: child,
                    ),
                  ),
                ),
              );
            },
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
        DiagnosticsProperty<GlossThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<GlossThemeData>(
          'darkTheme',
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
      ..add(EnumProperty<GlossDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<GlossDensity>(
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

/// A page: a [topBar], the [body] in the page margins and at most 1080 wide,
/// and a [footer] that stays at the bottom for the page's main action. A large
/// [GlossTopBar] shrinks as the page scrolls. In a sheet the page is as tall as
/// its content.
///
/// ```dart
/// GlossScreen(topBar: GlossTopBar(title: Text('Recipe'), leading: GlossTopBar.autoLeading(context)), body: const Text('Serves two.'))
/// ```
class GlossScreen extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.screenStyle].
  final GlossStyle? style;

  /// A page of [body].
  const GlossScreen({
    this.style,
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.scrollController,
  });

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a [GlossTopBar].
  final Widget? topBar;

  /// What stays at the bottom: the page's main action.
  final Widget? footer;

  /// Whether the page scrolls. Set it to false when [body] scrolls by itself,
  /// as a `ListView` does.
  final bool scroll;

  /// Whether [body] takes the whole width, without the page margins.
  final bool fullBleed;

  /// The page's scroll controller.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).screenStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final margin = GlossSpacing.pageMargin(width);
    final sheet =
        RawRoutePresentation.of(context) == RawRoutePresentation.sheet;
    final bar = topBar;
    final foot = footer;
    // A large title collapses into its bar as the page scrolls: the bar
    // stands pinned in the page's own scroll view.
    final GlossTopBar? pinned =
        scroll &&
            !sheet &&
            width < GlossMetrics.sidebarBreakpoint &&
            bar is GlossTopBar &&
            bar.large
        ? bar
        : null;
    // What the page keeps clear: the status bar with no bar over it, the
    // home indicator with no footer under it.
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              GlossSpacing.large + top,
              margin,
              GlossSpacing.extraLarge + RawShellInsets.of(context) + bottom,
            ),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: Alignment.topCenter,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: GlossSpacing.pageMeasure + 2 * margin,
              ),
              child: page,
            ),
          );
    final Widget content = pinned != null
        ? CustomScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              GlossSliverTopBar(bar: pinned),
              SliverToBoxAdapter(child: column),
            ],
          )
        : scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    final framed = width >= GlossMetrics.railBreakpoint && !sheet;
    final Widget laid = Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Column(
        mainAxisSize: sheet ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pinned == null) ?bar,
          if (sheet) Flexible(child: content) else Expanded(child: content),
          // The foot, under its hairline. A toast stands above it, as a
          // Scaffold keeps a snackbar above its persistent footer buttons.
          if (foot != null)
            RawToasterKeepClear(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const GlossDivider(),
                  // Its keys keep to the page's column: on a wide screen
                  // they end where the page's words do.
                  LayoutBuilder(
                    builder: (context, box) {
                      final inset = GlossSpacing.pageInset(width, box.maxWidth);
                      return Padding(
                        padding: EdgeInsets.fromLTRB(
                          inset,
                          GlossSpacing.medium,
                          inset,
                          GlossSpacing.medium + media.padding.bottom,
                        ),
                        child: framed
                            ? Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 360,
                                  ),
                                  child: foot,
                                ),
                              )
                            : foot,
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    // A sheet's glaze is its route's; a page stands on the porcelain.
    return RawStatusBarScrollToTop(
      child: sheet
          ? laid
          : GlossTheme.of(context).pageTexture.page(c.page, laid),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      );
  }
}

/// A page for a router, with Gloss's transition and, on iOS, swiping back.
/// Return it from a go_router route's `pageBuilder` with `state.pageKey`.
///
/// ```dart
/// GlossPage<void>(key: state.pageKey, child: const RecipePage())
/// ```
class GlossPage<T> extends Page<T> {
  /// A page of [child].
  const GlossPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page's content, usually a [GlossScreen].
  final Widget child;

  /// Whether it opens as a full-screen dialog, with a close button in place of
  /// back.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) {
    Widget current(BuildContext context) {
      // The page as it stands now: a router that updates it in place hands
      // the route the new one.
      final page = ModalRoute.of(context)?.settings;
      return page is GlossPage ? page.child : child;
    }

    return GlossPageRoute<T>(
      settings: this,
      fullscreenDialog: fullscreenDialog,
      builder: current,
    );
  }
}

/// A route with Gloss's transition and, on iOS, swiping back. [GlossApp] uses
/// it for its own routes; [GlossPage] is the one for a router.
///
/// ```dart
/// Navigator.of(context).push(GlossPageRoute<void>(builder: (context) => const RecipePage()))
/// ```
class GlossPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route for the page [builder] builds.
  GlossPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  static const _change = GlossPageTransitionsBuilder();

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
    child: GlossTheme.of(context).pageTexture
        .page(GlossTheme.of(context).colors.page, builder(context)),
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

// A list's end stretches on Android and nothing glows. On a desktop a scroll
// view takes Gloss's bar: a fine thumb in the ink of supporting text, which stands
// off the page, a well and a panel in light and dark.
class _GlossScrollBehavior extends ScrollBehavior {
  const _GlossScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => RawScrollbar(
      controller: details.controller,
      thumbColor: GlossTheme.of(context).colors.textSecondary
          .withValues(alpha: .6),
      thickness: 6,
      radius: const Radius.circular(3),
      child: child,
    ),
    TargetPlatform.android ||
    TargetPlatform.fuchsia ||
    TargetPlatform.iOS => child,
  };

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

// A pressed round button that fades in as a whole. A browser compiles a program for the
// first part that fades and one for the light on a pressed button. It would stop for them
// as the first menu opens.
Widget _drawnAhead(BuildContext context) {
  final colors = GlossTheme.of(context).colors;
  return Align(
    alignment: Alignment.topLeft,
    child: GlossSurface(
      decoration: GlossSurfaceDecoration.pearl(colors)
          .copyWith(focus: colors.focus, travel: 1),
      child: const SizedBox.square(dimension: 40),
    ),
  );
}
