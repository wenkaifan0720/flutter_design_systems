import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'grid/grid.dart';
import 'grid/motion.dart';
import 'grid/scroll.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/theme.dart';

/// Pixel over [child]: the theme by day ([theme]) or night ([darkTheme]) in
/// the [brightness] asked for or the platform's, the ground under every
/// page sized to whole art pixels, and the toaster.
///
/// ```dart
/// PixelHost(child: navigator)
/// ```
///
/// {@category Theme}
class PixelHost extends StatelessWidget {
  /// Pixel for [child].
  const PixelHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The theme by day; Pixel's own when null.
  final PixelThemeData? theme;

  /// The theme by night; Pixel's own when null.
  final PixelThemeData? darkTheme;

  /// Day or night; the platform's when null.
  final Brightness? brightness;

  /// How much decoration shows, over the theme's.
  final PixelEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? darkTheme ?? PixelThemeData.night()
        : theme ?? PixelThemeData.day();
    final dial = effects;
    if (dial != null) data = data.copyWith(effects: dial);
    return PixelTheme(
      data: data,
      child: Builder(
        builder: (context) => PixelViewport(
          color: PixelTheme.of(context).colors.background,
          child: PixelMotionScope(child: PixelToaster(child: child)),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<PixelEffects>('effects', effects, defaultValue: null));
  }
}

/// A Pixel app: Flutter's [WidgetsApp] with Pixel over the whole of it, as
/// `CupertinoApp` is Cupertino's:
///
/// * [PixelHost] over every page, dialog and menu;
/// * Pixel's page change ([PixelPageRoute]) for [home] and every named page;
/// * scrolls that settle on whole art pixels, with no glow;
/// * ui_core's words and Flutter's widget words
///   ([RawWidgetsLocalizations.delegates]), after the app's own.
///
/// ```dart
/// PixelApp(title: 'Stint', home: const Today())
/// ```
///
/// {@category Theme}
class PixelApp extends StatefulWidget {
  /// An app of pages pushed by name.
  const PixelApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.navigatorObservers = const [],
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
  }) : routerConfig = null;

  /// An app on a [Router].
  const PixelApp.router({
    super.key,
    required RouterConfig<Object> this.routerConfig,
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
  }) : navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onUnknownRoute = null,
       navigatorObservers = const [];

  /// The navigator's key.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// Pages by name.
  final Map<String, WidgetBuilder> routes;

  /// The first page's name.
  final String? initialRoute;

  /// Makes a page for a name [routes] lacks.
  final RouteFactory? onGenerateRoute;

  /// Makes a page for a name nothing knows.
  final RouteFactory? onUnknownRoute;

  /// The navigator's observers.
  final List<NavigatorObserver> navigatorObservers;

  /// The router.
  final RouterConfig<Object>? routerConfig;

  /// Wraps the navigator, inside [PixelHost].
  final TransitionBuilder? builder;

  /// The app's title.
  final String title;

  /// The theme by day.
  final PixelThemeData? theme;

  /// The theme by night.
  final PixelThemeData? darkTheme;

  /// Day or night; the platform's when null.
  final Brightness? brightness;

  /// How much decoration shows.
  final PixelEffects? effects;

  /// The locale; the platform's when null.
  final Locale? locale;

  /// The app's own words, before ui_core's.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The locales the app speaks.
  final Iterable<Locale> supportedLocales;

  /// Whether the debug banner shows.
  final bool debugShowCheckedModeBanner;

  /// The app's shortcuts.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions.
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope's id.
  final String? restorationScopeId;

  @override
  State<PixelApp> createState() => _PixelAppState();
}

class _PixelAppState extends State<PixelApp> {
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return PixelHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      effects: widget.effects,
      child: builder == null
          ? child ?? const SizedBox()
          : builder(context, child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? widget.darkTheme : widget.theme) ??
        (wanted == Brightness.dark
            ? PixelThemeData.night()
            : PixelThemeData.day());
    final color = data.colors.fill.face;
    final config = widget.routerConfig;
    final Widget app = config != null
        ? WidgetsApp.router(
            key: GlobalObjectKey(this),
            routerConfig: config,
            builder: _host,
            title: widget.title,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            supportedLocales: widget.supportedLocales,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          )
        : WidgetsApp(
            key: GlobalObjectKey(this),
            navigatorKey: widget.navigatorKey,
            navigatorObservers: widget.navigatorObservers,
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => PixelPageRoute<T>(settings: settings, builder: builder),
            home: widget.home,
            routes: widget.routes,
            initialRoute: widget.initialRoute,
            onGenerateRoute: widget.onGenerateRoute,
            onUnknownRoute: widget.onUnknownRoute,
            builder: _host,
            title: widget.title,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            supportedLocales: widget.supportedLocales,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
    return ScrollConfiguration(
      behavior: const PixelScrollBehavior(),
      child: app,
    );
  }
}

/// Scrolls that settle on whole art pixels, with no overscroll glow.
///
/// {@category Grid}
class PixelScrollBehavior extends ScrollBehavior {
  /// Pixel's scroll behaviour.
  const PixelScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      PixelScrollPhysics(grid: PixelGrid.of(context))
          .applyTo(super.getScrollPhysics(context));

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Pixel's page change: the new page wipes in from the start edge in four
/// whole-art-pixel steps over the old one (none under Reduce Motion), the
/// way a game's screen changes; nothing slides, scales or fades.
///
/// {@category Motion}
class PixelPageRoute<T> extends PageRoute<T> {
  /// A page built by [builder].
  PixelPageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get opaque => true;

  @override
  Duration get transitionDuration => PixelMotion.standard.frames(4);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (PixelMotion.reducedIn(context)) return child;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = const PixelSteps(4).transform(animation.value);
        if (t >= 1) return child!;
        return ClipRect(
          clipper: _Wipe(t, Directionality.of(context), PixelGrid.of(context)),
          child: child,
        );
      },
    );
  }
}

class _Wipe extends CustomClipper<Rect> {
  _Wipe(this.t, this.direction, this.grid);

  final double t;
  final TextDirection direction;
  final PixelGrid grid;

  @override
  Rect getClip(Size size) {
    final w = grid.floorExtent(size.width * t);
    return direction == TextDirection.rtl
        ? Rect.fromLTWH(size.width - w, 0, w, size.height)
        : Rect.fromLTWH(0, 0, w, size.height);
  }

  @override
  bool shouldReclip(_Wipe oldClipper) =>
      oldClipper.t != t ||
      oldClipper.direction != direction ||
      oldClipper.grid != grid;
}
