/// Keycap's app, its host for another app, and its page route.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// An app in Keycap, as `CupertinoApp` is one in Cupertino. It uses [theme] or
/// [darkTheme], as [brightness] or the platform says, and brings the
/// background, the toasts, Keycap's page transitions and scrolling, and the
/// texts of its components in the app's [locale].
///
/// [KeycapApp.router] is for an app with a router, such as go_router; its pages
/// get Keycap's transitions with [KeycapPage].
///
/// If you use Material or Cupertino widgets inside it, add their localizations
/// to [localizationsDelegates].
///
/// ```dart
/// void main() => runApp(
///   const KeycapApp(
///     home: KeycapScreen(
///       topBar: KeycapAppBar(title: Text('Notes')),
///       body: KeycapListTile(title: Text('Groceries')),
///     ),
///   ),
/// );
/// ```
class KeycapApp extends StatefulWidget {
  /// An app that opens with [home], or with [initialRoute] from [routes].
  const KeycapApp({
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

  /// An app whose pages come from a [Router], with a [routerConfig] or a
  /// [routerDelegate].
  const KeycapApp.router({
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

  /// The key of the app's navigator, to open pages from outside the widget
  /// tree.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The named pages. Each opens with Keycap's page transition.
  final Map<String, WidgetBuilder>? routes;

  /// The name of the first route.
  final String? initialRoute;

  /// Builds a route that [routes] doesn't name.
  final RouteFactory? onGenerateRoute;

  /// The first routes, as in [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds the route for a name that nothing else builds.
  final RouteFactory? onUnknownRoute;

  /// Called when a navigator inside the app says whether it can go back.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The observers of the app's navigator.
  final List<NavigatorObserver>? navigatorObservers;

  /// Where the router gets the route from, such as the address in a browser.
  final RouteInformationProvider? routeInformationProvider;

  /// Reads the route for the router.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the pages of a router.
  final RouterDelegate<Object>? routerDelegate;

  /// Gives the system's back button to the router.
  final BackButtonDispatcher? backButtonDispatcher;

  /// Everything for a router in one, such as that of go_router.
  final RouterConfig<Object>? routerConfig;

  /// Builds what goes between Keycap and the pages, such as a provider or a
  /// banner. The theme can be read there.
  final TransitionBuilder? builder;

  /// The app's name for the platform, such as in the app switcher. For a name
  /// in the user's language, use [onGenerateTitle].
  final String title;

  /// Builds the [title] in the user's language.
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's app switcher; null uses the accent
  /// colour of [theme].
  final Color? color;

  /// The theme in light mode; null uses [KeycapThemeData.light].
  final KeycapThemeData? theme;

  /// The theme in dark mode; null uses [KeycapThemeData.dark].
  final KeycapThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How much space the controls take in Keycap's own themes; null follows the
  /// platform. A [theme] or [darkTheme] of yours keeps its own density.
  final KeycapDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `KeycapDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [KeycapTheme] around it.
  final KeycapDevice? device;

  /// The app's language; null follows the device.
  final Locale? locale;

  /// Your own localizations. They come before those of ui_core and Keycap.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Picks the language from the languages of the device.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the language from the first language of the device.
  /// [localeListResolutionCallback] comes first.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app. For all languages of ui_core, use
  /// `RawWidgetsLocalizations.supportedLocales`.
  final Iterable<Locale> supportedLocales;

  /// Whether Flutter's performance overlay shows.
  final bool showPerformanceOverlay;

  /// Whether to show what a screen reader reads, over the app.
  final bool showSemanticsDebugger;

  /// Whether the debug banner shows in a debug build.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts, in place of Flutter's.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions for shortcuts, in place of Flutter's.
  final Map<Type, Action<Intent>>? actions;

  /// The name under which the app's state is saved and restored; null saves
  /// nothing.
  final String? restorationScopeId;

  /// How the app's scroll views scroll. Null uses Keycap's way, with a thin
  /// scroll bar on a desktop.
  final ScrollBehavior? scrollBehavior;

  @override
  State<KeycapApp> createState() => _KeycapAppState();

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
        DiagnosticsProperty<KeycapThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<KeycapThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<KeycapDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<KeycapDensity>(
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

class _KeycapAppState extends State<KeycapApp> {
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
  // and Flutter's widgets words (each language's reading direction among
  // them) in ui_core's languages.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  // Keycap over the app's navigator: the app's own builder under the
  // theme, so what it builds reads Keycap, and its scroll behaviour inside
  // the host's.
  Widget _host(BuildContext context, Widget? navigator) {
    Widget app = ScrollConfiguration(
      behavior: widget.scrollBehavior ?? const _KeycapScrollBehavior(),
      child: navigator ?? const SizedBox.shrink(),
    );
    if (widget.builder case final builder?) {
      final under = app;
      app = Builder(builder: (context) => builder(context, under));
    }
    return KeycapHost(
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
        widget.color ??
        (widget.theme ?? KeycapThemeData.light()).colors.accent.top;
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
            ) => KeycapPageRoute<T>(settings: settings, builder: builder),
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
/// Gives an app Keycap's theme, background and toasts. [KeycapApp] has it
/// already; in a `MaterialApp`, `CupertinoApp` or `WidgetsApp`, return it from
/// the app's `builder`.
///
/// It uses [theme] or [darkTheme], as [brightness] or the platform says.
///
/// ```dart
/// WidgetsApp(color: const Color(0xFF2B6CB0), pageRouteBuilder: <T>(settings, builder) => KeycapPageRoute<T>(settings: settings, builder: builder), builder: (context, child) => KeycapHost(child: child!), home: const NotesPage())
/// ```
class KeycapHost extends StatelessWidget {
  /// Keycap's theme for [child].
  const KeycapHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.density,
    this.device,
  });

  /// The app.
  final Widget child;

  /// The theme in light mode; null uses [KeycapThemeData.light].
  final KeycapThemeData? theme;

  /// The theme in dark mode; null uses [KeycapThemeData.dark].
  final KeycapThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How much space the controls take in Keycap's own themes; null follows the
  /// platform. A [theme] or [darkTheme] of yours keeps its own density.
  final KeycapDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `KeycapDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [KeycapTheme] around it.
  final KeycapDevice? device;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final given =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        KeycapThemeData.of(wanted, density: density);
    final data = device == null ? given : given.copyWith(device: device);
    return RawGradientHost(
      child: AnimatedKeycapTheme(
        data: data,
        child: KeycapToaster(
          // The case, and the ink an app's own bare text reads in (as
          // CupertinoApp gives its theme's text style), each easing with the
          // theme.
          child: Builder(
            builder: (context) {
              final eased = KeycapTheme.of(context);
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: _statusBarOver(eased.colors.background),
                child: ColoredBox(
                  color: eased.colors.background,
                  child: DefaultTextStyle(
                    style: eased.textTheme.body.copyWith(
                      color: eased.colors.text,
                    ),
                    child: RawDrawAhead(
                      windowPieces: const [_shadowAhead],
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
        DiagnosticsProperty<KeycapThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<KeycapThemeData>(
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
      ..add(EnumProperty<KeycapDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<KeycapDensity>(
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

// A list's end stretches on Android and nothing glows. On a desktop a scroll
// view takes Keycap's bar: a fine thumb in the ink of supporting text, which stands
// off the page, a well and a panel in light and dark.
class _KeycapScrollBehavior extends ScrollBehavior {
  const _KeycapScrollBehavior();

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
      thumbColor: KeycapTheme.of(context).colors.textMuted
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

// The shadow of an open panel, too faint to see. A browser compiles a program for the
// first soft shadow and would stop for it as the first menu or sheet opens.
Widget _shadowAhead(BuildContext context) =>
    const CustomPaint(painter: _ShadowPainter());

class _ShadowPainter extends CustomPainter {
  const _ShadowPainter();

  @override
  void paint(Canvas canvas, Size size) => paintSoftShadow(
    canvas,
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 24, 200, 160),
      const Radius.circular(8),
    ),
    color: const Color(0x01000000),
    sigma: 12,
  );

  @override
  bool shouldRepaint(_ShadowPainter old) => false;
}
