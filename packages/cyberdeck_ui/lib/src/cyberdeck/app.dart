/// [CyberdeckApp], an app on Cyberdeck alone, and [CyberdeckHost], Cyberdeck
/// installed in one widget under another app, by day or by night.
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_host/ui_core_host.dart';

import 'fonts.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// Cyberdeck for [child] in the room's light: [theme] by day, [darkTheme]
/// by night (the platform's, a preview frame's, or [brightness] when
/// given), each [palette]'s when not given, moving between them in a short
/// linear blend, with a [CyberdeckToaster] over it. [CyberdeckApp] mounts
/// it; under another app put it in the app's `builder:`.
///
/// ```dart
/// MaterialApp(builder: (context, child) => CyberdeckHost(child: child!))
/// ```
class CyberdeckHost extends StatelessWidget {
  /// Cyberdeck for [child].
  const CyberdeckHost({
    super.key,
    required this.child,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects = CyberdeckEffects.full,
  });

  /// The app.
  final Widget child;

  /// The palette both brightnesses are built from
  /// ([CyberdeckThemeData.fromPalette]); null: Cyberdeck's own,
  /// [CyberdeckThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// The theme by day; [palette]'s by day when null.
  final CyberdeckThemeData? theme;

  /// The theme by night; [palette]'s by night when null.
  final CyberdeckThemeData? darkTheme;

  /// Day or night, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  /// Which decorative HUD layers are painted when [theme] / [darkTheme] are
  /// built from [palette]; defaults to [CyberdeckEffects.full].
  final CyberdeckEffects effects;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        CyberdeckThemeData.fromPalette(
          palette ?? CyberdeckThemeData.defaultPalette,
          wanted,
          effects: effects,
        );
    return AnimatedCyberdeckTheme(
      data: data,
      // The look's ground under every page, so a page that paints none (a
      // bare Text, a route mid-transition) reads on it, not on the window's
      // black.
      child: Builder(
        builder: (context) => ColoredBox(
          color: CyberdeckTheme.of(context).colors.ground,
          child: CyberdeckToaster(child: child),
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
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckEffects>(
          'effects',
          effects,
          defaultValue: CyberdeckEffects.full,
        ),
      );
  }
}

/// A Cyberdeck app: Flutter's [WidgetsApp] with Cyberdeck over the whole of
/// it, as `CupertinoApp` is Cupertino's. It is all an app needs from
/// Cyberdeck, with no Material in the app's code:
///
/// * [CyberdeckHost] over every page, dialog and menu, with the theme by day
///   ([theme]) and by night ([darkTheme]), or a [palette]'s, in the
///   [brightness] asked for or the platform's;
/// * Cyberdeck's page change ([CyberdeckPageRoute]) for [home] and every page
///   pushed by name;
/// * the body's type as the default text style;
/// * a scroll that stretches at its end on Android, as Material's does, with
///   no glow, and Cyberdeck's bar on a desktop;
/// * ui_core's words ([RawWidgetsLocalizations]), each language's reading
///   direction (Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu right to
///   left), and English words for a text field's copy and paste menu in
///   every language.
///
/// An app's own [localizationsDelegates] come first and win: material_ui's
/// `GlobalMaterialLocalizations.delegates` word the copy and paste menu in
/// the app's language. List the languages the app speaks in
/// [supportedLocales]; Flutter resolves the device's language to one of
/// them.
///
/// Load the bundled faces with [cyberdeckLoadFonts] after
/// `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`, so
/// nothing is measured in a fallback face.
///
/// ```dart
/// CyberdeckApp(title: 'Shelf', home: const Text('Shelf'))
/// ```
///
/// [CyberdeckApp.router] takes a [Router]'s config instead of [home] and
/// [routes].
class CyberdeckApp extends StatefulWidget {
  /// An app whose [Navigator] shows [home], [routes] by name and what
  /// [onGenerateRoute] makes.
  const CyberdeckApp({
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
    this.effects = CyberdeckEffects.full,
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

  /// An app whose [Router] shows its pages, from [routerConfig] or from
  /// [routerDelegate] and its parser and provider.
  const CyberdeckApp.router({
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
    this.effects = CyberdeckEffects.full,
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

  /// The key of the app's [Navigator], to push from outside the tree.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page, at `/`.
  final Widget? home;

  /// The pages by name; each is pushed with Cyberdeck's page change.
  final Map<String, WidgetBuilder>? routes;

  /// The name of the first page shown.
  final String? initialRoute;

  /// Makes the route for a name [routes] does not hold.
  final RouteFactory? onGenerateRoute;

  /// Makes the first routes from [initialRoute].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Makes the route for a name nothing else knows.
  final RouteFactory? onUnknownRoute;

  /// Called when the app's navigator reports a change, before the platform
  /// is told whether it can pop.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// Watch the app's navigator.
  final List<NavigatorObserver>? navigatorObservers;

  /// Builds over the app's pages, under Cyberdeck: read [CyberdeckTheme] here.
  final TransitionBuilder? builder;

  /// The app's name for the platform's task switcher.
  final String? title;

  /// The app's name in the reader's language, read under the app's
  /// localizations.
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's task switcher; null is the theme's
  /// fill ink.
  final Color? color;

  /// The theme by day; null is [palette]'s by day.
  final CyberdeckThemeData? theme;

  /// The theme by night; null is [palette]'s by night.
  final CyberdeckThemeData? darkTheme;

  /// The palette by day and by night where [theme] or [darkTheme] is null
  /// ([CyberdeckThemeData.fromPalette]); null is Cyberdeck's own,
  /// [CyberdeckThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Day or night; null follows the platform.
  final Brightness? brightness;

  /// Which decorative HUD layers a theme built from [palette] paints.
  final CyberdeckEffects effects;

  /// The app's language; null is the device's, resolved against
  /// [supportedLocales].
  final Locale? locale;

  /// The app's own localizations, before Cyberdeck's: the first delegate of
  /// a type wins.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Chooses the app's language from the device's list.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the app's language from the device's first.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app speaks.
  final Iterable<Locale> supportedLocales;

  /// Shows the performance overlay.
  final bool showPerformanceOverlay;

  /// Shows the semantics tree in place of the app.
  final bool showSemanticsDebugger;

  /// Shows the debug banner in a debug build.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts, in place of [WidgetsApp.defaultShortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions, in place of [WidgetsApp.defaultActions].
  final Map<Type, Action<Intent>>? actions;

  /// The id that restores the app's state.
  final String? restorationScopeId;

  /// How the app's lists scroll; null stretches at the end on Android, with
  /// no glow, and gives each scroll view Cyberdeck's bar on a desktop.
  final ScrollBehavior? scrollBehavior;

  /// The [Router]'s source of route information.
  final RouteInformationProvider? routeInformationProvider;

  /// Parses route information into the [Router]'s configuration.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the [Router]'s pages.
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the platform's back button to the [Router].
  final BackButtonDispatcher? backButtonDispatcher;

  /// The [Router]'s whole configuration.
  final RouterConfig<Object>? routerConfig;

  @override
  State<CyberdeckApp> createState() => _CyberdeckAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<CyberdeckThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckThemeData>(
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
      ..add(DiagnosticsProperty<Locale>('locale', locale, defaultValue: null));
  }
}

class _CyberdeckAppState extends State<CyberdeckApp> {
  final HeroController _heroController = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  // The app's own first, then ui_core's, the copy and paste menu's English
  // words in any language, and each language's direction.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    RawWidgetsLocalizations.delegate,
    const _EveryLocale<MaterialLocalizations>(
      DefaultMaterialLocalizations.load,
    ),
    const _EveryLocale<CupertinoLocalizations>(
      DefaultCupertinoLocalizations.load,
    ),
    _ReadingDirection.delegate,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return CyberdeckHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      effects: widget.effects,
      child: builder == null
          ? child ?? const SizedBox.shrink()
          : Builder(builder: (context) => builder(context, child)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? widget.darkTheme : widget.theme) ??
        CyberdeckThemeData.fromPalette(
          widget.palette ?? CyberdeckThemeData.defaultPalette,
          wanted,
          effects: widget.effects,
        );
    final color = widget.color ?? data.colors.fill;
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
            textStyle: data.textTheme.body,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeResolutionCallback: widget.localeResolutionCallback,
            localeListResolutionCallback: widget.localeListResolutionCallback,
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
            ) => CyberdeckPageRoute<T>(settings: settings, builder: builder),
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
            textStyle: data.textTheme.body,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeResolutionCallback: widget.localeResolutionCallback,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
    return ScrollConfiguration(
      behavior: widget.scrollBehavior ?? const _CyberdeckScrollBehavior(),
      child: HeroControllerScope(controller: _heroController, child: app),
    );
  }
}

// A list's end stretches on Android, as Material's does; nothing glows. On a
// desktop a scroll view takes Cyberdeck's bar: a flat, square block in the
// frame's ink, the thumb of a [CyberdeckScrollArea] without its well.
class _CyberdeckScrollBehavior extends ScrollBehavior {
  const _CyberdeckScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final controller = details.controller;
    if (controller == null) return child;
    switch (getPlatform(context)) {
      case TargetPlatform.linux ||
          TargetPlatform.macOS ||
          TargetPlatform.windows:
        final c = CyberdeckTheme.of(context).colors;
        return RawScrollbar(
          controller: controller,
          thumbColor: c.edge,
          thickness: 6,
          radius: Radius.zero,
          minThumbLength: 24,
          child: child,
        );
      case TargetPlatform.android ||
          TargetPlatform.fuchsia ||
          TargetPlatform.iOS:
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

// Loads [T] for every language: English words where Flutter's own delegate
// speaks English alone, so a text field's menu is never without words.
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

// Flutter's English widget words, read in the language's own direction.
class _ReadingDirection extends DefaultWidgetsLocalizations {
  const _ReadingDirection(this.textDirection);

  @override
  final TextDirection textDirection;

  static const Set<String> _rightToLeft = {'ar', 'fa', 'he', 'ps', 'sd', 'ur'};

  static Future<WidgetsLocalizations> _load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _ReadingDirection(
          _rightToLeft.contains(locale.languageCode)
              ? TextDirection.rtl
              : TextDirection.ltr,
        ),
      );

  static const LocalizationsDelegate<WidgetsLocalizations> delegate =
      _EveryLocale<WidgetsLocalizations>(_load);
}
