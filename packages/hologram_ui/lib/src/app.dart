import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'first_use.dart';
import 'material/program.dart';
import 'parts/toast.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// Hologram without an app: the theme for light or dark mode, the background,
/// the toasts, and the pointer's position that moves dialogs a little.
/// [HologramApp] adds one round all pages; an app with its own `WidgetsApp`
/// adds one in `builder`.
///
/// On the web the first frame waits until Hologram's shader is loaded, for
/// three seconds at most. Soon after it, the shapes that the page doesn't show
/// yet are drawn once, almost invisible, so that the first tap doesn't wait for
/// them.
///
/// {@category App}
class HologramHost extends StatefulWidget {
  /// Hologram for [child].
  const HologramHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// The app or page.
  final Widget child;

  /// The theme in light mode; null uses [HologramThemeData.light].
  final HologramThemeData? theme;

  /// The theme in dark mode; null uses [HologramThemeData.dark].
  final HologramThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The effects, over the theme's.
  final HologramEffects? effects;

  @override
  State<HologramHost> createState() => _HologramHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<HologramEffects>(
          'effects',
          effects,
          defaultValue: null,
        ),
      );
  }
}

class _HologramHostState extends State<HologramHost> {
  final ValueNotifier<Offset> _pointer = ValueNotifier(Offset.zero);

  @override
  void initState() {
    super.initState();
    holdFirstFrameForHologram();
  }

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? widget.darkTheme ?? HologramThemeData.dark()
        : widget.theme ?? HologramThemeData.light();
    final dial = widget.effects;
    if (dial != null) data = data.copyWith(effects: dial);
    return AnimatedHologramTheme(
      data: data,
      child: Builder(
        builder: (context) {
          final theme = HologramTheme.of(context);
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(theme.colors.room),
            child: ColoredBox(
              color: theme.colors.room,
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerHover: (e) => _track(context, e.position, e.kind),
                child: HologramDepth(
                  pointer: _pointer,
                  child: HologramFirstUse(
                    child: HologramToaster(child: widget.child),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _track(BuildContext context, Offset at, PointerDeviceKind kind) {
    if (kind != PointerDeviceKind.mouse) return;
    final size = MediaQuery.sizeOf(context);
    if (size.isEmpty) return;
    // -1 to 1 across the view, in steps fine enough to read as smooth and
    // coarse enough that a still mouse asks for nothing.
    double q(double v) => (v * 40).roundToDouble() / 40;
    _pointer.value = Offset(
      q((at.dx / size.width) * 2 - 1),
      q((at.dy / size.height) * 2 - 1),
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

/// The position of the pointer in the window, which moves a dialog a few pixels
/// against it ([HologramParallax], [HologramEffects.depth]). Only a mouse moves
/// it.
///
/// {@category App}
class HologramDepth extends InheritedNotifier<ValueNotifier<Offset>> {
  /// Gives [child] the position of the pointer, from -1 to 1 on each axis.
  const HologramDepth({
    super.key,
    required ValueNotifier<Offset> pointer,
    required super.child,
  }) : super(notifier: pointer);

  /// The position of the pointer above [context], which rebuilds when it
  /// changes; the middle when there is none.
  static Offset of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<HologramDepth>()
          ?.notifier
          ?.value ??
      Offset.zero;

  /// The position of the pointer above [context] to listen to, without a
  /// rebuild.
  static ValueListenable<Offset>? listenableOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HologramDepth>()?.notifier;
}

/// Moves [child] against the mouse by up to [lift] pixels times
/// [HologramEffects.depth]. It stays still with Reduce Motion.
///
/// {@category App}
class HologramParallax extends StatelessWidget {
  /// Moves [child] by up to [lift] pixels.
  const HologramParallax({super.key, this.lift = 4, required this.child});

  /// The most it moves, in logical pixels.
  final double lift;

  /// What moves.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final depth = HologramTheme.of(context).effects.depth;
    final pointer = HologramDepth.listenableOf(context);
    if (depth <= 0 ||
        pointer == null ||
        RawMotionScope.of(context) != RawMotionMode.full) {
      return child;
    }
    final reach = lift * depth;
    return ValueListenableBuilder<Offset>(
      valueListenable: pointer,
      child: child,
      builder: (context, p, child) => Transform.translate(
        offset: Offset(-p.dx * reach, -p.dy * reach * 0.6),
        child: child,
      ),
    );
  }
}

/// An app in Hologram, based on `WidgetsApp`: with Hologram's theme,
/// background, page transition and toasts on all pages, the texts of ui_core in
/// its languages, and nothing of Material or Cupertino.
///
/// ```dart
/// void main() => runApp(const HologramApp(home: Today()));
/// ```
///
/// {@category App}
class HologramApp extends StatefulWidget {
  /// An app with [home] or [routes].
  const HologramApp({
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

  /// An app with a router.
  const HologramApp.router({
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

  /// The key of the navigator.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The pages by name.
  final Map<String, WidgetBuilder> routes;

  /// The name of the first page.
  final String? initialRoute;

  /// Builds a page by its name.
  final RouteFactory? onGenerateRoute;

  /// Builds a page for a name that nothing else knows.
  final RouteFactory? onUnknownRoute;

  /// The observers of the navigator.
  final List<NavigatorObserver> navigatorObservers;

  /// The router, for [HologramApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Wraps all pages, inside Hologram's theme and background.
  final TransitionBuilder? builder;

  /// The name of the app for the platform.
  final String title;

  /// The theme in light mode; null uses [HologramThemeData.light].
  final HologramThemeData? theme;

  /// The theme in dark mode; null uses [HologramThemeData.dark].
  final HologramThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The effects, over those of the themes.
  final HologramEffects? effects;

  /// The language; null uses the platform's.
  final Locale? locale;

  /// The app's own delegates, which come before those of ui_core.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The languages of the app.
  final Iterable<Locale> supportedLocales;

  /// Whether the debug banner is shown.
  final bool debugShowCheckedModeBanner;

  /// The app's own shortcuts.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's own actions.
  final Map<Type, Action<Intent>>? actions;

  /// The id for state restoration.
  final String? restorationScopeId;

  @override
  State<HologramApp> createState() => _HologramAppState();
}

class _HologramAppState extends State<HologramApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return HologramHost(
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
            ? HologramThemeData.dark()
            : HologramThemeData.light());
    final color = data.colors.light;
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
            ) => HologramPageRoute<T>(settings: settings, builder: builder),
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
      behavior: const HologramScrollBehavior(),
      child: app,
    );
  }
}

/// How Hologram scrolls: as the platform, without a glow at the end, and on
/// Linux, macOS and Windows with a thin scrollbar on what scrolls up and down.
///
/// {@category App}
class HologramScrollBehavior extends ScrollBehavior {
  /// Hologram's scroll behaviour.
  const HologramScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final desktop = switch (getPlatform(context)) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      _ => false,
    };
    if (!desktop || axisDirectionToAxis(details.direction) != Axis.vertical) {
      return child;
    }
    final c = HologramTheme.of(context).colors;
    return RawScrollbar(
      controller: details.controller,
      thickness: 4,
      radius: const Radius.circular(2),
      thumbColor: c.light.withValues(alpha: c.isDark ? 0.5 : 0.6),
      child: child,
    );
  }
}

/// A page that fades in and rises a little over the page before. With Reduce
/// Motion it only fades. On iOS a swipe from the edge goes back.
///
/// {@category App}
class HologramPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A page that [builder] builds.
  HologramPageRoute({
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
  Duration get motionDuration => const Duration(milliseconds: 240);

  @override
  Duration get reverseMotionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => RawStatusBarScrollToTop(child: builder(context));

  // An iPhone's swipe back from the start edge round it.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const change = _HologramPageTransitions();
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

class _HologramPageTransitions extends PageTransitionsBuilder {
  const _HologramPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final mode = RawMotionScope.of(context);
    if (mode == RawMotionMode.off) return child;
    final room = HologramTheme.of(context).colors.room;
    final fade = animation.drive(
      CurveTween(
        curve: mode == RawMotionMode.reduced
            ? Curves.linear
            : const Interval(0.15, 1, curve: Curves.easeOutCubic),
      ),
    );
    var page = child;
    if (mode == RawMotionMode.full) {
      page = SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(fade),
        child: page,
      );
    }
    // The new page comes in on its own room, so the old projection dims
    // under it and two never add up.
    return FadeTransition(
      opacity: fade,
      child: ColoredBox(color: room, child: page),
    );
  }
}
