/// Clay's app frame: what an app's pages stand in. [ClayApp] the app;
/// [ClayHost] once over the navigator of any other app widget; [ClayScreen]
/// round each page; [ClayPage] the route a push raises one in (a sheet's is
/// `ClaySheetPage`), or [ClayPageRoute] for `Navigator.push`.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/page_column.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// The app's host, mounted once over its navigator (`WidgetsApp.builder`):
/// Clay's theme for the brightness asked for, in the [palette] chosen, its
/// toasts and its background. A change of brightness or palette moves across,
/// as a Material app's theme change does.
///
/// ```dart
/// MaterialApp(builder: (context, child) => ClayHost(child: child!))
/// ```
class ClayHost extends StatelessWidget {
  /// Hosts [child] in [theme] or [darkTheme], as [brightness] (or the platform)
  /// asks; either left out is [palette] in that brightness. [density], when
  /// given, stands over both. The window's width changes none of them: the
  /// parts follow the width themselves.
  const ClayHost({
    super.key,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.density,
    required this.child,
  });

  /// The theme in light mode.
  final ClayThemeData? theme;

  /// The theme in dark mode.
  final ClayThemeData? darkTheme;

  /// The palette in light and dark mode where [theme] or [darkTheme] is null:
  /// [ClayThemeData.defaultPalette] or one of the app's own (the app's stored
  /// choice); null, Clay's own.
  final RawNamedPalette? palette;

  /// The brightness to draw in; null follows the preview's or the
  /// platform's.
  final Brightness? brightness;

  /// How tight the controls stand, in light and dark mode; null keeps the
  /// theme's own (a palette's follows the platform: compact on a desktop).
  final ClayDensity? density;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final chosen =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        ClayThemeData.fromPalette(
          palette ?? ClayThemeData.defaultPalette,
          wanted,
        );
    final tight = density;
    final data = tight == null ? chosen : chosen.copyWith(density: tight);
    return AnimatedClayTheme(
      data: data,
      child: ClayToaster(
        child: Builder(
          builder: (context) => ColoredBox(
            color: ClayTheme.of(context).colors.background,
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
        DiagnosticsProperty<ClayThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ClayThemeData>(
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
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// A Clay app: Flutter's [WidgetsApp] with what Clay asks of it, as
/// `CupertinoApp` is Cupertino's. It hosts the app in [ClayHost] (the theme for
/// the brightness in force, the layer toasts show in, the background), raises
/// each route and named route in Clay's page change (the iOS swipe back
/// included), gives Hero flights their controller, scrolls with Clay's bar
/// ([ClayScrollBehavior]), and gives the parts their words: ui_core's
/// [RawWidgetsLocalizations.delegates], its own words and Flutter's widget
/// words in the reader's language. An app needs no other app widget and no
/// Material import. Material or Cupertino widgets of the app's own under it
/// read their own words: the app adds their delegates to
/// [localizationsDelegates].
///
/// [theme] and [darkTheme] are the themes in light and dark mode; either left
/// out is [palette] in that brightness (Clay's own palette when [palette] is
/// null). [brightness] pins one; null follows the device. [density], when
/// given, stands over both.
///
/// `MaterialApp`, `CupertinoApp` or [WidgetsApp] with
/// `builder: (context, child) => ClayHost(child: child!)` hosts Clay too.
///
/// ```dart
/// ClayApp(home: const ClayScreen(topBar: ClayTopBar(title: Text('Books')), body: ClayGroup(children: [ClayListTile(title: Text('Stoner'))])))
/// ```
class ClayApp extends StatefulWidget {
  /// An app whose navigator opens on [home] or [initialRoute] and builds
  /// [routes] and [onGenerateRoute]'s pages in Clay's page change.
  const ClayApp({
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

  /// An app on a [Router]: [routerConfig] (a go_router's, say), or
  /// [routerDelegate] with [routeInformationParser] and
  /// [routeInformationProvider]. Its pages are the router's; a [ClayPage]
  /// raises one in Clay's page change.
  const ClayApp.router({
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

  /// The app's named routes, each raised in Clay's page change.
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

  /// Builds over the navigator, inside Clay's host: [ClayTheme.of] and
  /// `showClayToast` work from it.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the operating system's task switcher; null, the
  /// accent in light mode.
  final Color? color;

  /// The theme in light mode; null, [palette] in light mode.
  final ClayThemeData? theme;

  /// The theme in dark mode; null, [palette] in dark mode.
  final ClayThemeData? darkTheme;

  /// The palette in light and dark mode where [theme] or [darkTheme] is null:
  /// the app's own (built with `RawNamedPalette`); null, Clay's own.
  final RawNamedPalette? palette;

  /// The brightness to draw in; null follows the device.
  final Brightness? brightness;

  /// How tight the controls stand, in light and dark mode; null keeps the
  /// theme's own.
  final ClayDensity? density;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// The app's own delegates, ahead of Clay's: one for a type Clay also
  /// gives (Flutter's widget words, say) is the one used.
  ///
  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the app's locale from the device's first one when
  /// [localeListResolutionCallback] is null or gives none, as
  /// [WidgetsApp.localeResolutionCallback] does.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The locales the app speaks; `RawWidgetsLocalizations.supportedLocales`
  /// is ui_core's thirty.
  ///
  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Whether a performance overlay stands over the app, as
  /// [WidgetsApp.showPerformanceOverlay] shows it.
  final bool showPerformanceOverlay;

  /// Whether the app shows what the semantics tree reports instead of
  /// itself, as [WidgetsApp.showSemanticsDebugger] does.
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How the app's scroll views scroll; null, [ClayScrollBehavior]: Clay's
  /// thin bar on a desktop, the stretch on Android.
  final ScrollBehavior? scrollBehavior;

  @override
  State<ClayApp> createState() => _ClayAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ClayThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ClayThemeData>(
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
      ..add(
        DiagnosticsProperty<ClayDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

class _ClayAppState extends State<ClayApp> {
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
              (widget.palette == null
                  ? ClayThemeData.clay(Brightness.light)
                  : ClayThemeData.fromPalette(
                      widget.palette!,
                      Brightness.light,
                    )))
          .colors
          .accent;

  Widget _host(BuildContext context, Widget? child) {
    final page = child ?? const SizedBox.shrink();
    final behavior = widget.scrollBehavior;
    // An app's own behaviour stands under the theme's, which would hide it.
    final app = behavior == null
        ? page
        : ScrollConfiguration(behavior: behavior, child: page);
    final own = widget.builder;
    return ClayHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      density: widget.density,
      child: own == null
          ? app
          : Builder(builder: (context) => own(context, app)),
    );
  }

  // A route the navigator builds (home, a named route): a Clay page.
  PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
      ClayPageRoute<T>(settings: settings, builder: builder);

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
          ClayScrollBehavior(
            (widget.theme ?? ClayThemeData.clay(Brightness.light))
                .colors
                .textSecondary,
          ),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}

/// A page: its [topBar] (a pushed page's way back stands in it), its [body]
/// on the background in the page's margins, no wider than 1080 px (or
/// [maxWidth], from the start of that column), and its [footer], the page's
/// one coral key.
///
/// On a phone (under 600 wide) the footer takes the page's width, fixed at
/// its foot in the thumb's reach, the page fading into the background above it.
/// From 600 wide, beside a rail or a sidebar, its keys keep their own width
/// at the start of the page's column and follow the body, as a form's submit
/// follows its fields: right under the body's end while the body is shorter
/// than the window, at the window's foot (the page fading above them) once
/// it is taller. With [scroll] false the body takes the height left, so the
/// footer stands at the foot at every width. A toast stands above a footer
/// at the foot, as a Scaffold keeps a snackbar above its persistent footer
/// buttons. In a sheet it is as tall as its content allows and stands on the
/// sheet's clay.
///
/// Under a [topBar] the body starts a small step below the bar, which holds
/// the space under its title itself; with no bar it starts below the status
/// bar, a large step down. Once the page scrolls, it fades into the ground
/// under the bar as it does over a footer.
///
/// ```dart
/// ClayScreen(topBar: ClayTopBar(title: const Text('Drink water'), leading: ClayTopBar.autoLeading(context)), body: const Text('Eight glasses a day.'))
/// ```
class ClayScreen extends StatelessWidget {
  /// A page of [body].
  const ClayScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.scrollController,
    this.maxWidth,
  }) : assert(maxWidth == null || maxWidth > 0);

  /// The page's content.
  final Widget body;

  /// The bar over it, usually a [ClayTopBar]; null on a root that opens on
  /// its own head.
  final Widget? topBar;

  /// The page's one action, a coral key. On a phone it takes the page's
  /// width at the page's foot; from 600 wide it is as wide as its keys, at
  /// the start of the page's column, right under the body (at the window's
  /// foot once the body is taller than the window).
  final Widget? footer;

  /// Whether the page scrolls; false gives [body] the height left, to
  /// scroll itself.
  final bool scroll;

  /// Whether [body] takes the whole width with no margins of the page's.
  final bool fullBleed;

  /// The page's scroll controller.
  final ScrollController? scrollController;

  /// The widest the page's own column stands, inside its margins, at the
  /// start of the page's column: [ClayMetrics.readingWidth] for a list or a
  /// form a reader follows down the page. The [topBar] (its title, its
  /// actions, a large title and what stands under it) and the [footer] stand
  /// on the same column, so the bar's actions end where the body does, left
  /// to right and right to left, and toasts keep clear of the footer on it.
  /// Null: the page's column, [ClayMetrics.pageWidth]; a wider value stands
  /// at that width. With [fullBleed] it is left out: the body takes the
  /// whole width, and the bar and the footer the page's column.
  ///
  /// ```dart
  /// ClayScreen(maxWidth: ClayMetrics.readingWidth, topBar: const ClayTopBar(title: Text('Add a book')), body: const Text('Title, author, format.'))
  /// ```
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final ground = theme.colors.background;
    final own =
        fullBleed || maxWidth == null || maxWidth! >= ClayMetrics.pageWidth
        ? null
        : maxWidth;
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final margin = ClaySpacing.pageMargin(width);
    final sheet =
        RawRoutePresentation.of(context) == RawRoutePresentation.sheet;
    final bar = topBar;
    final foot = footer;
    // What the page keeps clear: the status bar with no bar over it, the
    // home indicator with no footer under it.
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              (bar == null ? ClaySpacing.large : ClaySpacing.small) + top,
              margin,
              ClaySpacing.extraLarge + RawShellInsets.of(context) + bottom,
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
                maxWidth: ClayMetrics.pageWidth + 2 * margin,
              ),
              child: clayOwnColumn(
                margin: margin,
                maxWidth: own,
                heightFactor: scroll ? 1 : null,
                child: page,
              ),
            ),
          );
    final Widget content = scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    final framed = width >= ClayMetrics.railBreakpoint && !sheet;
    // Beside a rail or a sidebar a scrolling page's footer follows its body,
    // as in a sheet: right under it while the body is shorter than the
    // window, at the window's foot once it is taller.
    final follows = framed && scroll && foot != null;
    // Over a footer the page fades into the ground rather than stopping at
    // a line, as it does above the dock.
    // The body stands in the same place in the tree with a footer and
    // without one: it keeps its scroll and its focus as a footer comes or
    // goes.
    final Widget above = sheet
        ? content
        : Stack(
            fit: follows ? StackFit.loose : StackFit.passthrough,
            children: [
              content,
              if (foot != null)
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: 0,
                  height: ClaySpacing.large,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [ground.withValues(alpha: 0), ground],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
    // Under the bar the page fades into the ground once it scrolls, as it
    // does over a footer, rather than stopping at an unseen line.
    final Widget under = bar == null || !scroll || sheet
        ? above
        : _FadeUnderBar(ground: ground, child: above);
    final Widget laid = Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Column(
        mainAxisSize: sheet ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (bar != null) ClayPageColumn(maxWidth: own, child: bar),
          Flexible(
            fit: sheet || follows ? FlexFit.loose : FlexFit.tight,
            child: under,
          ),
          if (foot != null)
            // Toasts stand above the foot, as above the dock, which is kept
            // clear on the page's column (its own, when it has one). On a
            // phone page its key takes the page's width; beside a rail or a
            // sidebar its keys start where the page's column does, under the
            // fields of a form however wide it is.
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ClayMetrics.pageWidth + 2 * margin,
                ),
                child: clayOwnColumn(
                  margin: margin,
                  maxWidth: own,
                  child: RawToasterKeepClear(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        ClaySpacing.medium,
                        margin,
                        ClaySpacing.medium + media.padding.bottom,
                      ),
                      child: framed
                          ? Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: IntrinsicWidth(child: foot),
                            )
                          : sheet
                          ? foot
                          : SizedBox(width: double.infinity, child: foot),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    // A sheet's clay is its route's; a page stands on the ground.
    return sheet ? laid : ColoredBox(color: ground, child: laid);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      );
  }
}

// The page's fade under its bar: none at the top of the page, the full
// fade once the page has scrolled its height.
class _FadeUnderBar extends StatefulWidget {
  const _FadeUnderBar({required this.ground, required this.child});

  final Color ground;
  final Widget child;

  @override
  State<_FadeUnderBar> createState() => _FadeUnderBarState();
}

class _FadeUnderBarState extends State<_FadeUnderBar> {
  double _shade = 0;

  bool _read(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    final shade = (metrics.pixels / ClaySpacing.large).clamp(0.0, 1.0);
    if (shade != _shade) setState(() => _shade = shade);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _read(n.metrics, n.depth),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _read(n.metrics, n.depth),
          child: Stack(
            children: [
              widget.child,
              PositionedDirectional(
                start: 0,
                end: 0,
                top: 0,
                height: ClaySpacing.large,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          widget.ground.withValues(alpha: _shade),
                          widget.ground.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

/// The router's page for a route pushed over a root: its screen on the
/// background, changed in Clay's way ([ClayPageTransitionsBuilder]). On iOS it
/// pops with iOS's swipe back from the leading edge too. A go_router
/// route's `pageBuilder` returns it with the route's `state.pageKey`.
///
/// ```dart
/// ClayPage<void>(key: state.pageKey, child: const HabitPage())
/// ```
class ClayPage<T> extends Page<T> {
  /// A page of [child].
  const ClayPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page's screen, usually a [ClayScreen].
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
      return page is ClayPage ? page.child : child;
    }

    return ClayPageRoute<T>(
      settings: this,
      fullscreenDialog: fullscreenDialog,
      builder: current,
    );
  }
}

/// A Clay page pushed with `Navigator.push`, as `MaterialPageRoute` is a
/// Material app's: an opaque page on Clay's background, changed by
/// [ClayPageTransitionsBuilder] (with iOS's swipe back from the leading edge
/// on iOS). [ClayApp] raises its home
/// and its named routes in it, and a [ClayPage] is its page in a router's
/// list.
///
/// ```dart
/// Navigator.of(context).push(ClayPageRoute<void>(builder: (context) => const ClayScreen(topBar: ClayTopBar(title: Text('Stoner')), body: Text('John Williams'))))
/// ```
class ClayPageRoute<T> extends PageRoute<T> {
  /// A route whose page [builder] builds.
  ClayPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  static const _change = ClayPageTransitionsBuilder();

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
    child: ColoredBox(
      color: ClayTheme.of(context).colors.background,
      child: builder(context),
    ),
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
