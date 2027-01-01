/// What an app is built with: [BrutalApp] for the app, [BrutalHost] in another
/// app widget, [BrutalScreen] for a page, and [BrutalPage] or [BrutalPageRoute]
/// to open one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'lists.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'theme.dart';

/// The greatest width of a page's content.
const double _pageWidth = 1200;

/// Brutalism for an app that isn't a [BrutalApp]: the theme, the toasts and the
/// colour behind the pages.
///
/// Put it once into the `builder` of the app. When the brightness or the
/// palette changes, the colours change gradually, or at once with Reduce
/// Motion.
///
/// ```dart
/// MaterialApp(builder: (context, child) => BrutalHost(child: child!))
/// ```
class BrutalHost extends StatelessWidget {
  /// Gives [child] the [theme] or the [darkTheme]; one that is null is made
  /// from [palette].
  const BrutalHost({
    super.key,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    this.device,
    required this.child,
  });

  /// The colours when [theme] or [darkTheme] is null:
  /// [BrutalThemeData.defaultPalette], which null uses too, or your own.
  final RawNamedPalette? palette;

  /// The theme for light mode.
  final BrutalThemeData? theme;

  /// The theme for dark mode.
  final BrutalThemeData? darkTheme;

  /// Light or dark; null follows the device.
  final Brightness? brightness;

  /// How close the controls are, for both themes; null keeps that of each
  /// theme, by default the platform's
  /// ([BrutalDensity.adaptivePlatformDensity]).
  final BrutalDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `BrutalDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [BrutalTheme] around it.
  final BrutalDevice? device;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final given =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        BrutalThemeData.fromPalette(
          palette ?? BrutalThemeData.defaultPalette,
          wanted,
        );
    final data = density == null && device == null
        ? given
        : given.copyWith(density: density, device: device);
    return AnimatedBrutalTheme(
      data: data,
      child: BrutalToaster(
        child: Builder(
          builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(BrutalTheme.of(context).colors.paper),
            child: ColoredBox(
              color: BrutalTheme.of(context).colors.paper,
              child: child,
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
      ..add(EnumProperty<BrutalDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalDensity>(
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

/// An app in Brutalism, as `CupertinoApp` is one in Cupertino.
///
/// It gives the app its theme, its toasts, page changes with iOS's swipe back,
/// scrollbars, and the texts of its components in the user's language. An app
/// needs no other app widget and no Material import.
///
/// [theme] and [darkTheme] are the themes; one that is null is made from
/// [palette]. [brightness] chooses one, or else the device does. For Material
/// or Cupertino widgets in it, add their delegates to [localizationsDelegates].
///
/// ```dart
/// BrutalApp(home: const BrutalScreen(topBar: BrutalAppBar(title: Text('Books')), body: BrutalListTile(title: Text('Stoner'))))
/// ```
class BrutalApp extends StatefulWidget {
  /// An app that starts with [home] or [initialRoute] and opens the pages of
  /// [routes] and [onGenerateRoute].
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

  /// An app with a [Router], as from go_router: with a [routerConfig], or a
  /// [routerDelegate] and what belongs to it. A [BrutalPage] opens a page of it
  /// in Brutalism's way.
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

  /// The pages of the app by their names.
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

  /// Builds something around all pages, below the theme and the toasts.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The colour of the app in the list of open apps; null uses the accent
  /// colour of light mode.
  final Color? color;

  /// The theme for light mode; null uses [palette].
  final BrutalThemeData? theme;

  /// The theme for dark mode; null uses [palette].
  final BrutalThemeData? darkTheme;

  /// The colours when [theme] or [darkTheme] is null; null uses Brutalism's
  /// own.
  final RawNamedPalette? palette;

  /// Light or dark; null follows the device.
  final Brightness? brightness;

  /// How close the controls are, for both themes; null keeps that of each
  /// theme.
  final BrutalDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `BrutalDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [BrutalTheme] around it.
  final BrutalDevice? device;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// Your own delegates, which come before Brutalism's.
  ///
  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the language from the first one of the device when
  /// [localeListResolutionCallback] is null or chooses none, as
  /// [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app. `RawWidgetsLocalizations.supportedLocales` has
  /// the thirty that ui_core knows.
  ///
  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Whether Flutter's performance graphs are shown over the app, as with
  /// [WidgetsApp.showPerformanceOverlay].
  final bool showPerformanceOverlay;

  /// Whether the app shows what a screen reader gets instead of itself, as with
  /// [WidgetsApp.showSemanticsDebugger].
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How scroll views look and scroll; null uses [BrutalScrollBehavior].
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
      ..add(EnumProperty<BrutalDevice>('device', device, defaultValue: null))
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
      device: widget.device,
      child: FocusTraversalGroup(
        policy: _order,
        child: own == null
            ? app
            : Builder(builder: (context) => own(context, app)),
      ),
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
            (widget.theme ?? BrutalThemeData.light()).colors.textMuted,
          ),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}

/// A page: a [topBar], a [body] with space at its sides, at most 1200 wide, and
/// a [footer] that stays at the bottom.
///
/// In a sheet it is only as tall as its content.
///
/// ```dart
/// BrutalScreen(topBar: BrutalAppBar(title: Text('Event'), leading: BrutalAppBar.autoLeading(context)), body: const Text('Doors at eight.'))
/// ```
class BrutalScreen extends StatelessWidget {
  /// A page with [body].
  const BrutalScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.scrollController,
  });

  /// The content.
  final Widget body;

  /// The bar at the top, usually a [BrutalAppBar]; null for none.
  final Widget? topBar;

  /// What stays at the bottom below a line, such as the page's main button.
  final Widget? footer;

  /// Whether the page scrolls. With false the [body] gets the space that is
  /// left and scrolls itself.
  final bool scroll;

  /// Whether [body] goes from side to side without space.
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
    return RawStatusBarScrollToTop(
      child: ColoredBox(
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

/// A page for a router, such as go_router, which opens in Brutalism's way
/// ([BrutalPageTransitionsBuilder]).
///
/// It moves in a little from the end over the page below. On iOS a swipe from
/// the edge goes back.
///
/// ```dart
/// BrutalPage<void>(key: state.pageKey, child: const EventPage())
/// ```
class BrutalPage<T> extends Page<T> {
  /// A page with [child].
  const BrutalPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The content, usually a [BrutalScreen].
  final Widget child;

  /// Whether it opens as a full-screen dialog, from below, with a close button
  /// instead of a back button.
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

/// The change from one page to the next.
///
/// The new page moves in a little ([travel]) from the end, or from below for a
/// full-screen dialog, and appears quickly over the page below, which stays.
/// Going back is the reverse. With Reduce Motion the page changes at once.
///
/// [BrutalPage] and [BrutalPageRoute] use it. For a `MaterialPageRoute`, give
/// [brutalPageTransitions] to the Material theme.
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: brutalPageTransitions))
/// ```
class BrutalPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Brutalism's page change.
  const BrutalPageTransitionsBuilder();

  /// How far a page moves: 24.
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

/// Brutalism's page change for each platform, on iOS with the swipe back.
///
/// Only an app that opens pages with Material's `MaterialPageRoute` needs it,
/// in its `ThemeData`.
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

/// A page for `Navigator.push`, as `MaterialPageRoute` is in a Material app.
///
/// It opens as [BrutalPageTransitionsBuilder] says, and on iOS a swipe from the
/// edge goes back.
///
/// ```dart
/// Navigator.of(context).push(BrutalPageRoute<void>(builder: (context) => const BrutalScreen(topBar: BrutalAppBar(title: Text('Stoner')), body: Text('John Williams'))))
/// ```
class BrutalPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A page that [builder] builds.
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

/// Moves a page in from the end, or from below when it [rises], while it
/// appears.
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
