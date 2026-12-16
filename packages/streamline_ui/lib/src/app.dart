import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material/metal.dart';
import 'material/warm.dart';
import 'parts/toast.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// Gives an app Streamline: the theme for the platform's brightness (or
/// [brightness]), the page's enamel, the type and icon defaults, and
/// a toaster.
///
/// [StreamlineApp] puts one round every route; an app on another
/// `WidgetsApp` puts one in its builder.
///
/// {@category Theme}
class StreamlineHost extends StatelessWidget {
  /// Hosts [child] in [theme] by day and [darkTheme] by night.
  const StreamlineHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The day theme; Streamline's own when null.
  final StreamlineThemeData? theme;

  /// The night theme; Streamline's own when null.
  final StreamlineThemeData? darkTheme;

  /// Night or day; the platform's when null.
  final Brightness? brightness;

  /// The material's strength over the theme's own, when given.
  final StreamlineEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? darkTheme ?? StreamlineThemeData.night()
        : theme ?? StreamlineThemeData.day();
    final dial = effects;
    if (dial != null) data = data.copyWith(effects: dial);
    return StreamlineTheme(
      data: data,
      child: ColoredBox(
        color: data.colors.page,
        child: _WarmUp(
          child: DefaultTextStyle(
            style: data.textTheme.body,
            child: IconTheme(
              // A mark beside words grows with the reader's text, as they do.
              data: IconThemeData(
                color: data.colors.ink,
                size: 20,
                applyTextScaling: true,
              ),
              child: StreamlineToaster(child: child),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
    );
  }
}

/// An app in Streamline: a [WidgetsApp] with Streamline's theme, page
/// transitions and localizations.
///
/// ```dart
/// void main() => runApp(
///   StreamlineApp(
///     title: 'Stint',
///     theme: StreamlineThemeData.day(),
///     darkTheme: StreamlineThemeData.night(),
///     home: const Today(),
///   ),
/// );
/// ```
///
/// {@category Theme}
class StreamlineApp extends StatefulWidget {
  /// An app navigated by routes.
  const StreamlineApp({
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
  const StreamlineApp.router({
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

  /// The router, for [StreamlineApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Wraps the navigator, under the host.
  final TransitionBuilder? builder;

  /// The app's name for the platform.
  final String title;

  /// The day theme.
  final StreamlineThemeData? theme;

  /// The night theme.
  final StreamlineThemeData? darkTheme;

  /// Night or day; the platform's when null.
  final Brightness? brightness;

  /// The material's strength over the themes' own.
  final StreamlineEffects? effects;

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
  State<StreamlineApp> createState() => _StreamlineAppState();
}

class _StreamlineAppState extends State<StreamlineApp> {
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return StreamlineHost(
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
            ? StreamlineThemeData.night()
            : StreamlineThemeData.day());
    final color = data.colors.accent;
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
            navigatorObservers: widget.navigatorObservers,
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => StreamlinePageRoute<T>(settings: settings, builder: builder),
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

/// A Streamline page: on its own enamel, it slides in from the end over the
/// page below, which gives way a little toward the start; going back, the
/// reverse. Nothing fades: a steel page slides, it does not dissolve.
/// With Reduce Motion it is simply there.
///
/// {@category Navigation}
class StreamlinePageRoute<T> extends PageRoute<T> {
  /// A route showing [builder]'s page.
  StreamlinePageRoute({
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
      color: StreamlineTheme.of(context).colors.page,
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

/// On the web, draws the warm-up on the screen once, in the first frame,
/// over the page and under a cover in its colour: see [warmOnScreen].
/// Builds the renderer's programs off screen after the first frame, once
/// for the page (see `warm.dart`). Only the web compiles them on demand.
class _WarmUp extends StatefulWidget {
  const _WarmUp({required this.child});

  final Widget child;

  @override
  State<_WarmUp> createState() => _WarmUpState();
}

class _WarmUpState extends State<_WarmUp> {
  static bool _done = !kIsWeb;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_done) return;
    _done = true;
    final metal = Metal.of(context);
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => warmOffScreen(metal, ratio),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
