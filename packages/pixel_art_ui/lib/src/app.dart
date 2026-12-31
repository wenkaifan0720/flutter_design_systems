import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'grid/grid.dart';
import 'grid/motion.dart';
import 'grid/scroll.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/theme.dart';

/// Sets up Pixel for [child]: the theme, the page background and the place
/// where toasts show.
///
/// [PixelApp] already has one. Use it in an app that isn't a [PixelApp].
///
/// ```dart
/// PixelHost(child: navigator)
/// ```
///
/// {@category Theme}
class PixelHost extends StatelessWidget {
  /// Sets up Pixel for [child].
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

  /// The theme in light mode; Pixel's own when null.
  final PixelThemeData? theme;

  /// The theme in dark mode; Pixel's own when null.
  final PixelThemeData? darkTheme;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// How much decoration shows, in place of the theme's; null keeps the
  /// theme's.
  final PixelEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? darkTheme ?? PixelThemeData.dark()
        : theme ?? PixelThemeData.light();
    final dial = effects;
    if (dial != null) data = data.copyWith(effects: dial);
    return PixelTheme(
      data: data,
      child: Builder(
        builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: _statusBarOver(PixelTheme.of(context).colors.background),
          child: PixelViewport(
            color: PixelTheme.of(context).colors.background,
            child: PixelMotionScope(child: PixelToaster(child: child)),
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
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<PixelEffects>('effects', effects, defaultValue: null));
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

/// An app in Pixel: a [WidgetsApp] with the theme, toasts and page transitions.
///
/// [theme] and [darkTheme] are Pixel's own when null. The platform chooses one
/// of them unless [brightness] is set.
///
/// For more languages set [supportedLocales] to
/// `RawWidgetsLocalizations.supportedLocales`. An app that also uses Material
/// or Cupertino widgets adds their delegates to [localizationsDelegates].
///
/// ```dart
/// PixelApp(title: 'Stint', home: const Today())
/// ```
///
/// {@category Theme}
class PixelApp extends StatefulWidget {
  /// An app that starts with [home].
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

  /// An app whose pages come from the router in [routerConfig].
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

  /// The key of the [Navigator].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The pages by their name.
  final Map<String, WidgetBuilder> routes;

  /// The name of the first page.
  final String? initialRoute;

  /// Builds a page whose name isn't in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds a page when nothing else knows its name.
  final RouteFactory? onUnknownRoute;

  /// The observers of the [Navigator].
  final List<NavigatorObserver> navigatorObservers;

  /// The router.
  final RouterConfig<Object>? routerConfig;

  /// Builds something around every page, inside the theme.
  final TransitionBuilder? builder;

  /// The app's title, which the device shows in its list of open apps.
  final String title;

  /// The theme in light mode; Pixel's own when null.
  final PixelThemeData? theme;

  /// The theme in dark mode; Pixel's own when null.
  final PixelThemeData? darkTheme;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// How much decoration shows, in place of the theme's; null keeps the
  /// theme's.
  final PixelEffects? effects;

  /// The app's language; null follows the platform.
  final Locale? locale;

  /// The app's own translations, used before those of ui_core.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The languages the app supports.
  final Iterable<Locale> supportedLocales;

  /// Whether debug builds show a banner.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts; Flutter's own when null.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions for [shortcuts]; Flutter's own when null.
  final Map<Type, Action<Intent>>? actions;

  /// The id under which the app's state is restored; null doesn't restore it.
  final String? restorationScopeId;

  @override
  State<PixelApp> createState() => _PixelAppState();
}

class _PixelAppState extends State<PixelApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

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
      child: FocusTraversalGroup(
        policy: _order,
        child: builder == null
            ? child ?? const SizedBox()
            : builder(context, child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? widget.darkTheme : widget.theme) ??
        (wanted == Brightness.dark
            ? PixelThemeData.dark()
            : PixelThemeData.light());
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

/// A scroll behaviour that ends on a whole pixel of the grid, without a glow at
/// the ends of a list. [PixelApp] uses it.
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

/// A route with Pixel's page transition, for `Navigator.push`, as
/// `MaterialPageRoute` is for Material.
///
/// {@category Motion}
class PixelPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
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
  Duration get motionDuration => PixelMotion.standard.frames(4);

  // On its own ground: the page under it never shows through as it comes, or
  // goes under a finger.
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => ColoredBox(
    color: PixelTheme.of(context).colors.background,
    child: RawStatusBarScrollToTop(child: builder(context)),
  );

  // An iPhone's swipe back from the start edge round it.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const change = _PixelPageTransitions();
    final builder = RawPlatformScope.of(context) == TargetPlatform.iOS
        ? const SwipeBackPageTransitionsBuilder(change)
        : change;
    return builder.buildTransitions<T>(
      this,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

class _PixelPageTransitions extends PageTransitionsBuilder {
  const _PixelPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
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
