/// [LacquerApp], an app on Lacquer alone, and [LacquerHost], Lacquer
/// installed in one widget under another app, in light or dark mode.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;

/// Lacquer for [child] in the room's light: [theme] in light mode, [darkTheme]
/// in dark mode (the platform's, a preview frame's, or [brightness] when
/// given), each [palette]'s when not given, moving between them on a calm
/// spring, with a [LacquerToaster] over it. [LacquerApp] mounts it; under
/// another app put it in the app's `builder:`.
///
/// ```dart
/// MaterialApp(builder: (context, child) => LacquerHost(child: child!))
/// ```
class LacquerHost extends StatelessWidget {
  /// Lacquer for [child].
  const LacquerHost({
    super.key,
    required this.child,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.ornament = LacquerOrnament.full,
  });

  /// The app.
  final Widget child;

  /// The palette both brightnesses are built from
  /// ([LacquerThemeData.fromPalette]); null: Lacquer's own,
  /// [LacquerThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// The theme in light mode; [palette]'s in light mode when null.
  final LacquerThemeData? theme;

  /// The theme in dark mode; [palette]'s in dark mode when null.
  final LacquerThemeData? darkTheme;

  /// Light or dark, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  /// How much of the look's ornament the themes built from [palette] wear
  /// ([LacquerOrnament.full] by default); a [theme] or [darkTheme] given
  /// keeps its own.
  final LacquerOrnament ornament;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        LacquerThemeData.fromPalette(
          palette ?? LacquerThemeData.defaultPalette,
          wanted,
          ornament: ornament,
        );
    return AnimatedLacquerTheme(
      data: data,
      // The look's ground under every page, so a page that paints none (a
      // bare Text under a MaterialApp) reads on it, not on the window's
      // black.
      child: Builder(
        builder: (context) => ColoredBox(
          color: LacquerTheme.of(context).colors.background,
          child: LacquerToaster(child: child),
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
        DiagnosticsProperty<LacquerOrnament>(
          'ornament',
          ornament,
          defaultValue: LacquerOrnament.full,
        ),
      );
  }
}

/// A Lacquer app: Flutter's [WidgetsApp] with Lacquer over the whole of
/// it, as `CupertinoApp` is Cupertino's. It is all an app needs from
/// Lacquer, with no Material in the app's code:
///
/// * [LacquerHost] over every page, dialog and menu, with the theme in light mode
///   ([theme]) and in dark mode ([darkTheme]), or a [palette]'s, in the
///   [brightness] asked for or the platform's;
/// * Lacquer's page change ([LacquerPageRoute]) for [home] and every page
///   pushed by name;
/// * the body's type as the default text style;
/// * a scroll that stretches at its end on Android, as Material's does, with
///   no glow, and Lacquer's bar on a desktop;
/// * ui_core's text ([RawWidgetsLocalizations], which words a text field's
///   copy and paste menu in 30 languages) and each language's reading
///   direction (Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu right to
///   left);
/// * until 5.0, Material's and Cupertino's English words, for the app's own
///   Material or Cupertino widgets: 5.0 leaves them to the app's delegates.
///
/// An app's own [localizationsDelegates] come first and win. List the
/// languages the app speaks in [supportedLocales]; Flutter resolves the
/// device's language to one of them.
///
/// Load the bundled typefaces with [lacquerLoadFonts] after
/// `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`, so
/// nothing is measured in a fallback typeface.
///
/// ```dart
/// LacquerApp(title: 'Shelf', home: const Text('Shelf'))
/// ```
///
/// [LacquerApp.router] takes a [Router]'s config instead of [home] and
/// [routes].
class LacquerApp extends StatefulWidget {
  /// An app whose [Navigator] shows [home], [routes] by name and what
  /// [onGenerateRoute] makes.
  const LacquerApp({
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
    this.ornament = LacquerOrnament.full,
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
  const LacquerApp.router({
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
    this.ornament = LacquerOrnament.full,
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

  /// The pages by name; each is pushed with Lacquer's page change.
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

  /// Builds over the app's pages, under Lacquer: read [LacquerTheme] here.
  final TransitionBuilder? builder;

  /// The app's name for the platform's task switcher.
  final String? title;

  /// The app's name in the reader's language, read under the app's
  /// localizations.
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's task switcher; null is the theme's
  /// red lacquer.
  final Color? color;

  /// The theme in light mode; null is [palette]'s in light mode.
  final LacquerThemeData? theme;

  /// The theme in dark mode; null is [palette]'s in dark mode.
  final LacquerThemeData? darkTheme;

  /// The palette in light and dark mode where [theme] or [darkTheme] is null
  /// ([LacquerThemeData.fromPalette]); null is Lacquer's own,
  /// [LacquerThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How much of the look's ornament a theme built from [palette] wears.
  final LacquerOrnament ornament;

  /// The app's language; null is the device's, resolved against
  /// [supportedLocales].
  final Locale? locale;

  /// The app's own localizations, before Lacquer's: the first delegate of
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
  /// no glow, and gives each scroll view Lacquer's bar on a desktop.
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
  State<LacquerApp> createState() => _LacquerAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerThemeData>(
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

class _LacquerAppState extends State<LacquerApp> {
  final HeroController _heroController = HeroController();

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  // The app's own first, then ui_core's (the copy and paste menu's words
  // among them), and each language's direction.
  Iterable<LocalizationsDelegate<dynamic>> get _delegates => [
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
    _ReadingDirection.delegate,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return LacquerHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      ornament: widget.ornament,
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
        LacquerThemeData.fromPalette(
          widget.palette ?? LacquerThemeData.defaultPalette,
          wanted,
          ornament: widget.ornament,
        );
    final color = widget.color ?? data.colors.lacquer;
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
            ) => LacquerPageRoute<T>(settings: settings, builder: builder),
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
      behavior: widget.scrollBehavior ?? const _LacquerScrollBehavior(),
      child: HeroControllerScope(controller: _heroController, child: app),
    );
  }
}

// A list's end stretches on Android, as Material's does; nothing glows. On a
// desktop a scroll view takes Lacquer's bar: a brass thumb with eased ends,
// the thumb of a [LacquerScrollArea] without its strung track.
class _LacquerScrollBehavior extends ScrollBehavior {
  const _LacquerScrollBehavior();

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
        final c = LacquerTheme.of(context).colors;
        return RawScrollbar(
          controller: controller,
          thumbColor: c.metal.withValues(alpha: 0.6),
          thickness: 6,
          radius: const Radius.circular(3),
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
