/// Gloss's app frame: what an app's pages stand in. [GlossApp] (or a
/// [GlossHost] once over another app's navigator); [GlossAppShell] round the
/// app's places; [GlossScreen] round each page; [GlossPage] and
/// [GlossPageRoute] the route a push raises one in (a sheet's is
/// `GlossSheetPage`).
library;

import 'package:ui_core/ui_core.dart';

import 'parts/part_style.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/host.dart';

import 'display.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// A Gloss app: a [WidgetsApp] with Gloss installed, as `CupertinoApp`
/// is Cupertino's. One import draws an app, with no Material app around it.
///
/// It mounts a [GlossHost] over its navigator (the theme by day and by
/// night, the porcelain page, the toasts), pushes its [routes] and named
/// routes on a [GlossPageRoute] (Gloss's page motion), and gives every part
/// its words: ui_core's [RawWidgetsLocalizations], and the words a text
/// field's copy and paste menu reads. An app adds its languages through
/// [localizationsDelegates] and [supportedLocales]
/// (`RawWidgetsLocalizations.supportedLocales` holds ui_core's 30).
///
/// [theme] and [darkTheme] are the themes by day and by night (Gloss's own,
/// jade, when null; an app's own from [GlossThemeData.from]); the platform's
/// appearance picks one unless [brightness] pins it.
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
///
/// A `MaterialApp`, a `CupertinoApp` or a `WidgetsApp` takes Gloss as well:
/// put a [GlossHost] in its `builder:`.
class GlossApp extends StatefulWidget {
  /// A Gloss app on a [Navigator]: [home], [routes] and the route
  /// callbacks are [WidgetsApp]'s.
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

  /// A Gloss app on a [Router] ([routerConfig], or [routerDelegate] with
  /// its parser and provider), as `WidgetsApp.router` is.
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

  /// The router's parts in one (a go_router's config), as
  /// [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// What stands between Gloss and the app's navigator or router (a
  /// provider, a banner), as [WidgetsApp.builder]: built under the
  /// [GlossHost], so it reads the theme.
  final TransitionBuilder? builder;

  /// The app's name to the platform, as [WidgetsApp.title].
  final String title;

  /// Builds [title] in the app's language, as [WidgetsApp.onGenerateTitle].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour to the platform (its task switcher); null is the
  /// theme's brand colour.
  final Color? color;

  /// The theme by day; null is Gloss's own, jade ([GlossThemeData.light]).
  final GlossThemeData? theme;

  /// The theme by night; null is jade's ([GlossThemeData.dark]). An app's
  /// own brand gives both: [GlossThemeData.from] with each brightness.
  final GlossThemeData? darkTheme;

  /// Pins the appearance; null follows the platform's.
  final Brightness? brightness;

  /// How tight the controls stand, as [GlossHost.density].
  final GlossDensity? density;

  /// The app's language, as [WidgetsApp.locale]; null follows the device.
  final Locale? locale;

  /// The app's own words, before the ones the app adds itself (ui_core's),
  /// as [WidgetsApp.localizationsDelegates].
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

  /// How the app's scroll views scroll (their physics, the devices that
  /// drag them, their bar), as [WidgetsApp]'s scroll behaviour.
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
  final HeroController _heroes = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  // The app's words first, so its own override ui_core's; then
  // each language's reading direction (Flutter's widget words are English
  // alone, and read left to right in any language). The platform's own
  // words, for a text field's copy and paste menu, the theme gives where the
  // app gives none.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    _ReadingDirection.delegate,
  ];

  // Gloss over the app's navigator: the app's own builder under the
  // theme, so what it builds reads Gloss, and its scroll behaviour inside
  // the host's.
  Widget _host(BuildContext context, Widget? navigator) {
    Widget app = navigator ?? const SizedBox.shrink();
    if (widget.scrollBehavior case final behavior?) {
      app = ScrollConfiguration(behavior: behavior, child: app);
    }
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return GlossHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      density: widget.density,
      child: app,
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

// Flutter's English widget words, read in the language's own direction.
class _ReadingDirection extends DefaultWidgetsLocalizations {
  const _ReadingDirection(this.textDirection);

  @override
  final TextDirection textDirection;

  static const Set<String> _rightToLeft = {'ar', 'fa', 'he', 'ps', 'sd', 'ur'};

  static const LocalizationsDelegate<WidgetsLocalizations> delegate =
      _ReadingDirectionDelegate();
}

class _ReadingDirectionDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _ReadingDirectionDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _ReadingDirection(
          _ReadingDirection._rightToLeft.contains(locale.languageCode)
              ? TextDirection.rtl
              : TextDirection.ltr,
        ),
      );

  @override
  bool shouldReload(_ReadingDirectionDelegate old) => false;
}

/// The app's host, mounted once over its navigator (`WidgetsApp.builder`):
/// Gloss's theme for the brightness asked for, its toasts, its porcelain page
/// and the ink an app's own text reads in. [GlossApp] mounts one; under a
/// `MaterialApp`, a `CupertinoApp` or a `WidgetsApp`, give it the app's
/// `builder:`.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF0E7652), pageRouteBuilder: <T>(settings, builder) => GlossPageRoute<T>(settings: settings, builder: builder), builder: (context, child) => GlossHost(child: child!), home: const HomePage())
/// ```
class GlossHost extends StatelessWidget {
  /// Hosts [child] in [theme] or [darkTheme], as [brightness] (or the platform)
  /// asks; either left out is Gloss's own, jade, in that brightness. [density], when
  /// given, stands over both. The window's width changes none of them: the
  /// parts follow the width themselves.
  const GlossHost({
    super.key,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    required this.child,
  });

  /// The theme by day; null is jade's ([GlossThemeData.light]).
  final GlossThemeData? theme;

  /// The theme by night; null is jade's ([GlossThemeData.dark]).
  final GlossThemeData? darkTheme;

  /// The brightness to draw in; null follows the preview's or the
  /// platform's.
  final Brightness? brightness;

  /// How tight the controls stand, by day and by night; null keeps the
  /// theme's own (a palette's follows the platform: compact on a desktop).
  final GlossDensity? density;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final chosen =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        GlossThemeData.jade(wanted);
    final tight = density;
    final data = tight == null ? chosen : chosen.copyWith(density: tight);
    // Day to night, one palette to another: the app moves to the new theme
    // (at once under Reduce Motion), as MaterialApp's theme does.
    return AnimatedGlossTheme(
      data: data,
      child: GlossToaster(
        // The porcelain page, and the ink an app's own bare text reads in
        // (as CupertinoApp gives its theme's text style), each easing with
        // the theme.
        child: Builder(
          builder: (context) {
            final eased = GlossTheme.of(context);
            return eased.pageTexture.page(
              eased.colors.page,
              DefaultTextStyle(
                style: eased.textTheme.body.copyWith(color: eased.colors.ink),
                child: child,
              ),
            );
          },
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
      ..add(
        DiagnosticsProperty<GlossDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// A page: its [topBar] (a pushed page's way back stands in it), its [body]
/// on the porcelain in the page's margins, no wider than 1080 px, and its
/// [footer] fixed at its foot under a hairline: the page's one gel key in
/// reach. In a sheet it is as tall as its content allows and stands on the
/// sheet's glaze. A large [GlossTopBar] on a page that scrolls is pinned in
/// the page's scroll view ([GlossSliverTopBar]): its large title collapses
/// into the bar as the page scrolls.
///
/// ```dart
/// GlossScreen(topBar: GlossTopBar(title: Text('Recipe'), leading: GlossTopBar.autoLeading(context)), body: const Text('Serves two.'))
/// ```
class GlossScreen extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.screenStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

  /// The bar over it, usually a [GlossTopBar]; null on a root that opens on
  /// its own head.
  final Widget? topBar;

  /// What stands fixed at the foot: the page's one action, a gel key.
  final Widget? footer;

  /// Whether the page scrolls; false gives [body] the height left, to
  /// scroll itself.
  final bool scroll;

  /// Whether [body] takes the whole width with no margins of the page's.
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
              GlossSpacing.extraLarge + ShellInsets.of(context) + bottom,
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
    return sheet ? laid : GlossTheme.of(context).pageTexture.page(c.page, laid);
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

/// The router's page for a route pushed over a root: its screen on the
/// porcelain, changed in Gloss's way ([GlossPageTransitionsBuilder]): it
/// rises a short way into place on a settling spring while the page under
/// it sinks back and dims; going back is the reverse. On iOS it pops with
/// iOS's swipe back from the leading edge too. A go_router route's
/// `pageBuilder` returns it with the route's `state.pageKey`.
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

  /// The page's screen, usually a [GlossScreen].
  final Widget child;

  /// Whether it is raised as a whole-screen dialog, closed rather than gone
  /// back from.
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

/// A page pushed in Gloss's way: an opaque page on the porcelain, rising a
/// short way into place on a settling spring while the page under it sinks
/// back and dims ([GlossPageTransitionsBuilder], whatever the app's Material
/// theme says), with iOS's swipe back from the leading edge on iOS. [GlossApp]
/// pushes every page on one; [GlossPage] is the router's.
///
/// ```dart
/// Navigator.of(context).push(GlossPageRoute<void>(builder: (context) => const RecipePage()))
/// ```
class GlossPageRoute<T> extends PageRoute<T> {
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
    child: GlossTheme.of(context).pageTexture
        .page(GlossTheme.of(context).colors.page, builder(context)),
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
