import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material/ink.dart';
import 'material/part.dart';
import 'parts/toast.dart';
import 'theme/device.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// Gives an app Streamline: the theme for light or dark mode, the page's
/// colour, the default text and icon styles, and a [StreamlineToaster].
///
/// [StreamlineApp] has one already. In a `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp`, put one in its `builder`.
///
/// {@category Theme}
class StreamlineHost extends StatelessWidget {
  /// Shows [child] with [theme] in light mode and [darkTheme] in dark mode.
  const StreamlineHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The theme in light mode; null uses [StreamlineThemeData.light].
  final StreamlineThemeData? theme;

  /// The theme in dark mode; null uses [StreamlineThemeData.dark].
  final StreamlineThemeData? darkTheme;

  /// Light or dark mode; null follows the platform.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `StreamlineDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [StreamlineTheme] around it.
  final StreamlineDevice? device;

  /// How strongly the materials shine, in place of the theme's; null keeps the
  /// theme's.
  final StreamlineEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? darkTheme ?? StreamlineThemeData.dark()
        : theme ?? StreamlineThemeData.light();
    final dial = effects;
    if (dial != null || device != null) {
      data = data.copyWith(effects: dial, device: device);
    }
    final themed = StreamlineTheme(
      data: data,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _statusBarOver(data.colors.page),
        child: ColoredBox(
          color: data.colors.page,
          child: _InkLoader(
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
      ),
    );
    // Streamline's floors, unless the app declared its own.
    final above = RawTapTargets.maybeOf(context);
    final tall = data.device == StreamlineDevice.mobile;
    if (above != null && !tall) return themed;
    final targets = above ?? StreamlineTheme.tapTargets;
    return RawTapTargetScope(
      // What is made for a finger is as large to press with a mouse.
      targets: tall ? targets.copyWith(pointer: targets.touch) : targets,
      child: themed,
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

/// An app in Streamline: a [WidgetsApp] with Streamline's theme, page
/// transitions, localizations and toasts.
///
/// ```dart
/// void main() => runApp(
///   StreamlineApp(
///     title: 'Stint',
///     theme: StreamlineThemeData.light(),
///     darkTheme: StreamlineThemeData.dark(),
///     home: const Today(),
///   ),
/// );
/// ```
///
/// {@category Theme}
class StreamlineApp extends StatefulWidget {
  /// An app that navigates with a [Navigator].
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
    this.device,
    this.effects,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
  }) : routerConfig = null;

  /// An app that navigates with a [routerConfig].
  const StreamlineApp.router({
    super.key,
    required RouterConfig<Object> this.routerConfig,
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.device,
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

  /// The named routes.
  final Map<String, WidgetBuilder> routes;

  /// The name of the first route.
  final String? initialRoute;

  /// Builds a route that isn't in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds a route when nothing else does.
  final RouteFactory? onUnknownRoute;

  /// The observers of the [Navigator].
  final List<NavigatorObserver> navigatorObservers;

  /// The router, for [StreamlineApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Builds what stands round the pages, inside the [StreamlineHost].
  final TransitionBuilder? builder;

  /// The app's name, which the platform shows.
  final String title;

  /// The theme in light mode; null uses [StreamlineThemeData.light].
  final StreamlineThemeData? theme;

  /// The theme in dark mode; null uses [StreamlineThemeData.dark].
  final StreamlineThemeData? darkTheme;

  /// Light or dark mode; null follows the platform.
  final Brightness? brightness;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `StreamlineDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [StreamlineTheme] around it.
  final StreamlineDevice? device;

  /// How strongly the materials shine, in place of the themes'; null keeps the
  /// themes'.
  final StreamlineEffects? effects;

  /// The app's language; null follows the platform.
  final Locale? locale;

  /// The app's localizations, before those of ui_core.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The languages the app supports.
  final Iterable<Locale> supportedLocales;

  /// Whether debug builds show a banner.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts; null uses Flutter's.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions; null uses Flutter's.
  final Map<Type, Action<Intent>>? actions;

  /// The id under which the app's state is restored; null doesn't restore it.
  final String? restorationScopeId;

  @override
  State<StreamlineApp> createState() => _StreamlineAppState();
}

class _StreamlineAppState extends State<StreamlineApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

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
      device: widget.device,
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
            ? StreamlineThemeData.dark()
            : StreamlineThemeData.light());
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
class StreamlinePageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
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
  Duration get motionDuration => const Duration(milliseconds: 320);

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
    const change = _StreamlinePageTransitions();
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

class _StreamlinePageTransitions extends PageTransitionsBuilder {
  const _StreamlinePageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = ColoredBox(
      color: StreamlineTheme.of(context).colors.page,
      child: child,
    );
    if (rawReduceMotionOf(context)) return page;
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

/// Loads the shader that everything is drawn with. On the web it shows [child]
/// only then, as without it the first frames would be slow. The app's first
/// frame waits for it too.
class _InkLoader extends StatefulWidget {
  const _InkLoader({required this.child});

  final Widget child;

  @override
  State<_InkLoader> createState() => _InkLoaderState();
}

class _InkLoaderState extends State<_InkLoader> {
  late bool _ready = InkProgram.isReady;

  @override
  void initState() {
    super.initState();
    // Off the web the first frame doesn't wait for it.
    unawaited(_ready ? InkProgram.load() : _load());
  }

  Future<void> _load() async {
    final binding = RendererBinding.instance..deferFirstFrame();
    await InkProgram.load();
    if (mounted) setState(() => _ready = true);
    binding.allowFirstFrame();
  }

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    windowPieces: const [_drained],
    child: Opacity(
      opacity: _ready ? 1 : 0,
      alwaysIncludeSemantics: true,
      child: widget.child,
    ),
  );
}

Widget _drained(BuildContext context) => const CustomPaint(painter: _Drained());

/// Draws a dot too faint to see, in the colours of a disabled component. The
/// renderer needs a shader for them, which is then ready before a date picker
/// opens.
class _Drained extends CustomPainter {
  const _Drained();

  @override
  void paint(Canvas canvas, Size size) {
    const dot = Rect.fromLTWH(0, 0, 1, 1);
    canvas
      ..saveLayer(dot, Paint()..colorFilter = ColorFilter.matrix(unlit(1)))
      ..drawRect(dot, Paint()..color = const Color(0x01000000))
      ..restore();
  }

  @override
  bool shouldRepaint(_Drained old) => false;
}
