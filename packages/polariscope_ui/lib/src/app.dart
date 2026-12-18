import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material/resting.dart';
import 'material/program.dart';
import 'parts/toast.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// Gives an app Polariscope: the theme for the platform's brightness (or
/// [brightness]), the page's stage colour, the type and icon defaults, and
/// a toaster.
///
/// [PolariscopeApp] puts one round every route; an app on another
/// `WidgetsApp` puts one in its builder.
///
/// {@category Theme}
class PolariscopeHost extends StatelessWidget {
  /// Hosts [child] in [theme] by day and [darkTheme] by night.
  const PolariscopeHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The day theme; Polariscope's own when null.
  final PolariscopeThemeData? theme;

  /// The night theme; Polariscope's own when null.
  final PolariscopeThemeData? darkTheme;

  /// Night or day; the platform's when null.
  final Brightness? brightness;

  /// The material's strength over the theme's own, when given.
  final PolariscopeEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? darkTheme ?? PolariscopeThemeData.night()
        : theme ?? PolariscopeThemeData.day();
    final dial = effects;
    if (dial != null) data = data.copyWith(effects: dial);
    final themed = PolariscopeTheme(
      data: data,
      child: RestingScope(
        child: Builder(
          builder: (context) => ColoredBox(
            color: data.colors.stage,
            child: _ScreenWarmUp(
              ground: data.colors.stage,
              child: DefaultTextStyle(
                style: data.textTheme.body,
                child: IconTheme(
                  // A mark beside words grows with the reader's text, as
                  // they do.
                  data: IconThemeData(
                    color: data.colors.ink,
                    size: 20,
                    applyTextScaling: true,
                  ),
                  child: PolariscopeToaster(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Polariscope's floors, unless the app declared its own.
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: PolariscopeTheme.tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
    );
  }
}

/// An app in Polariscope: a [WidgetsApp] with Polariscope's theme, page
/// transitions and localizations.
///
/// On the web it holds the first frame until the material's program is
/// built, so no touch waits for a compile (the page's own loading screen
/// shows meanwhile, three seconds at most).
///
/// ```dart
/// void main() => runApp(
///   PolariscopeApp(
///     title: 'Stint',
///     theme: PolariscopeThemeData.day(),
///     darkTheme: PolariscopeThemeData.night(),
///     home: const Today(),
///   ),
/// );
/// ```
///
/// {@category Theme}
class PolariscopeApp extends StatefulWidget {
  /// An app navigated by routes.
  const PolariscopeApp({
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

  /// An app navigated by [routerConfig].
  const PolariscopeApp.router({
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

  /// The first route's page.
  final Widget? home;

  /// Named routes.
  final Map<String, WidgetBuilder> routes;

  /// The first route's name.
  final String? initialRoute;

  /// Builds a route not in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds a route nothing else does.
  final RouteFactory? onUnknownRoute;

  /// The navigator's observers.
  final List<NavigatorObserver> navigatorObservers;

  /// The router, for [PolariscopeApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Wraps the navigator, under the host.
  final TransitionBuilder? builder;

  /// The app's name for the platform.
  final String title;

  /// The day theme.
  final PolariscopeThemeData? theme;

  /// The night theme.
  final PolariscopeThemeData? darkTheme;

  /// Night or day; the platform's when null.
  final Brightness? brightness;

  /// The material's strength over the themes' own.
  final PolariscopeEffects? effects;

  /// The locale; the platform's when null.
  final Locale? locale;

  /// The app's localizations, before ui_core's.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The locales the app speaks.
  final Iterable<Locale> supportedLocales;

  /// Whether the debug banner shows.
  final bool debugShowCheckedModeBanner;

  /// Keyboard shortcuts over the defaults.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// Actions over the defaults.
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope's id.
  final String? restorationScopeId;

  @override
  State<PolariscopeApp> createState() => _PolariscopeAppState();
}

class _PolariscopeAppState extends State<PolariscopeApp> {
  final RestingWindows _windows = RestingWindows();

  @override
  void initState() {
    super.initState();
    holdFirstFrameUntilPolariscopeIsWarm();
    unawaited(PolariscopeMaterial.warmUp());
  }

  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return PolariscopeHost(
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
            ? PolariscopeThemeData.night()
            : PolariscopeThemeData.day());
    final color = data.colors.key;
    final config = widget.routerConfig;
    return config != null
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
            navigatorObservers: [...widget.navigatorObservers, _windows],
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => PolariscopePageRoute<T>(settings: settings, builder: builder),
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
  }
}

/// A Polariscope page: on its own stage, it slides in from the end over the
/// page below, which gives way a little toward the start; going back, the
/// reverse. Nothing fades: the material is never drawn through an opacity
/// layer. With Reduce Motion it is simply there.
///
/// {@category Navigation}
class PolariscopePageRoute<T> extends PageRoute<T> {
  /// A route showing [builder]'s page.
  PolariscopePageRoute({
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
  Duration get transitionDuration => const Duration(milliseconds: 320);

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
    final page = ColoredBox(
      color: PolariscopeTheme.of(context).colors.stage,
      child: child,
    );
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return page;
    const ease = Cubic(0.2, 0.7, 0.25, 1);
    final direction = Directionality.of(context);
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(animation.drive(CurveTween(curve: ease))),
      textDirection: direction,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.25, 0),
        ).animate(secondaryAnimation.drive(CurveTween(curve: ease))),
        textDirection: direction,
        child: page,
      ),
    );
  }
}

/// Draws the renderer's plain programs on the screen once, on the web, in
/// the stage colour over the stage: see [warmPlainDrawsOnScreen].
class _ScreenWarmUp extends SingleChildRenderObjectWidget {
  const _ScreenWarmUp({required this.ground, super.child});

  final Color ground;

  static double _ratio(BuildContext context) =>
      MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;

  @override
  _RenderScreenWarmUp createRenderObject(BuildContext context) =>
      _RenderScreenWarmUp(ground, _ratio(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScreenWarmUp renderObject,
  ) => renderObject
    ..ground = ground
    ..devicePixelRatio = _ratio(context);
}

class _RenderScreenWarmUp extends RenderProxyBox {
  _RenderScreenWarmUp(this.ground, this.devicePixelRatio);

  Color ground;
  double devicePixelRatio;

  // Once for the app's run: the pipelines last as long as the page.
  static bool _done = !kIsWeb;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_done) {
      _done = true;
      final canvas = context.canvas
        ..save()
        ..translate(offset.dx, offset.dy);
      warmPlainDrawsOnScreen(
        canvas,
        ground,
        devicePixelRatio: devicePixelRatio,
      );
      canvas.restore();
    }
    super.paint(context, offset);
  }
}

/// Whether [holdFirstFrameUntilPolariscopeIsWarm] holds the first frame: on
/// the web, where a program compiles on its first draw with the page
/// blocked.
@visibleForTesting
bool polariscopeHoldsFirstFrame = kIsWeb;

bool _heldFirstFrame = false;

/// Holds the app's first frame until the material's program is built, once,
/// at most three seconds. [PolariscopeApp] calls it as it mounts.
@visibleForTesting
void holdFirstFrameUntilPolariscopeIsWarm() {
  if (!polariscopeHoldsFirstFrame ||
      _heldFirstFrame ||
      PolariscopeMaterial.isWarm) {
    return;
  }
  _heldFirstFrame = true;
  final binding = RendererBinding.instance..deferFirstFrame();
  var held = true;
  void allow() {
    if (!held) return;
    held = false;
    binding.allowFirstFrame();
  }

  final limit = Timer(const Duration(seconds: 3), allow);
  PolariscopeMaterial.warmUp().whenComplete(() {
    limit.cancel();
    allow();
  });
}
