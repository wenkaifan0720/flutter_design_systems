/// [RetroDesktopApp]: an app in Retro Desktop, on Flutter's `WidgetsApp` as `CupertinoApp` is; [RetroDesktopHost]:
/// Retro Desktop installed in one widget under another app's navigator; [RetroDesktopScrollBehavior]: how the app's
/// lists scroll.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:ui_core/ui_core.dart' show RawNamedPalette;

import 'behavior.dart' show RetroDesktopPageRoute;
import 'localizations.dart' show RetroDesktopLocalizations;
import 'parts/platform_words.dart';
import 'raised.dart' show RetroDesktopToaster;
import 'theme.dart';
import 'desk.dart' show RetroDesktopDesk;
import 'tokens.dart' show RetroDesktopDensity;
import 'parts/behaviour_platform.dart';

/// The app's one mount, around its navigator (an app's `builder:`): Retro Desktop's theme for the room's light, [theme]
/// in light mode and [darkTheme] in dark mode (the platform's, a preview frame's, or [brightness] when given), each left out
/// [palette]'s colours; the desk's colour under the pages; and the toaster, so a notice stands over the app, above its
/// strip. A change of appearance or palette is at once, as every Retro Desktop change of state is; an app that wants it
/// to cross-fade gives a [duration] (at once under Reduce Motion all the same).
///
/// [RetroDesktopApp] stands it above its navigator itself; an app on `MaterialApp`, `CupertinoApp` or `WidgetsApp`
/// gives it as the `builder:`.
///
/// Which theme: in light mode [theme], or, when it is null, [palette]'s in light mode at [density]
/// ([RetroDesktopThemeData.fromPalette]; [RetroDesktopThemeData.defaultPalette] when [palette] is null); in dark mode
/// [darkTheme], or the same in dark mode. A given [theme] or [darkTheme] is used whole: [palette] and [density] don't
/// change it. The window's width picks the parts whichever theme it is: the tiled desk from 1024 wide
/// ([RetroDesktopThemeData.desk]), the phone's strip and pages below. A null [density] follows the platform (compact on
/// macOS, Windows and Linux, standard on touch), as [RetroDesktopThemeData.density] does.
///
/// ```dart
/// WidgetsApp(color: RetroDesktopThemeData.classic().colors.highlight, pageRouteBuilder: <T>(settings, builder) => RetroDesktopPageRoute<T>(settings: settings, builder: builder), builder: (context, child) => RetroDesktopHost(child: child!), home: const Text('Shelf'))
/// ```
class RetroDesktopHost extends StatelessWidget {
  /// Retro Desktop for [child].
  const RetroDesktopHost({
    super.key,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.platform,
    this.duration = Duration.zero,
    this.density,
    required this.child,
  });

  /// The palette both appearances are built from: [RetroDesktopThemeData.defaultPalette] or one of the app's own;
  /// null: the default.
  final RawNamedPalette? palette;

  /// The theme in light mode; [palette]'s in light mode when null.
  final RetroDesktopThemeData? theme;

  /// The theme in dark mode; [palette]'s in dark mode when null.
  final RetroDesktopThemeData? darkTheme;

  /// Light or dark, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows (scroll physics, text selection, back gestures), as
  /// `ThemeData.platform` does; null follows the device's. A preview that draws one platform's screen on another
  /// device passes the platform it draws.
  final TargetPlatform? platform;

  /// The app.
  final Widget child;

  /// How long a change of appearance or palette takes; at once by default.
  final Duration duration;

  /// How much space the parts take in the themes the host builds from [palette]; by the platform when null.
  final RetroDesktopDensity? density;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ?? _built(wanted);
    // Behaviour follows the device's platform unless the host is given one (a preview's).
    final platform = this.platform ?? defaultTargetPlatform;
    return RetroDesktopBehaviourPlatform(
      platform: platform,
      child: AnimatedRetroDesktopTheme(
        data: data,
        duration: duration,
        child: Builder(
          builder: (context) {
            final colors = RetroDesktopTheme.of(context).colors;
            final ink = _deskInk(colors);
            return RetroDesktopDesk(
              // Words and icons straight on the desk, with no window round them, take whichever of the window's two
              // extremes reads on it (by day the classic desk's indigo is too deep for the ink, so the paper's white);
              // every window, panel and row sets its own again.
              child: DefaultTextStyle.merge(
                style: TextStyle(color: ink),
                child: IconTheme.merge(
                  data: IconThemeData(color: ink),
                  // The look's notices stand over the app, above its bars (showRetroDesktopSnackBar).
                  child: RetroDesktopToaster(child: child),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // The text's ink or the paper's, whichever stands further from the desk.
  static Color _deskInk(RetroDesktopColors c) {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (math.max(x, y) + .05) / (math.min(x, y) + .05);
    }

    return ratio(c.text, c.desktop) >= ratio(c.paper, c.desktop)
        ? c.text
        : c.paper;
  }

  RetroDesktopThemeData _built(Brightness brightness) {
    final built = RetroDesktopThemeData.fromPalette(
      palette ?? RetroDesktopThemeData.defaultPalette,
      brightness,
    );
    return density == null ? built : built.copyWith(density: density);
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
        DiagnosticsProperty<RetroDesktopThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// How an app's lists scroll under Retro Desktop, what [RetroDesktopApp] gives every scroll view in it: no overscroll
/// glow or stretch (the period's lists stop at their ends), a mouse never drags a list (the wheel, the bar and the keys
/// scroll it, as on a desk), and a scrollbar on desktop. The bar is the look's, drawn by [RetroDesktopTheme] in the
/// appearance's colours and shape (a slim highlight thumb in Platinum, a grey square outlined in the text colour in Chisel), one to
/// a scroll view: never Material's bar, never Flutter's grey default. A part with a bar of its own (the scroll area, a
/// menu, a list box) turns this one off for its view.
///
/// An app turns the bars off with `RetroDesktopApp(scrollBehavior: const
/// RetroDesktopScrollBehavior().copyWith(scrollbars: false))`.
///
/// ```dart
/// ScrollConfiguration(behavior: const RetroDesktopScrollBehavior(), child: ListView(children: const [Text('Stoner')]))
/// ```
class RetroDesktopScrollBehavior extends ScrollBehavior {
  /// Retro Desktop's scroll behaviour.
  const RetroDesktopScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// An app in Retro Desktop, as `CupertinoApp` is one in Cupertino: Flutter's `WidgetsApp` with everything the look
/// needs above the navigator, so an app imports Retro Desktop and nothing else. It installs [RetroDesktopHost] (the
/// theme in light and dark mode, the desk, the toaster), builds [home], [routes] and [onGenerateRoute]'s pages as
/// [RetroDesktopPageRoute]s (each stands in its place at once, as the period's screens changed), scrolls the app's
/// lists by [RetroDesktopScrollBehavior], and gives the text every part reads: ui_core's (30 languages), Retro
/// Desktop's dates and numbers in the app's locale, and the text a text field's copy and paste menu shows; until 5.0,
/// Material's and Cupertino's words for the app's own Material or Cupertino widgets, in the app's language where
/// material_ui and cupertino_ui translate it (5.0 leaves them to the app's delegates). An app's own
/// [localizationsDelegates] come first.
///
/// Light or dark follows the device, or [brightness] when given; the themes are [theme] and [darkTheme], or [palette]'s
/// at [density] (as [RetroDesktopHost] builds them). An app already on `MaterialApp` or `CupertinoApp` keeps it and
/// gives [RetroDesktopHost] as its `builder:` instead.
///
/// ```dart
/// RetroDesktopApp(title: 'Shelf', home: const Center(child: Text('Stoner')))
/// ```
class RetroDesktopApp extends StatefulWidget {
  /// An app whose navigator opens on [home] or [initialRoute] and builds [routes] and [onGenerateRoute]'s pages the
  /// look's way.
  const RetroDesktopApp({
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
    this.platform,
    this.density,
    this.duration = Duration.zero,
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

  /// An app on a [Router]: [routerConfig] (a go_router's, say), or [routerDelegate] with [routeInformationParser] and
  /// [routeInformationProvider]. Its pages are the router's; a page that builds a [RetroDesktopPageRoute] changes the
  /// look's way.
  const RetroDesktopApp.router({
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
    this.platform,
    this.density,
    this.duration = Duration.zero,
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

  /// The app's named pages, each built as a [RetroDesktopPageRoute].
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

  /// Wraps the navigator, under the look: a part it builds reads the theme.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's task switcher; the theme's highlight when null.
  final Color? color;

  /// The theme in light mode; [palette]'s in light mode when null.
  final RetroDesktopThemeData? theme;

  /// The theme in dark mode; [palette]'s in dark mode when null.
  final RetroDesktopThemeData? darkTheme;

  /// The palette both appearances are built from: [RetroDesktopThemeData.defaultPalette] or one of the app's own;
  /// null: the default.
  final RawNamedPalette? palette;

  /// Light or dark, whatever the device says; by the device when null.
  final Brightness? brightness;

  /// The platform whose behaviour the app follows, as [RetroDesktopHost.platform]; null follows the device's.
  final TargetPlatform? platform;

  /// How much space the parts take in the themes built from [palette]; by the platform when null.
  final RetroDesktopDensity? density;

  /// How long a change of appearance or palette takes; at once by default.
  final Duration duration;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// The app's own text, before the look's: ui_core's, Retro Desktop's, and the text field menu's.
  ///
  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the app's locale from the device's first preferred one and [supportedLocales], as
  /// [WidgetsApp.localeResolutionCallback] does; [localeListResolutionCallback] is asked first.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The locales the app speaks; `RawWidgetsLocalizations.supportedLocales` gives ui_core's 30.
  ///
  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Shows Flutter's performance overlay over the app, as [WidgetsApp.showPerformanceOverlay] does.
  final bool showPerformanceOverlay;

  /// Shows what the app tells a screen reader in place of its pixels, as [WidgetsApp.showSemanticsDebugger] does.
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How the app's lists scroll; [RetroDesktopScrollBehavior] when null. The bars stay the look's either way.
  final ScrollBehavior? scrollBehavior;

  @override
  State<RetroDesktopApp> createState() => _RetroDesktopAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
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
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: Duration.zero,
        ),
      )
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null))
      ..add(
        DiagnosticsProperty<ScrollBehavior>(
          'scrollBehavior',
          scrollBehavior,
          defaultValue: null,
        ),
      )
      // What it hands WidgetsApp, as WidgetsApp would describe it.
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
      ..add(
        ObjectFlagProperty<GenerateAppTitle>.has(
          'onGenerateTitle',
          onGenerateTitle,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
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
          ifFalse: 'no checked mode banner',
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
      );
  }
}

class _RetroDesktopAppState extends State<RetroDesktopApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  // The app's delegates first (the first of a type is the one loaded), then ui_core's words, the look's dates and
  // numbers, Flutter's widget words in the locale's direction, and the Material and Cupertino words a text field and
  // its selection menu read.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    RetroDesktopLocalizations.delegate,
    retroDesktopWidgetsLocalizationsDelegate,
    // ignore: deprecated_member_use_from_same_package
    retroDesktopMaterialWords,
    // ignore: deprecated_member_use_from_same_package
    retroDesktopCupertinoWords,
  ];

  Color get _color =>
      widget.color ??
      (widget.theme ??
              RetroDesktopThemeData.fromPalette(
                widget.palette ?? RetroDesktopThemeData.defaultPalette,
                Brightness.light,
              ))
          .colors
          .highlight;

  Widget _host(BuildContext context, Widget? child) {
    final own = widget.builder;
    final page = child ?? const SizedBox.shrink();
    return RetroDesktopHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      platform: widget.platform,
      density: widget.density,
      duration: widget.duration,
      child: own == null
          ? page
          : Builder(builder: (context) => own(context, page)),
    );
  }

  // A page the navigator builds (home, a named route): the look's.
  PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
      RetroDesktopPageRoute<T>(settings: settings, builder: builder);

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
      behavior: widget.scrollBehavior ?? const RetroDesktopScrollBehavior(),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}
