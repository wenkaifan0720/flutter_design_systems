/// Brutal's app frame: what an app's pages stand in. [BrutalApp] the app;
/// [BrutalHost] once over the navigator of any other app widget;
/// [BrutalScreen] round each page; [BrutalPage] the route a push raises one
/// in (a sheet's is `BrutalSheetPage`), or [BrutalPageRoute] for
/// `Navigator.push`. The app's places are [BrutalScaffold]'s.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_host/ui_core_host.dart';
import 'package:ui_core/ui_core.dart';

import 'lists.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'shared/platform_words.dart';
import 'theme.dart';

/// The widest a page's content stands, inside its margins.
const double _pageWidth = 1200;

/// The app's host, mounted once over its navigator (`WidgetsApp.builder`):
/// Brutal's theme for the brightness asked for, its toasts and the page
/// colour of its palette. A new brightness or palette moves: every colour
/// of the page lerps to it (at once under Reduce Motion).
///
/// ```dart
/// MaterialApp(builder: (context, child) => BrutalHost(child: child!))
/// ```
class BrutalHost extends StatelessWidget {
  /// Hosts [child] in [theme] or [darkTheme], as [brightness] (or the platform)
  /// asks; either left out is [palette] in that brightness.
  const BrutalHost({
    super.key,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    required this.child,
  });

  /// The palette by day and by night where [theme] or [darkTheme] is null:
  /// [BrutalThemeData.defaultPalette] or one of the app's own (the app's
  /// stored choice); null, Brutal's own.
  final RawNamedPalette? palette;

  /// The theme by day.
  final BrutalThemeData? theme;

  /// The theme by night.
  final BrutalThemeData? darkTheme;

  /// The brightness to draw in; null follows the preview's or the
  /// platform's.
  final Brightness? brightness;

  /// How tight every part stands, by day and by night: given, it holds over
  /// [theme]'s and [darkTheme]'s own, so a palette's presets need no
  /// rebuilding for it; null keeps each theme's (a preset's is the
  /// platform's, [BrutalDensity.adaptivePlatformDensity]).
  final BrutalDensity? density;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final given =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        BrutalThemeData.fromPalette(
          palette ?? BrutalThemeData.defaultPalette,
          wanted,
        );
    final data = density == null || given.density == density
        ? given
        : given.copyWith(density: density);
    return AnimatedBrutalTheme(
      data: data,
      child: BrutalToaster(
        child: Builder(
          builder: (context) => ColoredBox(
            color: BrutalTheme.of(context).colors.paper,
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
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalThemeData>(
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
        DiagnosticsProperty<BrutalDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// A Brutal app: Flutter's [WidgetsApp] with what Brutal asks of it, as
/// `CupertinoApp` is Cupertino's. It hosts the app in [BrutalHost] (the
/// theme for the brightness in force, the layer toasts show in, the page),
/// raises each route and named route in Brutal's page change (the iOS swipe
/// back included), gives Hero flights their controller, scrolls with
/// Brutal's square bar ([BrutalScrollBehavior]), and gives the parts their
/// words: ui_core's
/// [RawWidgetsLocalizations] in the reader's language, and the Material and
/// Cupertino words a text field's selection menu reads. An app needs no
/// other app widget and no Material import.
///
/// [theme] and [darkTheme] are the themes by day and by night; either left
/// out is [palette] in that brightness (Brutal's own palette when [palette]
/// is null). [brightness] pins one; null follows the device. [density], when
/// given, stands over both.
///
/// `MaterialApp`, `CupertinoApp` or [WidgetsApp] with
/// `builder: (context, child) => BrutalHost(child: child!)` hosts Brutal too.
///
/// ```dart
/// BrutalApp(home: const BrutalScreen(topBar: BrutalAppBar(title: Text('Books')), body: BrutalListTile(title: Text('Stoner'))))
/// ```
class BrutalApp extends StatefulWidget {
  /// An app whose navigator opens on [home] or [initialRoute] and builds
  /// [routes] and [onGenerateRoute]'s pages in Brutal's page change.
  const BrutalApp({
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
  /// [routeInformationProvider]. Its pages are the router's; a [BrutalPage]
  /// raises one in Brutal's page change.
  const BrutalApp.router({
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

  /// The app's named routes, each raised in Brutal's page change.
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

  /// Builds over the navigator, inside Brutal's host: [BrutalTheme.of] and
  /// `showBrutalToast` work from it.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the operating system's task switcher; null, the
  /// accent by day.
  final Color? color;

  /// The theme by day; null, [palette] by day.
  final BrutalThemeData? theme;

  /// The theme by night; null, [palette] by night.
  final BrutalThemeData? darkTheme;

  /// The palette by day and by night where [theme] or [darkTheme] is null:
  /// the app's own (built with `RawNamedPalette`); null, Brutal's own.
  final RawNamedPalette? palette;

  /// The brightness to draw in; null follows the device.
  final Brightness? brightness;

  /// How tight the controls stand, by day and by night; null keeps the
  /// theme's own.
  final BrutalDensity? density;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// The app's own delegates, ahead of Brutal's: one for a type Brutal also
  /// gives (Material's words, say) is the one used.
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

  /// How the app's scroll views scroll; null, [BrutalScrollBehavior]: Brutal's
  /// thin bar on a desktop, the stretch on Android.
  final ScrollBehavior? scrollBehavior;

  @override
  State<BrutalApp> createState() => _BrutalAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalThemeData>(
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
        DiagnosticsProperty<BrutalDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

class _BrutalAppState extends State<BrutalApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  // The app's delegates first (the first of a type is the one loaded), then
  // ui_core's words and the Material and Cupertino words Brutal's text field
  // and its selection menu read.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    brutalWidgetsWords,
    brutalMaterialWords,
    brutalCupertinoWords,
  ];

  Color get _color =>
      widget.color ??
      (widget.theme ??
              (widget.palette == null
                  ? BrutalThemeData.light()
                  : BrutalThemeData.fromPalette(
                      widget.palette!,
                      Brightness.light,
                    )))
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
    return BrutalHost(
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

  // A route the navigator builds (home, a named route): a Brutal page.
  PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
      BrutalPageRoute<T>(settings: settings, builder: builder);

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
          BrutalScrollBehavior(
            (widget.theme ?? BrutalThemeData.light()).colors.inkMuted,
          ),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}

/// A page: its [topBar] (a pushed page's way back stands in it), its [body]
/// in the page's margins on the 4 px grid, no wider than 1200 px, and its
/// [footer] fixed at its foot on a rule. In a sheet it is as tall as its
/// content allows and stands on the sheet's face.
///
/// ```dart
/// BrutalScreen(topBar: BrutalAppBar(title: Text('Event'), leading: BrutalAppBar.autoLeading(context)), body: const Text('Doors at eight.'))
/// ```
class BrutalScreen extends StatelessWidget {
  /// A page of [body].
  const BrutalScreen({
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

  /// The bar over it, usually a [BrutalAppBar]; null on a root that opens
  /// on its own head.
  final Widget? topBar;

  /// What stands fixed at the foot, on a rule: the page's one action.
  final Widget? footer;

  /// Whether the page scrolls; false gives [body] the height left, to
  /// scroll itself.
  final bool scroll;

  /// Whether [body] takes the whole width with no margins of the page's.
  final bool fullBleed;

  /// The page's scroll controller.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final margin = BrutalSpacing.pageMargin(width);
    final sheet =
        RawRoutePresentation.of(context) == RawRoutePresentation.sheet;
    final bar = topBar;
    final foot = footer;
    // What the page keeps clear: the status bar with no bar over it, the
    // shell's act over a root, the home indicator with no footer under it.
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              BrutalSpacing.large + top,
              margin,
              BrutalSpacing.huge + RawShellInsets.of(context) + bottom,
            ),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: Alignment.topCenter,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _pageWidth + 2 * margin),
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
    final framed = width >= 600 && !sheet;
    return ColoredBox(
      color: sheet ? c.surface : c.paper,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Column(
          mainAxisSize: sheet ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?bar,
            if (sheet) Flexible(child: content) else Expanded(child: content),
            // The foot, on its rule. A toast stands above it, as a Scaffold
            // keeps a snackbar above its persistent footer buttons.
            if (foot != null)
              RawToasterKeepClear(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrutalRule(),
                    // Its action ends on the page column's end edge: past
                    // the column's widest the page centres it.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final side =
                            margin +
                            (constraints.maxWidth - (_pageWidth + 2 * margin))
                                    .clamp(0.0, double.infinity) /
                                2;
                        return Padding(
                          padding: EdgeInsets.fromLTRB(
                            side,
                            BrutalSpacing.regular,
                            side,
                            BrutalSpacing.regular + media.padding.bottom,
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
      ),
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

/// The router's page for a route pushed over a root: its screen on the
/// white page, changed in Brutal's way ([BrutalPageTransitionsBuilder]): it
/// slides a short way in from the end side over the page it covers, which
/// stays where it is; going back is the reverse. On iOS it pops with iOS's
/// swipe back from the leading edge too. A go_router route's
/// `pageBuilder` returns it with the route's `state.pageKey`.
///
/// ```dart
/// BrutalPage<void>(key: state.pageKey, child: const EventPage())
/// ```
class BrutalPage<T> extends Page<T> {
  /// A page of [child].
  const BrutalPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page's screen, usually a [BrutalScreen].
  final Widget child;

  /// Whether it is raised as a whole-screen dialog, closed rather than
  /// gone back from.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) {
    Widget current(BuildContext context) {
      // The page as it stands now: a router that updates it in place hands
      // the route the new one.
      final page = ModalRoute.of(context)?.settings;
      return ColoredBox(
        color: BrutalTheme.of(context).colors.paper,
        child: page is BrutalPage ? page.child : child,
      );
    }

    return BrutalPageRoute<T>(
      settings: this,
      fullscreenDialog: fullscreenDialog,
      builder: current,
    );
  }
}

/// Brutal's page change, for a page pushed over another and its way back.
/// The new page slides [travel] in from the end side (a whole-screen dialog
/// rises it from below) over the page it covers, which stays where it is;
/// it is solid within the first part of its move, so the page beneath never
/// shows through it for long, and it stops dead. Going back is the reverse.
/// With Reduce Motion it cuts. A switch between an app's places (its tabs,
/// its side bar) is no page change: the shell swaps them in place.
///
/// [BrutalPage] changes this way on every platform, on iOS with iOS's swipe
/// back from the leading edge round it, and so does a `MaterialPageRoute`
/// under a [BrutalTheme] in the app's `builder:`, from the material library
/// Brutal is built on. An app's own theme gives it [brutalPageTransitions].
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: brutalPageTransitions))
/// ```
class BrutalPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Brutal's page change.
  const BrutalPageTransitionsBuilder();

  /// How far a page moves: a short way, never across the screen.
  static const double travel = 24;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 240);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 200);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _PageArrive(
    animation: animation,
    rises: route.fullscreenDialog,
    child: child,
  );
}

/// Brutal's page change on every platform, with iOS's swipe back from the
/// screen's leading edge round it there (ui_core's
/// [SwipeBackPageTransitionsBuilder]): the builders for a `PageTransitionsTheme`, Flutter's material library's or
/// the one Brutal is built on (they are widgets-level builders, so one map
/// fits both). [BrutalTheme] puts them in the Material theme it lays; an app
/// on Flutter's own `MaterialApp`, whose `MaterialPageRoute` reads only the
/// app's own theme, gives them to its `ThemeData`.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: brutalPageTransitions)), home: const Home())
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> brutalPageTransitions = {
  TargetPlatform.android: BrutalPageTransitionsBuilder(),
  TargetPlatform.fuchsia: BrutalPageTransitionsBuilder(),
  // iOS's swipe back from the screen's edge, round Brutal's push.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    BrutalPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: BrutalPageTransitionsBuilder(),
  TargetPlatform.macOS: BrutalPageTransitionsBuilder(),
  TargetPlatform.windows: BrutalPageTransitionsBuilder(),
};

/// A Brutal page pushed with `Navigator.push`, as `MaterialPageRoute` is a
/// Material app's: an opaque page, changed by [BrutalPageTransitionsBuilder]
/// (with iOS's swipe back from the leading edge on iOS) whatever the app's
/// Material theme says. [BrutalApp] raises its home and its named routes in
/// it, and a [BrutalPage] is its page in a router's list.
///
/// ```dart
/// Navigator.of(context).push(BrutalPageRoute<void>(builder: (context) => const BrutalScreen(topBar: BrutalAppBar(title: Text('Stoner')), body: Text('John Williams'))))
/// ```
class BrutalPageRoute<T> extends PageRoute<T> {
  /// A route whose page [builder] builds.
  BrutalPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  static const _change = BrutalPageTransitionsBuilder();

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

/// A page arriving (and, reversed, leaving): [BrutalPageTransitionsBuilder.travel]
/// from the end side, or from below when it [rises], solid within the first
/// part of its move.
class _PageArrive extends StatefulWidget {
  const _PageArrive({
    required this.animation,
    required this.rises,
    required this.child,
  });

  final Animation<double> animation;
  final bool rises;
  final Widget child;

  @override
  State<_PageArrive> createState() => _PageArriveState();
}

class _PageArriveState extends State<_PageArrive> {
  late CurvedAnimation _move = _curve();
  late CurvedAnimation _solid = _solidCurve();

  CurvedAnimation _curve() => CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  CurvedAnimation _solidCurve() =>
      CurvedAnimation(parent: widget.animation, curve: const Interval(0, 0.3));

  @override
  void didUpdateWidget(_PageArrive old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _move.dispose();
      _solid.dispose();
      _move = _curve();
      _solid = _solidCurve();
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _solid.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (rawReduceMotionOf(context)) {
      return widget.child;
    }
    final end = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    const travel = BrutalPageTransitionsBuilder.travel;
    return FadeTransition(
      opacity: _solid,
      child: AnimatedBuilder(
        animation: _move,
        builder: (context, child) {
          final left = travel * (1 - _move.value);
          return Transform.translate(
            offset: widget.rises ? Offset(0, left) : Offset(end * left, 0),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
