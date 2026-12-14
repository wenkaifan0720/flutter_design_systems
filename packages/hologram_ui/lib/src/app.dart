import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material/prime.dart';
import 'material/program.dart';
import 'parts/toast.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// Hologram's room under a subtree, without an app: the theme by the
/// platform's brightness, the room's colour, the pointer's depth for raised
/// surfaces and the toaster. [HologramApp] puts one under every route; an
/// app that builds its own `WidgetsApp` puts one in its `builder`.
///
/// It also holds the web's first frame until Hologram's shader is built
/// (three seconds at most), so the browser's loading screen covers the
/// compile and no first tap waits for it.
///
/// {@category App}
class HologramHost extends StatefulWidget {
  /// The room under [child].
  const HologramHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// What stands in the room.
  final Widget child;

  /// The theme by day ([HologramThemeData.day] when null).
  final HologramThemeData? theme;

  /// The theme by night ([HologramThemeData.night] when null).
  final HologramThemeData? darkTheme;

  /// Day or night; the platform's when null.
  final Brightness? brightness;

  /// The effects dial, over the theme's own.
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

  // On the web, the first frame also paints every plain shape once, in the
  // room's colour at the faintest alpha, so the browser has their programs
  // before a touch.
  bool _priming = hologramHoldsFirstFrame;

  @override
  void initState() {
    super.initState();
    holdFirstFrameForHologram();
    if (_priming) {
      // Once a frame with it has been drawn (the first is held for the
      // warm-up, and a held frame is never drawn).
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
        if (mounted) setState(() => _priming = false);
      });
    }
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
        ? widget.darkTheme ?? HologramThemeData.night()
        : widget.theme ?? HologramThemeData.day();
    final dial = widget.effects;
    if (dial != null) data = data.copyWith(effects: dial);
    return AnimatedHologramTheme(
      data: data,
      child: Builder(
        builder: (context) {
          final theme = HologramTheme.of(context);
          return CustomPaint(
            foregroundPainter: _priming
                ? HologramShapePrimer(theme.colors.room.withAlpha(1))
                : null,
            child: ColoredBox(
              color: theme.colors.room,
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerHover: (e) => _track(context, e.position, e.kind),
                child: HologramDepth(
                  pointer: _pointer,
                  child: HologramToaster(child: widget.child),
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

/// The pointer's place over the view, for raised surfaces' parallax: a
/// dialog or a menu floats over the page and moves a few pixels against the
/// pointer, by the theme's [HologramEffects.depth]. Only a mouse moves it;
/// it never moves while the pointer is still.
///
/// {@category App}
class HologramDepth extends InheritedNotifier<ValueNotifier<Offset>> {
  /// The pointer's place, -1 to 1 on each axis, for [child].
  const HologramDepth({
    super.key,
    required ValueNotifier<Offset> pointer,
    required super.child,
  }) : super(notifier: pointer);

  /// The pointer's place above [context] (the middle when none), and
  /// listens for it.
  static Offset of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<HologramDepth>()
          ?.notifier
          ?.value ??
      Offset.zero;

  /// The listenable pointer above [context], without listening.
  static ValueListenable<Offset>? listenableOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HologramDepth>()?.notifier;
}

/// Moves [child] against the pointer by [lift] logical pixels times the
/// theme's [HologramEffects.depth]; still under Reduce Motion.
///
/// {@category App}
class HologramParallax extends StatelessWidget {
  /// [child] lifted [lift] pixels over the page.
  const HologramParallax({super.key, this.lift = 4, required this.child});

  /// How far the surface floats: its most travel, in logical pixels.
  final double lift;

  /// The raised surface.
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

/// A Hologram app on `WidgetsApp`: Hologram's room under every route, its
/// page transition, ui_core's words in every language it ships, and no
/// Material or Cupertino beneath it.
///
/// ```dart
/// void main() => runApp(const HologramApp(home: Today()));
/// ```
///
/// {@category App}
class HologramApp extends StatefulWidget {
  /// An app of [home] or [routes].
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

  /// An app of a router.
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

  /// The navigator's key.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The named pages.
  final Map<String, WidgetBuilder> routes;

  /// The route to open first.
  final String? initialRoute;

  /// Builds a route by name.
  final RouteFactory? onGenerateRoute;

  /// Builds a route no other way could.
  final RouteFactory? onUnknownRoute;

  /// The navigator's observers.
  final List<NavigatorObserver> navigatorObservers;

  /// The router, for [HologramApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Wraps every page, inside Hologram's room.
  final TransitionBuilder? builder;

  /// The app's name for the platform.
  final String title;

  /// The theme by day.
  final HologramThemeData? theme;

  /// The theme by night.
  final HologramThemeData? darkTheme;

  /// Day or night; the platform's when null.
  final Brightness? brightness;

  /// The effects dial, over the themes' own.
  final HologramEffects? effects;

  /// The locale; the platform's when null.
  final Locale? locale;

  /// The app's own localizations; ui_core's words follow them.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The locales the app speaks.
  final Iterable<Locale> supportedLocales;

  /// Whether the debug banner shows.
  final bool debugShowCheckedModeBanner;

  /// The app's own shortcuts.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's own actions.
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope's id.
  final String? restorationScopeId;

  @override
  State<HologramApp> createState() => _HologramAppState();
}

class _HologramAppState extends State<HologramApp> {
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
            ? HologramThemeData.night()
            : HologramThemeData.day());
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

/// Hologram's scrolling: the platform's physics, no overscroll glow (light
/// does not pile up at an edge), and on a desktop a thin bar drawn in the
/// look's light where a scroll view runs up and down.
///
/// {@category App}
class HologramScrollBehavior extends ScrollBehavior {
  /// Hologram's scrolling.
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
      thumbColor: c.light.withValues(alpha: c.isNight ? 0.5 : 0.6),
      child: child,
    );
  }
}

/// A page that comes in as a projection switches: the old page dims away,
/// the new one rises a few pixels from its emitter as it brightens. Under
/// Reduce Motion a short crossfade.
///
/// {@category App}
class HologramPageRoute<T> extends PageRoute<T> {
  /// A page of [builder].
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
  Duration get transitionDuration => const Duration(milliseconds: 240);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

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
