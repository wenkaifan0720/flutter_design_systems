import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'bar_flight.dart';
import 'concentric.dart';
import 'dim.dart';
import 'glass.dart';
import 'ground.dart';
import 'hand.dart';
import 'indicator.dart';
import 'moving_page.dart';
import 'near_tap.dart' show NearTaps;
import 'opened_by.dart' show MouseHeard;
import 'over_all.dart' show HostLook;
import 'over_keyboard.dart';
import 'page_beneath.dart';
import 'page_zoom.dart';
import 'programs.dart';
import 'pull.dart' show keptFinger;
import 'ramp.dart';
import 'run.dart';
import 'scroll_owner.dart';
import 'sizes.dart';
import 'source.dart' show Source, fillOf, placeIn, sourceIn;
import 'squircle.dart';
import 'staged.dart';
import 'style.dart' show GlassSettings, GlassStyle;
import 'toast.dart';
import 'tones.dart' show GlassAccent, pageInk;
import 'traversal.dart';
import 'type.dart';
import 'window_active.dart';

/// The least a tap or a click on a glass part reaches: 28 by 28 points for a finger, a small [GlassButton]'s height and Apple's least for
/// iOS, and 24 by 24 for a pointer. [GlassHost] declares it for what stands on it; an app that wants larger targets gives its own.
const glassTapTargets = RawTapTargets(
  touch: Size.square(28),
  pointer: Size.square(24),
);

/// What every page of a glass app stands on: the page's own colour (glass needs an opaque page under it), a [GlassScope], words and icons
/// in the ink of the brightness, a [GlassToaster] for [GlassToaster.show], and glass's scrolling ([GlassScrollBehavior]). [GlassApp] puts
/// one under every route; an app on `WidgetsApp`, `MaterialApp` or `CupertinoApp` puts one in its `builder`.
///
/// An app with a single glass screen can put one round that screen instead. Menus, popovers and sheets then open on it; an alert
/// (`showGlassAlert`) opens over the whole app and needs the host in the `builder`.
///
/// It holds the app's first frame until the shaders which that frame is drawn with are loaded (three seconds at most), so an app needs no
/// `await loadGlass()` before `runApp`. Where they come later, as in an app that opens its first glass page after others, glass is drawn as
/// a plain fill until they are there. A web build without WebAssembly is too slow for glass and draws it as with Reduce Transparency, unless
/// [glassWithoutWasm] is set.
///
/// On Android it gives the status and navigation bars the page's brightness, so that their icons show on it; iOS chooses its own.
///
/// Where an on-screen keyboard would cover the field that is typed in, the list that field is in scrolls it over the keyboard, and a list goes
/// on until its last row is over the keyboard too. A page needs no room of its own for that; one that leaves it has it once.
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFF0088FF),
///   pageRouteBuilder: <T>(settings, builder) => GlassPageRoute<T>(settings: settings, builder: builder),
///   builder: (context, child) => GlassHost(child: child!),
///   home: const Home(),
/// )
/// ```
class GlassHost extends StatefulWidget {
  /// Glass's ground under [child].
  const GlassHost({
    super.key,
    required this.child,
    this.brightness,
    this.device,
    this.windowActive,
    this.accent,
    this.style,
    this.tintAmount,
    this.pageColor,
    this.textStyle,
    this.toasts = true,
    this.tapTargets = glassTapTargets,
    this.scrollBehavior = const GlassScrollBehavior(),
    this.glassWithoutWasm = false,
  });

  /// What stands on it, usually the app's navigator.
  final Widget child;

  /// Light or dark; the platform's when null, whatever the app's own theme says. In a `MaterialApp`'s `builder` give
  /// `Theme.of(context).brightness` to follow that.
  final Brightness? brightness;

  /// Whose design the parts have, a phone's or a Mac's. When null, that of the device the app presents: see [GlassDevice].
  final GlassDevice? device;

  /// Whether the app's window is the one in use. In one that isn't, a Mac's controls go grey where they are in the accent, as Apple's do.
  ///
  /// When null, an app on macOS finds out by itself, and every other one, a web page too, is always in use. An app with several windows gives
  /// each its own answer.
  final bool? windowActive;

  /// The accent of the parts given no colour of their own, and of the keyboard's ring; [GlassAccent.blue] when null.
  final GlassAccent? accent;

  /// How all glass looks and moves; [GlassStyle.standard] when null.
  final GlassStyle? style;

  /// How tinted all glass is, from -1, Apple's clear end, to 1, its tinted end; 0, Apple's default, when null. See [GlassScope.tintAmount].
  final double? tintAmount;

  /// The page's own colour, where nothing else lies; white in light mode and black in dark mode when null.
  ///
  /// Every page that comes in on a [GlassPageRoute] has it under it, so that it covers the page before it; one with another colour gives its
  /// own ([GlassPageRoute.pageColor]). An app that draws a picture behind all its pages, in [GlassApp.builder] for one, gives a clear colour
  /// here, `Color(0x00000000)`: the picture then shows through them.
  final Color? pageColor;

  /// The words' style, over 17 points, or a Mac's 13 ([GlassDevice]), in the ink of the brightness.
  ///
  /// Without a font of its own, the words on an iPhone, an iPad or a Mac are in the system's, spaced for their size as Apple spaces it; give a
  /// [TextStyle.letterSpacing] to space them otherwise.
  final TextStyle? textStyle;

  /// Whether it holds a [GlassToaster] at the bottom of the page.
  final bool toasts;

  /// The least a tap or a click reaches on the parts under it, for a finger and for a pointer.
  final RawTapTargets tapTargets;

  /// How lists scroll on it. An app that wants something else of it, such as lists a mouse can drag, extends [GlassScrollBehavior], so that
  /// large titles and pages of lists go on as on an iPhone.
  final ScrollBehavior scrollBehavior;

  /// Whether glass is drawn in a web build without WebAssembly too, where a page with it comes to a few frames a second. It holds for the
  /// whole app and is read once, when the host is first built.
  final bool glassWithoutWasm;

  @override
  State<GlassHost> createState() => _GlassHostState();
}

class _GlassHostState extends State<GlassHost>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // What is presented over the app greys the tint under it.
  late final _dim = TintDim(this);

  // Whether the system says that another app is in use.
  late bool _left = _leftIn(WidgetsBinding.instance.lifecycleState);

  static bool _leftIn(AppLifecycleState? state) =>
      state != null && state != AppLifecycleState.resumed;

  // Windows and Linux tell it too, and a web page that loses the keyboard to a frame beside it: their controls keep the accent.
  bool get _active =>
      widget.windowActive ??
      (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS || !_left);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final left = _leftIn(state);
    if (left != _left) setState(() => _left = left);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    MouseHeard.release();
    GlassPrograms.hosted(there: false);
    _dim.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    MouseHeard.hold();
    GlassPrograms.awaited = true;
    GlassPrograms.load(anyway: widget.glassWithoutWasm);
    GlassPrograms.hosted(there: true);
  }

  @override
  Widget build(BuildContext context) {
    final asked = widget.brightness,
        dark =
            (asked ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    final plain = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        told = widget.pageColor,
        // Opaque in any case: glass needs that under it.
        ground = told == null
            ? plain
            : Color.alphaBlend(told, plain),
        lays = told == null || told.a >= 1 ? ground : null;
    // The host's own scrolling (Material's, Cupertino's) gives way to glass's. What the app puts here, a navigator of its own above all, has
    // a node of its own for a screen reader from the start: else the first menu or list that opens over a page would put a node above the
    // page's, and a browser takes the keys away from the field being typed in when the page's element moves under it.
    Widget child = ScrollConfiguration(
      behavior: widget.scrollBehavior,
      child: Semantics(
        explicitChildNodes: true,
        // Round the navigator, which takes the order for its routes. The keys that scroll a page find it on any route, also one that is no
        // [GlassPageRoute].
        child: PageOrder(
          child: RawPageKeys(child: OverKeyboard(child: widget.child)),
        ),
      ),
    );
    // On a screen of its own in an app without glass, menus and popovers would open in the Navigator's overlay, off this page.
    if (Overlay.maybeOf(context) != null) child = Overlay.wrap(child: child);
    child = ScreenHolder(child: ScrollOwner(child: child));
    // What lies on the page takes its colour into account where the app gives one.
    child = told == null
        ? Ground.unknown(lays: lays, child: child)
        : Ground(color: told, lays: lays, child: child);
    final Widget page = GlassScope(
      accent: widget.accent,
      style: widget.style,
      tintAmount: widget.tintAmount,
      child: CustomPaint(
        painter: _Ground(ground, MediaQuery.devicePixelRatioOf(context)),
        // What repaints above the routes alone, such as the overlay putting in or taking out entries that draw nothing, then leaves the
        // ground's own picture as it was, so the glass on the page isn't captured again.
        child: RepaintBoundary(
          child: NearTaps(
            child: _HostWords(
              dark: dark,
              style: widget.textStyle,
              child: HostLook(
                look: _look(widget, active: _active),
                child: widget.toasts
                    ? GlassToaster(brightness: asked, child: child)
                    : child,
              ),
            ),
          ),
        ),
      ),
    );
    // A phone draws its status bar's signs, and Android its navigation bar's, as the app says, not by what lies under them: they are told the
    // page's brightness, so that they can be read on a dark page of a phone in light mode too.
    final icons = dark ? Brightness.light : Brightness.dark;
    return GlassDeviceScope(
      device: widget.device,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: const Color(0x00000000),
          statusBarIconBrightness: icons,
          // iOS is told the page's.
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: told ?? plain,
          systemNavigationBarIconBrightness: icons,
        ),
        child: WindowActive(
          active: _active,
          child: TintDimScope(
            notifier: _dim,
            child: RawTapTargetScope(
              targets: widget.tapTargets,
              // In a builder of its own, so that a change of the screen (a keyboard coming up) builds no more than this.
              child: Builder(
                builder: (context) {
                  final media = MediaQuery.of(context),
                      slop = media.gestureSettings.touchSlop;
                  return MediaQuery(
                    data: media.copyWith(
                      platformBrightness: asked,
                      // Flutter's own 18 stands where nobody told one.
                      gestureSettings: slop == null || slop == kTouchSlop
                          ? const DeviceGestureSettings(touchSlop: _slack)
                          : null,
                    ),
                    child: page,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // What [host] gives the parts on it, without its ground, round something that opens from there elsewhere in the app.
  static Widget Function(Widget child) _look(
    GlassHost host, {
    required bool active,
  }) =>
      (child) => Builder(
        builder: (context) => WindowActive(
          active: active,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(platformBrightness: host.brightness),
            child: withAccent(
              host.accent,
              GlassSettings(
                style: host.style,
                tintAmount: host.tintAmount,
                child: Builder(
                  builder: (context) => _HostWords(
                    dark:
                        MediaQuery.platformBrightnessOf(context) ==
                        Brightness.dark,
                    style: host.textStyle,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  // How far a finger goes before a list takes it, as on an iPhone: the list then stays that far behind it and no further (iOS 27.2: 300
  // points in 1.2 s move the page 284, 60 in 3 s move it 50). Android tells its own.
  static const _slack = 10.0;
}

// Words and icons in the ink of a page.
class _HostWords extends StatelessWidget {
  const _HostWords({
    required this.dark,
    required this.style,
    required this.child,
  });

  final bool dark;
  final TextStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = pageInk(context)
        .at(dark ? 1 : 0, GlassScope.highContrastOf(context) ? 1 : 0);
    return DefaultTextStyle(
      // A browser's fonts lack ⌘ and its like: ui_core's font of them comes after the page's, whatever the app's typeface.
      style: const RawTypeface().apply(
        SystemTextStyle(
          fontFamily: SystemTextStyle.nameFor(
            Directionality.maybeOf(context) ?? TextDirection.ltr,
          ),
          fontSize: Sizes.of(context).body,
          // One way for the words of an app and of every part ([SystemTextStyle] says why).
          leadingDistribution: TextLeadingDistribution.even,
          color: ink,
          decoration: TextDecoration.none,
        ).merge(style),
      ),
      child: IconTheme(
        data: IconThemeData(color: ink, size: macSizesAt(context) ? 17 : 22),
        child: child,
      ),
    );
  }
}

// The page's colour.
class _Ground extends CustomPainter {
  _Ground(this.color, this.dpr) : super(repaint: GlassPrograms.trial);

  final Color color;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final page = Offset.zero & size;
    if (GlassPrograms.trial.value case final draw?) {
      // Under the page's colour, and no further than the page: nothing of it is seen, whatever lies on the page.
      canvas
        ..save()
        ..clipRect(page)
        ..scale(1 / dpr);
      draw(canvas);
      canvas.restore();
    }
    canvas.drawRect(page, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Ground old) => old.color != color || old.dpr != dpr;
}

/// A glass app on `WidgetsApp`: [GlassHost] under every route, pages that come in from the side ([GlassPageRoute]), ui_core's words in
/// every language it ships, and no Material or Cupertino beneath it.
///
/// ```dart
/// void main() => runApp(const GlassApp(home: Today()));
/// ```
///
/// In a browser a swipe sideways over a page can go back in the history; `overscroll-behavior: none` in `web/index.html` stops that.
class GlassApp extends StatefulWidget {
  /// An app of [home] or [routes].
  const GlassApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.onNavigationNotification,
    this.navigatorObservers = const [],
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.brightness,
    this.device,
    this.windowActive,
    this.accent,
    this.style,
    this.tintAmount,
    this.pageColor,
    this.textStyle,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const [Locale('en', 'US')],
    this.scrollBehavior,
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.glassWithoutWasm = false,
  }) : routerConfig = null,
       routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null;

  /// An app of a router: its [routerConfig], or its parts, of which it needs at least the [routerDelegate].
  const GlassApp.router({
    super.key,
    this.routerConfig,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.onNavigationNotification,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.brightness,
    this.device,
    this.windowActive,
    this.accent,
    this.style,
    this.tintAmount,
    this.pageColor,
    this.textStyle,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const [Locale('en', 'US')],
    this.scrollBehavior,
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.glassWithoutWasm = false,
  }) : assert(routerConfig != null || routerDelegate != null),
       navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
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

  /// Builds the routes the app opens with.
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Builds a route no other way could.
  final RouteFactory? onUnknownRoute;

  /// Hears whether there is a page to go back to.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// The navigator's observers.
  final List<NavigatorObserver> navigatorObservers;

  /// The router, for [GlassApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Tells the router the platform's routes, for [GlassApp.router].
  final RouteInformationProvider? routeInformationProvider;

  /// Reads those routes, for [GlassApp.router].
  final RouteInformationParser<Object>? routeInformationParser;

  /// Builds the router's pages, for [GlassApp.router].
  final RouterDelegate<Object>? routerDelegate;

  /// Hands the platform's back button to the router, for [GlassApp.router].
  final BackButtonDispatcher? backButtonDispatcher;

  /// Wraps every page, on the glass's ground.
  final TransitionBuilder? builder;

  /// The app's name for the platform.
  final String title;

  /// The app's name in the language in force; [title] when null.
  final GenerateAppTitle? onGenerateTitle;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// See [GlassHost.device].
  final GlassDevice? device;

  /// See [GlassHost.windowActive].
  final bool? windowActive;

  /// See [GlassHost.accent].
  final GlassAccent? accent;

  /// See [GlassHost.style].
  final GlassStyle? style;

  /// See [GlassHost.tintAmount]. An app may bind a slider of its own to it: a new amount draws the glass again, and nothing else.
  final double? tintAmount;

  /// See [GlassHost.pageColor].
  final Color? pageColor;

  /// See [GlassHost.textStyle].
  final TextStyle? textStyle;

  /// The locale; the platform's when null.
  final Locale? locale;

  /// The app's own localizations; ui_core's words follow them.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Chooses the locale from those the user prefers.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Chooses the locale where [localeListResolutionCallback] doesn't.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The locales the app speaks.
  final Iterable<Locale> supportedLocales;

  /// See [GlassHost.scrollBehavior]; [GlassScrollBehavior] when null.
  final ScrollBehavior? scrollBehavior;

  /// Whether Flutter's bars of how long the frames take show.
  final bool showPerformanceOverlay;

  /// Whether the app shows as a screen reader hears it.
  final bool showSemanticsDebugger;

  /// Whether the debug banner shows.
  final bool debugShowCheckedModeBanner;

  /// The app's own shortcuts.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's own actions.
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope's id.
  final String? restorationScopeId;

  /// See [GlassHost.glassWithoutWasm].
  final bool glassWithoutWasm;

  @override
  State<GlassApp> createState() => _GlassAppState();
}

class _GlassAppState extends State<GlassApp> {
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return GlassHost(
      brightness: widget.brightness,
      device: widget.device,
      windowActive: widget.windowActive,
      accent: widget.accent,
      style: widget.style,
      tintAmount: widget.tintAmount,
      pageColor: widget.pageColor,
      textStyle: widget.textStyle,
      scrollBehavior: widget.scrollBehavior ?? const GlassScrollBehavior(),
      glassWithoutWasm: widget.glassWithoutWasm,
      child: builder == null
          ? child ?? const SizedBox()
          // From here on, so that what it reads and copies has the app's own brightness.
          : Builder(builder: (context) => builder(context, child)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = (widget.accent ?? GlassAccent.blue).light;
    return widget.routerConfig != null || widget.routerDelegate != null
        ? WidgetsApp.router(
            key: GlobalObjectKey(this),
            routerConfig: widget.routerConfig,
            routeInformationProvider: widget.routeInformationProvider,
            routeInformationParser: widget.routeInformationParser,
            routerDelegate: widget.routerDelegate,
            backButtonDispatcher: widget.backButtonDispatcher,
            onNavigationNotification: widget.onNavigationNotification,
            builder: _host,
            title: widget.title,
            onGenerateTitle: widget.onGenerateTitle,
            color: color,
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
            navigatorObservers: widget.navigatorObservers,
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => GlassPageRoute<T>(settings: settings, builder: builder),
            home: widget.home,
            routes: widget.routes,
            initialRoute: widget.initialRoute,
            onGenerateRoute: widget.onGenerateRoute,
            onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
            onUnknownRoute: widget.onUnknownRoute,
            onNavigationNotification: widget.onNavigationNotification,
            builder: _host,
            title: widget.title,
            onGenerateTitle: widget.onGenerateTitle,
            color: color,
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
  }
}

/// Round a view that scrolls sideways and shows where it is on a desktop, as a wide table. Others show nothing.
class SidewaysBar extends InheritedWidget {
  /// Gives the view in [child] its bar.
  const SidewaysBar({super.key, required super.child});

  static bool _over(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SidewaysBar>() != null;

  @override
  bool updateShouldNotify(SidewaysBar old) => false;
}

/// Scrolling in a glass app: the platform's physics, nothing piled up at an edge, and on a desktop a thin bar in the ink where a view
/// runs up and down; on an iPhone a thinner one shows while it moves, as iOS's indicator does.
class GlassScrollBehavior extends ScrollBehavior {
  /// Glass's scrolling.
  const GlassScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  /// The platform in force ([RawPlatformScope]), so that a phone's look in a desktop's browser scrolls as on a phone, with no desktop bar.
  @override
  TargetPlatform getPlatform(BuildContext context) =>
      RawPlatformScope.of(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      switch (getPlatform(context)) {
        // With the list itself, to learn whether a large title rides on it.
        TargetPlatform.iOS ||
        TargetPlatform.macOS => GlassBouncingScrollPhysics._of(
          _listOf(context),
          parent: const RangeMaintainingScrollPhysics(),
        ),
        _ => _PullPhysics(
          _listOf(context),
          parent: super.getScrollPhysics(context),
        ),
      };

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      getPlatform(context) == TargetPlatform.iOS
      ? (event) => _Flick(event.kind)
      : super.velocityTrackerBuilder(context);

  static Element? _listOf(BuildContext context) => switch (context) {
    Element(widget: Scrollable()) => context,
    _ => null,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final platform = getPlatform(context);
    // A Mac's design has a Mac's bar, also in an app that presents itself as iOS's.
    final desktop =
        macSizesAt(context) ||
        switch (platform) {
          TargetPlatform.linux ||
          TargetPlatform.macOS ||
          TargetPlatform.windows => true,
          _ => false,
        };
    if (axisDirectionToAxis(details.direction) != Axis.vertical &&
        !(desktop && SidewaysBar._over(context))) {
      return child;
    }
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    if (platform == TargetPlatform.iOS && !desktop) {
      return ScrollIndicator(
        controller: details.controller,
        dark: dark,
        child: child,
      );
    }
    if (!desktop) return child;
    return RawScrollbar(
      controller: details.controller,
      thickness: 6,
      radius: const Radius.circular(3),
      thumbColor: (dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
          .withValues(alpha: .35),
      child: child,
    );
  }
}

// The speed a finger leaves a list with. Flutter's is nothing once .04 s have gone by without a move; an iPhone's list goes on as far after .22 s
// of that as after none. In a browser that is busy the last move and the lift are often .04 s apart, and the list stopped dead. The .13 are ours:
// a finger that rests in a browser sends no moves either.
class _Flick extends IOSScrollViewFlingVelocityTracker {
  _Flick(super.kind);

  static const _still = Duration(milliseconds: 130);

  final _since = GestureBinding.instance.samplingClock.stopwatch();
  VelocityEstimate? _speed;

  @override
  void addPosition(Duration time, Offset position) {
    super.addPosition(time, position);
    _speed = super.getVelocityEstimate();
    _since
      ..start()
      ..reset();
  }

  @override
  VelocityEstimate getVelocityEstimate() => switch (_speed) {
    final speed? when _since.elapsed <= _still => speed,
    _ => super.getVelocityEstimate(),
  };
}

/// A Mac's list on its way back from past its end: quickest at first, half of the way in .05 s, and there in .3 to .4 (SwiftUI's, macOS 27.3). Not
/// exported.
class MacReturn extends Simulation {
  /// The way from [from] to [to].
  MacReturn(this.from, this.to);

  /// Where the list is let go.
  final double from;

  /// Where it rests.
  final double to;

  static const _rate = 13.8;

  double _left(double time) => (from - to) * math.exp(-_rate * time);

  @override
  double x(double time) => isDone(time) ? to : to + _left(time);

  @override
  double dx(double time) => isDone(time) ? 0 : -_rate * _left(time);

  @override
  bool isDone(double time) => _left(time).abs() < .25;
}

/// How far iOS's list under a large title, [length] high, lies past its top once a finger has moved it by [finger].
double iosPull(double finger, double length) =>
    GlassBouncingScrollPhysics._past(finger, length, true);

/// The give of a list pulled past its edge, as Apple's lists measure on an iPhone and an iPad, upright and on its side. When the finger
/// has gone f points past the edge of a list d points long on screen, the list lies
///
///     .426 d (1 - e^(-f / (.68 d)))
///
/// points past it: at first a little under half as far as the finger, and less and less after. A list under a large title (a
/// [GlassNavigationBar] with large on and the list's controller) gives more, and lies
///
///     37.8 (1 - e^(-f / 46.4)) + .626 d (1 - e^(-f / (1.185 d)))
///
/// points past it: at first it keeps up with the finger and a little more, and then it gives less and less, up to .626 d + 37.8. With a Mac's
/// sizes two fingers pull it past its edge by .07 of their way, and down over a [GlassRefreshControl] by all of it for the first 69 points. Going
/// back, it retraces the same way, and a step that reaches the edge goes one to one up to it. Letting go, and flinging, are
/// [BouncingScrollPhysics]'s; under a finger that rests and goes on, it goes on at once, where those wait for 3.5 points. Which list lies
/// under a large title it learns through [GlassScrollBehavior], which a [GlassApp] gives, so a list given these physics of its own learns
/// it too; under a large title the app draws itself, set [largeTitle].
///
/// ```dart
/// ListView(physics: const GlassBouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), children: rows)
/// ```
class GlassBouncingScrollPhysics extends ScrollPhysics implements GoesFurther {
  /// Creates it.
  const GlassBouncingScrollPhysics({
    this.decelerationRate = ScrollDecelerationRate.normal,
    super.parent,
    this.largeTitle = false,
  }) : _list = null;

  const GlassBouncingScrollPhysics._of(
    this._list, {
    this.decelerationRate = ScrollDecelerationRate.normal,
    super.parent,
    this.largeTitle = false,
  });

  /// How quickly a thrown list slows down.
  final ScrollDecelerationRate decelerationRate;

  /// Whether the list lies under a large title, and gives more. Under a [GlassNavigationBar] with [GlassNavigationBar.large] on and the
  /// list's controller it does without this.
  final bool largeTitle;

  // The list it moves, to learn at each step whether a large title rides on it. Not the controller: an app may give a list that stands another
  // one, and the list keeps its physics.
  final Element? _list;

  // Under no large title (Task details, a Form under an inline title, pulled past its top and past its foot; a List under an inline title): f
  // from 0 to 500, within 4.8 points rms.
  static const _plain = .426, _plainFinger = .68;

  // Under a large title, fitted to deep pulls on a phone and on an iPad, f counted from where the
  // list starts moving: within 3.7 points of Apple's from 30 points of finger to 600. A quick part, the same on every list: how far it goes at
  // most, and the finger's scale for it.
  static const _quick = 37.8, _quickFinger = 46.4;
  // A deep part that grows with the list: how far it goes at most, and the finger's scale for it, as shares of the list's length.
  static const _deep = .626, _deepFinger = 1.185, _phone = 956.0;

  // Past the edge of a Mac's list two fingers have .07 of their way: 14 points for 200, and 28 for 400. Where they pull a refresh down it comes along
  // for 69 first (SwiftUI's, macOS 27.3). A finger on a touch screen pulls it as an iPhone's, whatever the sizes.
  static const _mac = .07, _macAlong = 69.0;
  bool get _onMac => switch (_list) {
    final list? when list.mounted && !MouseHeard.finger => macSizesAt(list),
    _ => false,
  };

  // The length on screen of [position]'s list.
  static double _length(ScrollMetrics position) {
    final d = position.viewportDimension;
    return d > 0 && d.isFinite ? d : _phone;
  }

  static double _past(double finger, double d, bool large) => large
      ? _quick * (1 - math.exp(-finger / _quickFinger)) +
            _deep * d * (1 - math.exp(-finger / (_deepFinger * d)))
      : _plain * d * (1 - math.exp(-finger / (_plainFinger * d)));

  // The finger that puts the list [past] its edge. Under a large title the curve rises and bends one way only, so Newton's steps from 0
  // climb to it.
  static double _fingerFor(double past, double d, bool large) {
    if (!large) {
      return -_plainFinger *
          d *
          math.log(1 - math.min(past / (_plain * d), 1 - 1e-9));
    }
    final want = math.min(past, (_quick + _deep * d) * (1 - 1e-9));
    var finger = 0.0;
    for (var i = 0; i < 60; i++) {
      final slope =
          _quick / _quickFinger * math.exp(-finger / _quickFinger) +
          _deep / _deepFinger * math.exp(-finger / (_deepFinger * d));
      final step = (want - _past(finger, d, true)) / slope;
      finger += step;
      if (step.abs() < 1e-9) break;
    }
    return finger;
  }

  @override
  GlassBouncingScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      GlassBouncingScrollPhysics._of(
        _list ?? _listOf(ancestor),
        parent: buildParent(ancestor),
        decelerationRate: decelerationRate,
        largeTitle: largeTitle,
      );

  // What this has from Flutter's. It doesn't extend them, for they swallow the first 3.5 points after each rest of the finger and can't be
  // told not to; Apple's list goes on with the finger's first third of a point.
  BouncingScrollPhysics get _flutters =>
      BouncingScrollPhysics(decelerationRate: decelerationRate, parent: parent);

  @override
  double? get dragStartDistanceMotionThreshold => null;

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) =>
      _flutters.applyBoundaryConditions(position, value);

  @override
  double carriedMomentum(double existingVelocity) =>
      _flutters.carriedMomentum(existingVelocity);

  @override
  double get minFlingVelocity => _flutters.minFlingVelocity;

  @override
  double get maxFlingVelocity => _flutters.maxFlingVelocity;

  @override
  SpringDescription get spring => _flutters.spring;

  // The list, from the app's physics these are put over.
  static Element? _listOf(ScrollPhysics? physics) {
    for (var p = physics; p != null; p = p.parent) {
      if (p is GlassBouncingScrollPhysics && p._list != null) {
        return p._list;
      }
    }
    return null;
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) =>
      _Pull.of(_list) != null ||
      // iOS's page gives however short it is.
      position.axis == Axis.vertical && _markOn(_pages, _list) != null ||
      super.shouldAcceptUserOffset(_longer(_list, position));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => _Pull.letGo(_list, position, velocity, _ballistic, gives: true);

  Simulation? _ballistic(ScrollMetrics position, double velocity) =>
      position.outOfRange && _onMac
      ? MacReturn(
          position.pixels,
          position.pixels < position.minScrollExtent
              ? position.minScrollExtent
              : position.maxScrollExtent,
        )
      : _flutters.createBallisticSimulation(position, velocity);

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      _Pull.drag(_list, position, offset, _give);

  double _give(ScrollMetrics position, double offset) {
    // A positive offset moves the list towards its start.
    final toStart = offset > 0,
        step = offset.abs(),
        sign = offset.sign,
        d = _length(position);
    final large = largeTitle || _markOn(_largeTitles, _list) != null,
        mac = _onMac,
        pulled = switch (_list) {
          final list? => _refreshed[list] ?? false,
          _ => false,
        };
    // How far along it comes past its top or past its foot, before it gives.
    double along(bool top) => top && pulled ? _macAlong : 0;
    double pastBy(double finger, bool top) => mac
        ? math.min(finger, along(top)) + _mac * math.max(finger - along(top), 0)
        : _past(finger, d, large);
    double fingerAt(double past, bool top) => mac
        ? math.min(past, along(top)) + math.max(past - along(top), 0) / _mac
        : _fingerFor(past, d, large);
    // Until its large title is gone a page moves one to one, however short it is.
    final end = math.max(
      position.maxScrollExtent + furtherOf(_list),
      position.minScrollExtent + _Left.roomOf(_list),
    );
    final ahead = toStart
        ? position.minScrollExtent - position.pixels
        : position.pixels - end;
    final behind = toStart
        ? position.pixels - end
        : position.minScrollExtent - position.pixels;
    if (behind > 0) {
      // Back along the same curve. One step can take a short list past both ends.
      final finger = fingerAt(behind, !toStart);
      if (step <= finger) {
        return sign * (behind - pastBy(finger - step, !toStart));
      }
      final left = step - finger, room = end - position.minScrollExtent;
      return sign *
          (behind +
              (left <= room ? left : room + pastBy(left - room, toStart)));
    }
    final room = math.max(-ahead, 0.0);
    if (step <= room) return offset;
    final past = math.max(ahead, 0.0);
    return sign *
        (room + pastBy(fingerAt(past, toStart) + step - room, toStart) - past);
  }
}

/// What comes out at the top of a list as the list is pulled, before the list gives, and goes in again before the list scrolls: the search
/// field under a title. Not exported.
abstract interface class ComesOut {
  /// How far it is out now, in points.
  double get out;
  set out(double points);

  /// How far it comes.
  double get whole;

  /// Whether a pull moves it now.
  bool get pulls;
}

final _comesOut = Expando<ComesOut>('comes out first');

/// Puts [part] at the top of what [controller] scrolls, or takes it away. Not exported.
void setComesOut(ScrollController controller, ComesOut? part) =>
    _comesOut[controller] = part;

/// Whether a finger on [position]'s list brings out what [setComesOut] put there: not with physics of the app's own that don't ask these.
/// Not exported.
bool bringsOut(ScrollPosition position) {
  for (ScrollPhysics? p = position.physics; p != null; p = p.parent) {
    if (p is GlassBouncingScrollPhysics) return p._list != null;
    if (p is _PullPhysics) return true;
    if (p is BouncingScrollPhysics || p is NeverScrollableScrollPhysics) {
      return false;
    }
  }
  return false;
}

// [list] as it scrolls with a keyboard over its foot.
ScrollMetrics _longer(Element? list, ScrollMetrics position) =>
    switch (furtherOf(list)) {
      0 => position,
      final more => position.copyWith(
        maxScrollExtent: position.maxScrollExtent + more,
      ),
    };

// How a list shares a finger's way with what comes out at its top. Where both stand is one number: how far the list is scrolled less how far
// the part is out.
abstract final class _Pull {
  static ComesOut? of(Element? scrollable) {
    final part = _markOn(_comesOut, scrollable);
    return part != null && part.pulls ? part : null;
  }

  // A finger's step (down is positive): what the list moves by.
  static double drag(
    Element? scrollable,
    ScrollMetrics position,
    double step,
    double Function(ScrollMetrics, double) list,
  ) {
    // A keyboard may cover the foot of the list now.
    lookAtFoot(scrollable);
    final moved = _drag(scrollable, position, step, list);
    // A screen reader scrolls a page by a drag of most of its height in one step.
    if (step.abs() < position.viewportDimension / 2) {
      _Left.mark(position, position.pixels - moved);
    }
    return moved;
  }

  static double _drag(
    Element? scrollable,
    ScrollMetrics position,
    double step,
    double Function(ScrollMetrics, double) list,
  ) {
    final part = of(scrollable),
        scrolled = position.pixels - position.minScrollExtent;
    if (part == null) return list(position, step);
    if (step > 0) {
      final taken = math.min(
        math.max(step - math.max(scrolled, 0), 0.0),
        part.whole - part.out,
      );
      if (taken > 0) part.out += taken;
      return list(position, step - taken);
    }
    final moved = list(position, step),
        taken = math.min(math.max(scrolled - moved, 0.0), part.out);
    if (taken > 0) part.out -= taken;
    return moved + taken;
  }

  // The finger let go: what comes out ends wholly out or in, and a page under a large title with the title whole or gone, by which is nearer to
  // where the throw would end. One thrown from in between goes to the place ahead of it: an Android's own throws are short, and it would turn
  // back. [gives] is whether the list goes past its ends.
  static Simulation? letGo(
    Element? scrollable,
    ScrollMetrics position,
    double velocity,
    Simulation? Function(ScrollMetrics, double) list, {
    required bool gives,
  }) {
    final part = of(scrollable),
        whole = part?.whole ?? 0,
        room = _Left.roomOf(scrollable),
        top = position.minScrollExtent,
        last = position.maxScrollExtent + furtherOf(scrollable);
    if (whole == 0 && room == 0 || position.pixels < top) {
      return list(_longer(scrollable, position), velocity);
    }
    final out = top - whole,
        gone = top + room,
        at = position.pixels - (part?.out ?? 0),
        // Apple's page that is only a little longer than the screen goes until its title is gone too, and leaves room at its foot. That is past
        // its end, so where a page stops dead there it stays as it is let go of.
        end = gives && last > top
            ? math.max(last, gone)
            : last,
        left = _Left.of(position, velocity);
    Simulation? throwing;
    if (left?.goal case final goal? when velocity != 0) {
      // The page became longer or shorter on its way there.
      throwing = _Aimed(
        at,
        switch (goal) {
          < 0 => out,
          0 => top,
          _ => math.min(gone, end),
        },
        still: left!.still,
        speed: velocity.abs(),
      );
    } else {
      throwing = list(
        position.copyWith(
          minScrollExtent: out,
          maxScrollExtent: end,
          pixels: at,
        ),
        velocity,
      );
      final inside = at > out && at < gone,
          still = inside && velocity.abs() < _Left.slow,
          ends = still ? at : throwing?.x(60) ?? at;
      final int? goal;
      if (ends > out + .01 && ends < top - .01) {
        goal = (inside && !still ? velocity < 0 : ends < top - whole / 2)
            ? -1
            : 0;
      } else if (ends > top + .01 &&
          ends < gone - .01 &&
          gone <= end &&
          (left != null || at > last)) {
        goal = (inside && !still ? velocity > 0 : ends > top + room / 2)
            ? 1
            : 0;
      } else {
        goal = null;
      }
      left
        ?..goal = goal
        ..still = still;
      if (goal != null) {
        throwing = _Aimed(
          at,
          goal < 0
              ? out
              : goal == 0
              ? top
              : gone,
          still: still,
          speed: velocity.abs(),
        );
      }
    }
    if (throwing == null) return null;
    if (part != null) throwing = _Shared(throwing, part, top);
    return left == null ? throwing : _Followed(throwing, left);
  }
}

/// A large title that goes up with a list, and gives way to the small one once it is gone. Not exported.
abstract interface class LargeTitle {
  /// How far the list goes until it is gone.
  double get goneAt;
}

// Where a finger left a page, or the throw it gave has taken it since. Only from there does a page go on to where it rests: one that the app
// put somewhere, a screen reader or a wheel stays where that is.
class _Left {
  static final _all = Expando<_Left>('left by a finger');

  // Apple's page takes what is slower as a finger that stood still.
  static const slow = 200.0;

  static double roomOf(Element? scrollable) =>
      _markOn(_largeTitles, scrollable)?.last.goneAt ?? 0;

  static void mark(ScrollMetrics position, double at) =>
      (_all[position] ??= _Left())
        ..at = at
        ..goal = null;

  static _Left? of(ScrollMetrics position, double velocity) {
    final left = _all[position];
    return left != null &&
            ((left.at - position.pixels).abs() < .01 ||
                velocity != 0 && velocity == left.speed)
        ? left
        : null;
  }

  double at = 0, speed = 0;

  // The place it was sent to, if any: before the list's top, at it or past it.
  int? goal;
  bool still = false;
}

class _Followed extends Simulation {
  _Followed(this._throw, this._left);

  final Simulation _throw;
  final _Left _left;

  @override
  double x(double time) => _left.at = _throw.x(time);

  @override
  double dx(double time) => _left.speed = _throw.dx(time);

  @override
  bool isDone(double time) => _throw.isDone(time);
}

// The way to where a page rests, as Apple's goes it: let go of by a [still] finger it goes at once and slows all the way, and thrown it slows
// as every throw does, or as much quicker as its [speed] asks for so short a way, to stand at the place itself and not go there in a second move.
class _Aimed extends Simulation {
  _Aimed(double from, this._to, {required bool still, double speed = 0})
    : _side = (from - _to).sign,
      _rate = still ? 14.5 : math.max(2, speed / ((from - _to).abs() + 5)),
      _past = still ? 0 : 5,
      _way = (from - _to).abs() + (still ? 0 : 5);

  final double _to, _side, _rate, _past, _way;

  double _rest(double time) => _way * math.exp(-_rate * time);

  @override
  double x(double time) =>
      isDone(time) ? _to : _to + _side * (_rest(time) - _past);

  @override
  double dx(double time) => isDone(time) ? 0 : -_side * _rate * _rest(time);

  @override
  bool isDone(double time) => _rest(time) - _past < .1;
}

// A throw that brings out or takes in what lies at the list's top, and moves the list beyond.
class _Shared extends Simulation {
  _Shared(this._throw, this._part, this._top);

  final Simulation _throw;
  final ComesOut _part;
  final double _top;

  @override
  double x(double time) {
    final past = _throw.x(time) - _top,
        whole = _part.whole,
        out = (-past).clamp(0.0, whole);
    // A throw ends close to where it goes, not there.
    _part.out = out < .05
        ? 0
        : out > whole - .05
        ? whole
        : out;
    return _top + (past < -whole ? past + whole : math.max(past, 0.0));
  }

  @override
  double dx(double time) => _throw.dx(time);

  @override
  bool isDone(double time) => _throw.isDone(time);
}

// The platform's own scrolling, where that isn't an iPhone's.
class _PullPhysics extends ScrollPhysics implements GoesFurther {
  const _PullPhysics(this._list, {super.parent});

  final Element? _list;

  @override
  _PullPhysics applyTo(ScrollPhysics? ancestor) =>
      _PullPhysics(_list, parent: buildParent(ancestor));

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) =>
      _Pull.of(_list) != null ||
      super.shouldAcceptUserOffset(_longer(_list, position));

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) =>
      super.applyBoundaryConditions(_longer(_list, position), value);

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      _Pull.drag(_list, position, offset, super.applyPhysicsToUserOffset);

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => _Pull.letGo(
    _list,
    position,
    velocity,
    super.createBallisticSimulation,
    gives: false,
  );
}

// The controllers of what scrolls as a page, each with how many parts mark it, and of those large titles ride on, each with the titles.
final _pages = Expando<int>('pages'),
    _largeTitles = Expando<List<LargeTitle>>('large titles');

// The lists a refresh is pulled down over, each by its [Scrollable].
final _refreshed = Expando<bool>('pulled to refresh');

/// Marks [scrollable], a [Scrollable]'s own context, as what a refresh is pulled down over ([on]), or takes such a mark away. Not exported.
void markRefreshed(BuildContext scrollable, bool on) =>
    _refreshed[scrollable] = on ? true : null;

// The controllers of bars that found their lists by themselves, each by its list.
final _standsFor = Expando<ScrollController>('stands for');

/// Says that a bar follows [list] with [found], a controller of its own, or no longer: what is marked on [found] then holds for the list. Not
/// exported.
void standsForList(ScrollPosition list, ScrollController? found) {
  for (ScrollPhysics? p = list.physics; p != null; p = p.parent) {
    final own = switch (p) {
      GlassBouncingScrollPhysics() => p._list,
      _PullPhysics() => p._list,
      _ => null,
    };
    if (own != null) {
      _standsFor[own] = found;
      return;
    }
  }
}

// What [marks] has for [scrollable], by the controller it has now.
T? _markOn<T extends Object>(Expando<T> marks, Element? scrollable) {
  if (scrollable == null || !scrollable.mounted) return null;
  final own = (scrollable.widget as Scrollable).controller,
      found = _standsFor[scrollable];
  return (own == null ? null : marks[own]) ??
      (found == null ? null : marks[found]);
}

void _count(Expando<int> marks, ScrollController controller, bool on) {
  final n = (marks[controller] ?? 0) + (on ? 1 : -1);
  marks[controller] = n > 0 ? n : null;
}

/// Marks [controller] as what scrolls as a page ([on]), which gives under a finger also where all of it is in sight, or takes such a mark away.
/// Not exported.
void markPage(ScrollController controller, bool on) =>
    _count(_pages, controller, on);

/// Marks [controller] as what scrolls under [title] ([on]), or takes such a mark away, for the give of its list and where it rests. Not exported.
void markLargeTitle(ScrollController controller, LargeTitle title, bool on) {
  final others = [
    for (final it in _largeTitles[controller] ?? const <LargeTitle>[])
      if (it != title) it,
  ];
  _largeTitles[controller] = on
      ? [...others, title]
      : others.isEmpty
      ? null
      : others;
}

/// A page that comes in from the trailing side over the one before, which moves back by .3 of the way and darkens a little; going back
/// does the reverse, and a finger can take it back: from the leading edge over whatever lies there, and from anywhere on the page where nothing
/// under the finger wants to go that way. As Apple's push and back swipe measure: the page comes on a critically damped spring of 21.7 a
/// second; under a finger it follows one to one, and when the finger lets go it finishes from 200 points on (half of a phone) or when thrown
/// (750 points a second, or 550 by two fingers on an iPad's trackpad), else it goes back, on a spring of 23 a second at .88 of critical damping
/// that carries the finger's speed. The page beneath dims by .1 of the way and a soft shadow lies along the new page's edge. On its way the
/// page has the screen's round corners where Flutter knows them, as on Android 12 and later. On an iPhone it doesn't: there the app gives them
/// with [MediaQueryData.applyDisplayCornerRadii], and the README has the few lines that ask iOS for the radius. With Reduce Motion it
/// comes and goes the same way, as an iPhone's does, and the buttons of the bars only fade; without animations it is there at once.
///
/// With [from] it grows out of a card or a button on the page before it instead, and goes back into it.
class GlassPageRoute<T> extends PageRoute<T> {
  /// A page of [builder].
  GlassPageRoute({
    required this.builder,
    this.from,
    this.pageColor,
    super.settings,
    this.maintainState = true,
    super.fullscreenDialog,
    super.requestFocus,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  /// The key of what on the page before it this one grows out of and goes back into, as iOS's zoom does: a [GlassButton], a
  /// [GlassButtonGroup], a [GlassSource] round a card, a picture or a row, or a [GlassTabBar.accessory]. A finger can take the page back
  /// from anywhere then, down or to the side, and it gets smaller under the finger.
  ///
  /// It goes back to where that is by then, also when the page has scrolled or the screen was turned. Where nothing with that key is in
  /// sight, under Reduce Motion and with a Mac's sizes, the page comes and goes as without it.
  ///
  /// ```dart
  /// GlassSource(
  ///   key: ValueKey(photo.id),
  ///   shape: const GlassShape.rounded(20),
  ///   child: PhotoCard(photo, onTap: () => Navigator.push(context, GlassPageRoute(from: ValueKey(photo.id), builder: (_) => PhotoPage(photo)))),
  /// )
  /// ```
  final Key? from;

  /// The colour under this page, such as the grey of grouped lists; the app's, [GlassHost.pageColor], when null. The parts on the page take it
  /// into account as they do the app's, and one that isn't opaque lays nothing. It stays as given while the page is there; a `GlassPage`'s
  /// follows what the app gives it.
  final Color? pageColor;

  @override
  final bool maintainState;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // The spring is still by .04 pt of a 440-point page after this. Without animations the page is there at once.
  @override
  Duration get transitionDuration => switch (navigator?.context) {
    final context? when Moves.of(context) == Moves.none => Duration.zero,
    _ => const Duration(milliseconds: 550),
  };

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    // A tap on the status bar takes the page's list to its top; one with a controller of its own is its bar's.
    child: RawStatusBarScrollToTop(
      child: PageGround(
        own: pageColor,
        child: _bars.wrap(
          ScreenHolder(child: Staged.of(Builder(builder: builder))),
        ),
      ),
    ),
  );

  // Its bars' buttons, which stay in their places over both pages as another page comes in or this one goes. A dialog comes and goes with
  // its own.
  late final BarPage _bars = BarPage(
    () => navigator,
    before: () => switch (_under) {
      final GlassPageRoute<dynamic> under => under._bars,
      _ => null,
    },
    comeBack: _comeBack,
  );
  Route<dynamic>? _under;

  // Goes back to this page past all that lie over it, as Back's menu asks: the one on top goes, those between go unseen with it. A page that
  // doesn't let go (PopScope) is the last that one comes to, and is asked as Back asks it.
  void _comeBack() {
    final nav = navigator;
    Route<dynamic>? top;
    nav?.popUntil((route) {
      top = route;
      return true;
    });
    final over = <GlassPageRoute<dynamic>>[];
    for (var route = top; route != this; route = over.last._under) {
      if (route is! GlassPageRoute) return;
      over.add(route);
    }
    final going = [
      ...over.takeWhile(
        (page) => page.popDisposition != RoutePopDisposition.doNotPop,
      ),
    ];
    for (final page in going.skip(1)) {
      page._passed = true;
    }
    if (going.length > 1) going.first._far = true;
    for (final page in going) {
      while (page.isCurrent) {
        nav!.pop();
      }
    }
    if (going.length < over.length) unawaited(nav!.maybePop());
  }

  // Whether it goes unseen, with one over it that goes further back; and whether it is that one, which doesn't go back into what it came out of.
  bool _passed = false, _far = false;

  @override
  void didChangePrevious(Route<dynamic>? previousRoute) {
    _under = previousRoute;
    super.didChangePrevious(previousRoute);
    if (!_comes) return;
    _comes = false;
    _zoom.open();
  }

  // Whether it has been pushed and doesn't know yet what lies under it.
  bool _comes = false;

  // How it comes out of [from] and goes back.
  PageZoom? _zoomMade;
  PageZoom get _zoom => _zoomMade ??= PageZoom(
    navigator!,
    _found,
    () => (navigator!.context.findRenderObject()! as RenderBox).size,
  );

  bool _zooms() => from != null && _zoom.zooms;

  // What fills the page beneath, seen round it as it is drawn back.
  Color? _ground;

  // It is looked for where it lies on its page, which may be drawn back.
  (Source, Rect)? _found() {
    final from = this.from, nav = navigator, under = _under;
    if (from == null || nav == null || !nav.mounted || _far) return null;
    if (Moves.of(nav.context) != Moves.all || macSizesAt(nav.context)) {
      return null;
    }
    final page = under is ModalRoute<dynamic> ? under.subtreeContext : null,
        whole = page?.findRenderObject();
    if (page == null || whole == null) return null;
    _ground = fillOf(page);
    final source = sourceIn(from, page, whole);
    return source == null ? null : (source, placeIn(source.box, whole));
  }

  // Told what lies under it only after it is asked how it comes, it goes either way by the clock of the one it takes.
  @override
  Simulation? createSimulation({required bool forward}) {
    if (from == null || _passed) {
      return super.createSimulation(forward: forward);
    }
    if (!forward && !_zoom.close()) return null;
    return _PageWay(_zoom, controller!.value, forward: forward);
  }

  BarFlight get _flight => BarFlight.of(navigator!);

  // Whether the pages slide, and the buttons with their glass go from one's to the other's meanwhile.
  bool get _flies =>
      !fullscreenDialog && Moves.of(navigator!.context) != Moves.none;

  // Whether this page is on its way in or out; asked also once the route is gone.
  bool Function() _slides() {
    final way = controller!;
    return () => way.isAnimating;
  }

  @override
  void didAdd() {
    super.didAdd();
    // An app opened at an address starts with the pages under its page as well, and hears of the lowest last.
    if (isCurrent) _flight.stand(_bars);
  }

  @override
  TickerFuture didPush() {
    _flies
        ? _flight.turn(_bars, zooms: _zooms, slides: _slides())
        : _flight.stand(_bars);
    _comes = from != null;
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    if (!super.didPop(result)) return false;
    if (_under case final GlassPageRoute<dynamic> under) {
      _flies
          ? _flight.turn(
              under._bars,
              back: true,
              zooms: _zooms,
              slides: _slides(),
            )
          : _flight.stand(under._bars);
    } else {
      _flight.stand(null);
    }
    return true;
  }

  static const _curve = CriticalSpring(21.7 * .55);
  static final _release = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 23 * 23,
    ratio: .88,
  );

  // How far a thrown page has run past its end, below nothing, while it settles: the page beneath runs past its place by as much and comes
  // back (a flick: 7.3 points). The controller itself stops at nothing, so a plain push and pop are as they were.
  double _past = 0;

  @override
  Animation<double> createAnimation() => _Past(super.createAnimation(), this);

  // A finger can take it back: it is on top, not the first, not a dialog, and neither a PopScope nor something of its own that a back would
  // close first holds it. Asked as the finger comes down, since a PopScope changes without the route hearing of it.
  bool get _canSwipe =>
      isCurrent &&
      !isFirst &&
      !fullscreenDialog &&
      !willHandlePopInternally &&
      popDisposition != RoutePopDisposition.doNotPop;

  // Where the finger came down; whether it has the page; whether it, or the spring after it, moves the page.
  Offset _down = Offset.zero;
  bool _held = false, _moving = false;

  // Whether it is two fingers on a trackpad that have it.
  bool _pad = false;

  // Whether what the finger has is a page that grew out of something and gets smaller under it; and where the finger is.
  bool _shrinks = false;
  Offset _finger = Offset.zero;

  // With nothing else after the finger the drag is won as it comes down, by a tap or a scroll too, so the page is taken once it goes back.
  // [late] is what the finger goes before the page follows it.
  void _dragUpdate(
    DragUpdateDetails drag,
    double side,
    double width, {
    double late = 0,
  }) {
    _pad = drag.kind == PointerDeviceKind.trackpad;
    var by = drag.primaryDelta! * side;
    if (!_held) {
      final gone = drag.globalPosition - _down;
      by = gone.dx * side;
      if (by < math.max(4, late) || by < gone.dy.abs()) return;
      by -= late;
      _take();
    }
    if (_shrinks) {
      return _zoom.pullAside(_down, drag.globalPosition - _down, side);
    }
    controller!.value -= by / width;
  }

  // One that pulls a page down that grew out of something.
  void _pullUpdate(DragUpdateDetails drag) {
    final gone = drag.globalPosition - _down;
    if (!_held) {
      if (gone.dy < 4 || gone.dy < gone.dx.abs()) return;
      _take();
    }
    if (_shrinks) _zoom.pullDown(_down, gone);
  }

  void _take() {
    _held = true;
    _shrinks = from != null && _zoom.take();
    if (_moving) return;
    _moving = true;
    final c = controller!;
    if (_shrinks) {
      // The page beneath is there again, drawn back as it was.
      if (c.isCompleted) c.value = 1 - 1e-5;
      navigator!.didStartUserGesture();
      if (_under case final GlassPageRoute<dynamic> under when _flies) {
        _flight.hold(under._bars, () => _zoom.smaller, zooms: true);
      }
      return;
    }
    // Caught on its way in, it stays where it shows.
    if (c.isAnimating) {
      c.value = _curve.transform(c.value);
    }
    navigator!.didStartUserGesture();
    if (_under case final GlassPageRoute<dynamic> under when _flies) {
      _flight.hold(under._bars, () => 1 - (controller?.value ?? 1));
    }
  }

  @override
  void dispose() {
    final nav = navigator;
    if (nav != null) {
      final under = _under;
      BarFlight.of(nav)
          .left(_bars, under is GlassPageRoute<dynamic> ? under._bars : null);
    }
    if (_moving && nav != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (nav.mounted && nav.userGestureInProgress) nav.didStopUserGesture();
      });
    }
    _zoomMade?.dispose();
    super.dispose();
  }

  void _dragEnd(double speed, double width, {required bool lost}) {
    if (!_held) return;
    final c = controller!;
    // Far enough, or thrown, it goes; else it comes back. On an iPhone 402 wide, Apple's page came back from 188 points, went or came back
    // from 208 and went from 248 on; on an iPad 834 wide it came back from 137 and went from 191 on. So 200 points, half of a phone. Pulled
    // by 100 points, on both it came back at 400 to 700 points a second and went at 850 and 1,000.
    // Two fingers on an iPad's trackpad throw it sooner: by 60 to 90 points it came back at 450 and went at 650 and more.
    final thrown = _pad && !macSizesAt(navigator!.context) ? 550 : 750,
        far = (1 - c.value) * width > math.min(width / 2, 200),
        go = !lost && (speed > thrown || (speed > -300 && far)),
        sim = SpringSimulation(_release, c.value, go ? 0 : 1, -speed / width);
    _letGo(go: go);
    if (go) {
      navigator!.pop();
      final whole =
          subtreeContext != null && Moves.of(subtreeContext!) == Moves.all;
      c.animateBackWith(whole ? _Below(sim, (x) => _past = x) : sim);
    } else {
      c.animateWith(sim);
    }
  }

  // The finger is off it, and it will [go] or stay.
  void _letGo({required bool go}) {
    _held = false;
    final c = controller!, nav = navigator!;
    void done(AnimationStatus status) {
      if (status.isAnimating || _held) return;
      c.removeStatusListener(done);
      if (!_moving) return;
      _moving = false;
      nav.didStopUserGesture();
      if (!go) _flight.free();
    }

    c.addStatusListener(done);
  }

  // The same for a page that got smaller, let go of at [speed]. It goes back into its card, or stays.
  void _shrunkEnd(Offset speed, {required bool go}) {
    if (!_held) return;
    _letGo(go: go);
    _zoom.leave(speed);
    if (go) return navigator!.pop();
    final c = controller!;
    c.animateWith(_PageWay(_zoom, c.value, forward: true));
  }

  // From how many points on Apple's page goes, on any screen, and how far ahead of the finger, in seconds, that is told: where the finger
  // would be by then.
  static const _aside = 185.0, _asideAhead = .05;
  static const _downwards = 145.0, _downwardsAhead = .1;

  // Whether it goes, pulled down [way] points and let go of at [speed].
  static bool _goesDown(double way, double speed) =>
      way + speed * _downwardsAhead > _downwards;

  // A finger that is [lost], as where a browser takes it for its own way back, leaves the page where it was.
  void _asideEnd(
    DragEndDetails drag,
    double side,
    double width, {
    required bool lost,
  }) {
    final speed = drag.velocity.pixelsPerSecond;
    if (!_shrinks) return _dragEnd(speed.dx * side, width, lost: lost);
    final way = _finger.dx - _down.dx + speed.dx * _asideAhead;
    _shrunkEnd(speed, go: !lost && way * side > _aside);
  }

  void _pullEnd(Offset speed, {required bool lost}) => _shrunkEnd(
    speed,
    go: !lost && _goesDown(_finger.dy - _down.dy, speed.dy),
  );

  // The page that lies over this one, or lay over it and is leaving.
  Route<dynamic>? _over;

  @override
  void didChangeNext(Route<dynamic>? nextRoute) {
    _over = nextRoute;
    if (nextRoute is PageRoute && nextRoute is! GlassPageRoute) {
      _flight.stand(null);
    }
    super.didChangeNext(nextRoute);
  }

  @override
  void didPopNext(Route<dynamic> nextRoute) {
    _over = nextRoute;
    if (nextRoute is PageRoute && nextRoute is! GlassPageRoute) {
      _flight.stand(_bars);
    }
    super.didPopNext(nextRoute);
  }

  // Whether a finger, or the spring it lets go into, moves [route]. Each page has a finger of its own: one that takes a page leaves the one
  // still going out over it on its way.
  bool _byHand(Route<dynamic>? route) => switch (route) {
    GlassPageRoute<dynamic>() => route._moving,
    _ => navigator?.userGestureInProgress ?? false,
  };

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _swipeable(
    _PageMoves(
      animation: animation,
      secondary: secondaryAnimation,
      byHand: _moving,
      overByHand: _byHand(_over),
      zoom: from == null ? null : _zoom,
      over: _overZooms,
      passed: () => _passed,
      child: from == null ? child : _handsOver(context, child),
    ),
    Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0,
  );

  // Where the page over this one grew out of it, what shows round this one as it is drawn back.
  ({Color? ground})? _overZooms() => switch (_over) {
    GlassPageRoute<dynamic>(:final _zoomMade?, :final _ground)
        when _zoomMade.zooms =>
      (ground: _ground),
    _ => null,
  };

  // Lists on a page that a finger can pull down hand the finger over at their top.
  late final _hand = _PageHand(this);
  Widget _handsOver(BuildContext context, Widget page) => ScrollConfiguration(
    behavior: HandOver(ScrollConfiguration.of(context), _hand),
    child: NotificationListener<ScrollStartNotification>(
      onNotification: (n) {
        if (n.dragDetails != null && n.metrics.axis == Axis.vertical) {
          _hand.fromTop = n.metrics.pixels <= n.metrics.minScrollExtent + .5;
        }
        return false;
      },
      child: page,
    ),
  );

  // From anywhere on it, where it grew out of something.
  bool get _canShrink => _canSwipe && _zoom.zooms;

  Widget _anywhere(Widget page, double side) => Builder(
    builder: (context) {
      final width = MediaQuery.sizeOf(context).width,
          devices = ScrollConfiguration.of(context).dragDevices,
          settings = MediaQuery.maybeGestureSettingsOf(context);
      return Listener(
        // Where the page is empty too.
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          if (!_held && !_hand.active) _finger = _down = e.position;
        },
        onPointerMove: (e) => _finger = e.position,
        // Two fingers on a trackpad.
        onPointerPanZoomStart: (e) {
          if (!_held && !_hand.active) _finger = _down = e.position;
        },
        onPointerPanZoomUpdate: (e) => _finger = e.position + e.pan,
        child: RawGestureDetector(
          behavior: HitTestBehavior.translucent,
          gestures: {
            _BackSwipe: GestureRecognizerFactoryWithHandlers<_BackSwipe>(
              () => _BackSwipe(
                () => _canShrink,
                supportedDevices: devices,
                debugOwner: this,
              ),
              (drag) => drag
                ..dragStartBehavior = DragStartBehavior.down
                ..gestureSettings = settings
                ..onUpdate = ((d) => _dragUpdate(d, side, width))
                ..onEnd = ((d) => _asideEnd(d, side, width, lost: drag.lost)),
            ),
            _PullDown: GestureRecognizerFactoryWithHandlers<_PullDown>(
              () => _PullDown(
                () => _canShrink,
                supportedDevices: devices,
                debugOwner: this,
              ),
              (drag) => drag
                ..dragStartBehavior = DragStartBehavior.down
                ..gestureSettings = settings
                ..onUpdate = _pullUpdate
                ..onEnd = ((d) =>
                    _pullEnd(d.velocity.pixelsPerSecond, lost: drag.lost)),
            ),
          },
          child: page,
        ),
      );
    },
  );

  // A pushed page goes back under a finger from anywhere on it too, where nothing under the finger wants to go that way (iOS 26 on). It lies 12
  // points behind the finger then, which is how far that goes before the page sets off.
  Widget _pulledBack(Widget page, double side) => Builder(
    builder: (context) {
      final width = MediaQuery.sizeOf(context).width;
      return Listener(
        // Where the page is empty too.
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          if (!_held) _finger = _down = e.position;
        },
        // Two fingers on a trackpad.
        onPointerPanZoomStart: (e) {
          if (!_held) _finger = _down = e.position;
        },
        child: RawGestureDetector(
          behavior: HitTestBehavior.translucent,
          gestures: {
            _BackSwipe: GestureRecognizerFactoryWithHandlers<_BackSwipe>(
              () => _BackSwipe(
                // One that grew out of something gets smaller instead.
                () => _canSwipe && !_zoom.zooms,
                supportedDevices: ScrollConfiguration.of(context).dragDevices,
                debugOwner: this,
              ),
              (drag) => drag
                ..side = side
                ..dragStartBehavior = DragStartBehavior.down
                ..maxFlingVelocity = 10000
                ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
                ..onUpdate = ((d) {
                  _finger = d.globalPosition;
                  _dragUpdate(d, side, width, late: 12);
                })
                ..onEnd = ((d) => _asideEnd(d, side, width, lost: drag.lost)),
            ),
          },
          child: page,
        ),
      );
    },
  );

  // The leading edge, 20 points wide, takes a finger that goes back, over whatever lies there.
  Widget _swipeable(Widget page, double side) {
    if (from != null) page = _anywhere(page, side);
    if (fullscreenDialog) return page;
    page = _pulledBack(page, side);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        page,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: 20,
          child: LayoutBuilder(
            builder: (context, room) {
              final width = MediaQuery.sizeOf(context).width,
                  devices = ScrollConfiguration.of(context).dragDevices;
              return RawGestureDetector(
                behavior: HitTestBehavior.translucent,
                gestures: {
                  _BackSwipe: GestureRecognizerFactoryWithHandlers<_BackSwipe>(
                    () => _BackSwipe(
                      () => _canSwipe,
                      // What drags a list here: not a mouse, unless the app says so.
                      supportedDevices: devices,
                      debugOwner: this,
                    ),
                    (drag) => drag
                      // From where the finger came down, as iOS's edge does: the slop counts.
                      ..dragStartBehavior = DragStartBehavior.down
                      // Apple's thrown page leaves at about 9,300 points a second, past Flutter's usual cap of 8,000.
                      ..maxFlingVelocity = 10000
                      ..gestureSettings = MediaQuery.maybeGestureSettingsOf(
                        context,
                      )
                      ..onStart = ((d) => _finger = _down = d.globalPosition)
                      ..onUpdate = ((d) {
                        _finger = d.globalPosition;
                        _dragUpdate(d, side, width);
                      })
                      ..onEnd = ((d) =>
                          _asideEnd(d, side, width, lost: drag.lost)),
                  ),
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// A page as it comes in over the one before, and as another comes in over it. It holds its curves for as long as the page is there: a page
// turned round on its way goes back along the curve it came on, from where it shows.
class _PageMoves extends StatefulWidget {
  const _PageMoves({
    required this.animation,
    required this.secondary,
    required this.byHand,
    required this.overByHand,
    required this.zoom,
    required this.over,
    required this.passed,
    required this.child,
  });

  // How far this page is in, and the one over it.
  final Animation<double> animation, secondary;

  // Whether a finger, or the spring it lets go into, moves this page, and the one over it. It then goes where the value says, straight.
  final bool byHand, overByHand;

  // How this page grows out of something, if it can; and whether the one over it did, with what shows round this one as it is drawn back.
  final PageZoom? zoom;
  final ({Color? ground})? Function() over;

  // Whether it isn't seen as it goes.
  final bool Function() passed;
  final Widget child;

  @override
  State<_PageMoves> createState() => _PageMovesState();
}

class _PageMovesState extends State<_PageMoves> {
  late CurvedAnimation _in, _over;

  static CurvedAnimation _curved(Animation<double> way) => CurvedAnimation(
    parent: way,
    curve: GlassPageRoute._curve,
    reverseCurve: GlassPageRoute._curve.flipped,
  );

  @override
  void initState() {
    super.initState();
    _in = _curved(widget.animation);
    _over = _curved(widget.secondary);
  }

  @override
  void didUpdateWidget(_PageMoves old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _in.dispose();
      _in = _curved(widget.animation);
    }
    if (old.secondary != widget.secondary) {
      _over.dispose();
      _over = _curved(widget.secondary);
    }
  }

  @override
  void dispose() {
    _in.dispose();
    _over.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0,
        desk = macSizesAt(context),
            // How far the page beneath goes, of its width.
            beneath =
            .3,
        zoom = widget.zoom,
        // Out of a card it doesn't come from the side, and the page under one that does isn't pushed there.
        into = _Unless(
          _Unless(
            widget.byHand ? widget.animation : _in,
            () => zoom?.zooms ?? false,
            1,
          ),
          widget.passed,
          0,
        ),
        back = _Unless(
          widget.overByHand ? widget.secondary : _over,
          () => widget.over() != null || widget.passed(),
          0,
        );
    final page = SlideTransition(
      position: Tween(begin: Offset(side, 0), end: Offset.zero).animate(into),
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          // A soft shadow on the page beneath, along this one's leading edge: .022 at the edge, none 18 points away.
          PositionedDirectional(
            start: -18,
            top: 0,
            bottom: 0,
            width: 18,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: GlassLinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      const Color(0x00000000),
                      const Color(0xFF000000).withValues(alpha: .022),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: widget.animation,
            // Apple's: over another it has the screen's round corners from the first picture of its way to the last.
            builder: (context, child) {
              final corners =
                  widget.animation.isCompleted || (zoom?.zooms ?? false)
                  ? null
                  : MediaQuery.displayCornerRadiiOf(context);
              return RoundClip(
                clipper: _ScreenCorners(corners, MediaQuery.sizeOf(context)),
                clipBehavior: corners == null ? Clip.none : Clip.antiAlias,
                child: child,
              );
            },
            child: SlideTransition(
              position: Tween(
                begin: Offset.zero,
                end: Offset(-side * beneath, 0),
              ).animate(back),
              child: AnimatedBuilder(
                animation: back,
                // The page beneath darkens a little as the new one covers it. Under one that grows out of it, it is drawn back as well.
                builder: (context, child) {
                  final over = widget.over(),
                      share = math.max(
                        over == null ? back.value : widget.secondary.value,
                        0.0,
                      );
                  if (share <= 0) return child!;
                  return Stack(
                    fit: StackFit.passthrough,
                    children: [
                      if (over?.ground case final ground?)
                        Positioned.fill(child: ColoredBox(color: ground)),
                      // By 17.5 points on each side, on every width.
                      DrawnBack(
                        by: over?.ground == null ? 0 : 17.5 * share,
                        page: child!,
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ColoredBox(
                            color: const Color(0xFF000000).withValues(
                              alpha: (over == null ? .1 : .155) * share,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                child: MovingPage(
                  returning: () =>
                      desk &&
                      into.isCompleted &&
                      back.status == AnimationStatus.reverse,
                  away: (size) {
                    final way = side * (1 - into.value - beneath * back.value);
                    return way == 0 ? null : Offset(way * size.width, 0);
                  },
                  child: widget.child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return zoom == null ? page : ZoomedPage(zoom: zoom, child: page);
  }
}

/// The page that comes over the one [context] is on, from a tap on: a row that has opened it is grey by it.
class PageOver {
  /// Watches for one. [_moved] is called as it sets off, whenever it moves and as it is gone.
  PageOver(BuildContext context, this._moved) {
    // A page may come over this one's own navigator too, as one that covers the tabs does.
    for (BuildContext? at = context; at != null;) {
      final route = ModalRoute.of(at), way = route?.secondaryAnimation;
      if (way == null) break;
      _ways.add((
        route: route!,
        seen: _PageMovesState._curved(way)
          ..addListener(_moved)
          ..addStatusListener(_told),
      ));
      at = route.navigator?.context;
    }
  }

  final VoidCallback _moved;
  void _told(AnimationStatus _) => _moved();
  final _ways = <({ModalRoute<dynamic> route, CurvedAnimation seen})>[];

  ({ModalRoute<dynamic> route, CurvedAnimation seen})? get _now => _ways
      .where((w) => w.route.secondaryAnimation!.status != .dismissed)
      .firstOrNull;

  /// Whether one is on its way or there.
  bool get comes => _now != null;

  /// Whether it grew out of something on this page, and doesn't come from the side.
  bool get zooms => switch (_now?.route) {
    final GlassPageRoute<dynamic> route => route._overZooms() != null,
    _ => false,
  };

  /// How much of its way it has gone, from 0 to 1, as it is seen.
  double get there {
    final now = _now;
    if (now == null) return 0;
    final way = switch (now.route) {
      GlassPageRoute<dynamic>(:final _byHand, :final _over)
          when !_byHand(_over) =>
        now.seen,
      _ => now.route.secondaryAnimation!,
    };
    return way.value.clamp(0.0, 1.0);
  }

  /// Watches no longer.
  void dispose() {
    for (final (route: _, :seen) in _ways) {
      seen
        ..removeListener(_moved)
        ..removeStatusListener(_told)
        ..dispose();
    }
  }
}

// [parent], but [then] while [when] says so.
class _Unless extends Animation<double> with AnimationWithParentMixin<double> {
  _Unless(this.parent, this.when, this.then);

  @override
  final Animation<double> parent;
  final ValueGetter<bool> when;
  final double then;

  @override
  double get value => when() ? then : parent.value;
}

// How a page that may grow out of something comes and goes, as the page beneath sees it: that is drawn back and comes forward on a spring of
// its own, and the way is over once the page is still. From the side it is a plain clock, as without it.
class _PageWay extends Simulation {
  _PageWay(this._zoom, this._from, {required this.forward});

  final PageZoom _zoom;
  final double _from;
  final bool forward;

  static const _rate = 22.0, _time = .55;

  double get _to => forward ? 1 : 0;

  @override
  double x(double time) {
    if (isDone(time)) return _to;
    final left = _zoom.zooms
        ? (1 + _rate * time) * math.exp(-_rate * time)
        : 1 - time / _time;
    return _to + (_from - _to) * left;
  }

  @override
  double dx(double time) => (x(time + 1e-3) - x(time)) / 1e-3;

  @override
  bool isDone(double time) =>
      _zoom.zooms ? time > 0 && _zoom.still : time >= _time;
}

// The page's side of a list on it: while the list's finger pulls it down.
class _PageHand extends ListHand {
  _PageHand(this._route);

  final GlassPageRoute<dynamic> _route;
  double _way = 0;

  @override
  double get down => active ? _way : 0;

  @override
  bool get free => active || _route._canShrink;

  @override
  bool get onSheet => false;

  @override
  void take() {
    _way = 0;
    _route._take();
  }

  @override
  void pull(double way) {
    _way += way;
    if (_route._shrinks) {
      _route._zoom.pullDown(
        _route._down,
        Offset(_route._finger.dx - _route._down.dx, _way),
      );
    }
  }

  @override
  void letGo(double speed) => _route._shrunkEnd(
    Offset(0, speed),
    go: GlassPageRoute._goesDown(_way, speed),
  );
}

// The corners of a page that fills the screen: [radii], where the phone tells them.
class _ScreenCorners extends CustomClipper<RRect> {
  const _ScreenCorners(this.radii, this.screen);

  final BorderRadius? radii;
  final Size screen;

  @override
  RRect getClip(Size size) =>
      (size == screen ? radii ?? BorderRadius.zero : BorderRadius.zero).toRRect(
        Offset.zero & size,
      );

  @override
  bool shouldReclip(_ScreenCorners old) =>
      old.radii != radii || old.screen != screen;
}

// Knows a finger that was taken away from one that was lifted.
mixin _Losable on OneSequenceGestureRecognizer {
  bool lost = false;

  @override
  void handleEvent(PointerEvent event) {
    lost = event is PointerCancelEvent;
    super.handleEvent(event);
  }
}

// A drag that starts only where the page may go.
class _BackSwipe extends HorizontalDragGestureRecognizer with _Losable {
  _BackSwipe(this._allowed, {super.supportedDevices, super.debugOwner});

  final ValueGetter<bool> _allowed;

  /// The way back, 1 to the right and -1 to the left, where a finger that goes the other way is for something else; either when null.
  double? side;

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      globalDistanceMoved * (side ?? globalDistanceMoved.sign) > 0 &&
      super.hasSufficientGlobalDistanceToAccept(
        pointerDeviceKind,
        deviceTouchSlop,
      );

  @override
  bool isPointerAllowed(PointerEvent event) =>
      _allowed() &&
      event.pointer != keptFinger &&
      super.isPointerAllowed(event);
}

class _PullDown extends VerticalDragGestureRecognizer with _Losable {
  _PullDown(this._allowed, {super.supportedDevices, super.debugOwner});

  final ValueGetter<bool> _allowed;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      _allowed() && super.isPointerAllowed(event);
}

// A route's value as its controller has it, and below nothing by as far as a thrown page has run past its end.
class _Past extends Animation<double> with AnimationWithParentMixin<double> {
  _Past(this.parent, this._route);

  @override
  final Animation<double> parent;
  final GlassPageRoute<dynamic> _route;

  @override
  double get value => parent.value + _route._past;
}

// A spring that tells where it is below nothing, which a controller clamps away, and nothing once it is still.
class _Below extends Simulation {
  _Below(this._spring, this._seen);

  final Simulation _spring;
  final ValueSetter<double> _seen;

  @override
  double x(double time) {
    final x = _spring.x(time);
    _seen(math.min(x, 0));
    return x;
  }

  @override
  double dx(double time) => _spring.dx(time);

  @override
  bool isDone(double time) {
    final done = _spring.isDone(time);
    if (done) _seen(0);
    return done;
  }
}
