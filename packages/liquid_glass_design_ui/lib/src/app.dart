import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'dim.dart';
import 'glass.dart';
import 'programs.dart';
import 'run.dart';
import 'scroll_owner.dart';
import 'sizes.dart';
import 'style.dart' show GlassStyle;
import 'toast.dart';
import 'tones.dart' show GlassAccent;
import 'type.dart';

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
    this.accent,
    this.style,
    this.color,
    this.textStyle,
    this.toasts = true,
    this.tapTargets = glassTapTargets,
    this.glassWithoutWasm = false,
  });

  /// What stands on it, usually the app's navigator.
  final Widget child;

  /// Light or dark; the platform's when null, whatever the app's own theme says. In a `MaterialApp`'s `builder` give
  /// `Theme.of(context).brightness` to follow that.
  final Brightness? brightness;

  /// The accent of the parts given no colour of their own, and of the keyboard's ring; [GlassAccent.blue] when null.
  final GlassAccent? accent;

  /// How all glass looks and moves; [GlassStyle.standard] when null.
  final GlassStyle? style;

  /// The page's own colour, where nothing else lies; white in light mode and black in dark mode when null.
  final Color? color;

  /// The words' style, over 17 points, or a Mac's 13 ([GlassSizes]), in the ink of the brightness.
  ///
  /// Without a font of its own, the words on an iPhone, an iPad or a Mac are in the system's, spaced for their size as Apple spaces it; give a
  /// [TextStyle.letterSpacing] to space them otherwise.
  final TextStyle? textStyle;

  /// Whether it holds a [GlassToaster] at the bottom of the page.
  final bool toasts;

  /// The least a tap or a click reaches on the parts under it, for a finger and for a pointer.
  final RawTapTargets tapTargets;

  /// Whether glass is drawn in a web build without WebAssembly too, where a page with it comes to a few frames a second. It holds for the
  /// whole app and is read once, when the host is first built.
  final bool glassWithoutWasm;

  @override
  State<GlassHost> createState() => _GlassHostState();
}

class _GlassHostState extends State<GlassHost> {
  // What is presented over the app greys the tint under it.
  final _dim = TintDim();

  @override
  void dispose() {
    _dim.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    GlassPrograms.awaited = true;
    GlassPrograms.load(anyway: widget.glassWithoutWasm);
  }

  @override
  Widget build(BuildContext context) {
    final asked = widget.brightness,
        dark =
            (asked ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    final ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
        desk = GlassSizes.isDesktopOf(context);
    final ground =
        widget.color ??
        (dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF));
    // The host's own scrolling (Material's, Cupertino's) gives way to glass's.
    Widget child = ScrollConfiguration(
      behavior: const GlassScrollBehavior(),
      child: widget.child,
    );
    // On a screen of its own in an app without glass, menus and popovers would open in the Navigator's overlay, off this page.
    if (Overlay.maybeOf(context) != null) child = Overlay.wrap(child: child);
    child = ScrollOwner(child: child);
    Widget page = GlassScope(
      accent: widget.accent,
      style: widget.style,
      child: CustomPaint(
        painter: _Ground(ground, MediaQuery.devicePixelRatioOf(context)),
        // What repaints above the routes alone, such as the overlay putting in or taking out entries that draw nothing, then leaves the
        // ground's own picture as it was, so the glass on the page isn't captured again.
        child: RepaintBoundary(
          child: DefaultTextStyle(
            style: SystemTextStyle(
              fontFamily: SystemTextStyle.nameFor(
                Directionality.maybeOf(context) ?? TextDirection.ltr,
              ),
              fontSize: Sizes.of(context).body,
              color: ink,
              decoration: TextDecoration.none,
            ).merge(widget.textStyle),
            child: IconTheme(
              data: IconThemeData(color: ink, size: desk ? 17 : 22),
              child: widget.toasts
                  ? GlassToaster(brightness: asked, child: child)
                  : child,
            ),
          ),
        ),
      ),
    );
    if (asked != null) {
      page = MediaQuery(
        data: MediaQuery.of(context).copyWith(platformBrightness: asked),
        child: page,
      );
    }
    // Android's status and navigation bars take their icons' brightness from the app, so they are told the page's to stay legible on it;
    // iOS chooses its own from what lies under the bar, and is left to.
    final icons = dark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0x00000000),
        statusBarIconBrightness: icons,
        systemNavigationBarColor: ground,
        systemNavigationBarIconBrightness: icons,
      ),
      child: TintDimScope(
        notifier: _dim,
        child: RawTapTargetScope(targets: widget.tapTargets, child: page),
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
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    if (GlassPrograms.trial.value case final draw?) {
      draw(canvas..scale(1 / dpr));
    }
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
class GlassApp extends StatefulWidget {
  /// An app of [home] or [routes].
  const GlassApp({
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
    this.brightness,
    this.accent,
    this.style,
    this.color,
    this.textStyle,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.glassWithoutWasm = false,
  }) : routerConfig = null;

  /// An app of a router.
  const GlassApp.router({
    super.key,
    required RouterConfig<Object> this.routerConfig,
    this.builder,
    this.title = '',
    this.brightness,
    this.accent,
    this.style,
    this.color,
    this.textStyle,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.glassWithoutWasm = false,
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

  /// The router, for [GlassApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Wraps every page, on the glass's ground.
  final TransitionBuilder? builder;

  /// The app's name for the platform.
  final String title;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// See [GlassHost.accent].
  final GlassAccent? accent;

  /// See [GlassHost.style].
  final GlassStyle? style;

  /// See [GlassHost.color].
  final Color? color;

  /// See [GlassHost.textStyle].
  final TextStyle? textStyle;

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
      accent: widget.accent,
      style: widget.style,
      color: widget.color,
      textStyle: widget.textStyle,
      glassWithoutWasm: widget.glassWithoutWasm,
      child: builder == null
          ? child ?? const SizedBox()
          : builder(context, child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = (widget.accent ?? GlassAccent.blue).light,
        config = widget.routerConfig;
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
            ) => GlassPageRoute<T>(settings: settings, builder: builder),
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
  ScrollPhysics getScrollPhysics(BuildContext context) => switch (getPlatform(
    context,
  )) {
    // With the list's controller, to learn whether a large title rides on it.
    TargetPlatform.iOS ||
    TargetPlatform.macOS => GlassBouncingScrollPhysics._of(switch (context) {
      Element(widget: Scrollable(:final controller)) => controller,
      _ => null,
    }, parent: const RangeMaintainingScrollPhysics()),
    _ => super.getScrollPhysics(context),
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final platform = getPlatform(context);
    final desktop = switch (platform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      _ => false,
    };
    if (axisDirectionToAxis(details.direction) != Axis.vertical) return child;
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    // An iPhone's indicator while a list moves, under a finger or a wheel (iOS 27.2): 3 points wide, 3 from the side and 3 inside the room
    // the bars leave (MediaQuery's padding), black at 35 % on a light page and white at 49 % on a dark one; it stays a second after the list
    // stops and fades in about a sixth of one. A finger can't take it.
    if (platform == TargetPlatform.iOS) {
      return RawScrollbar(
        controller: details.controller,
        thickness: 3,
        radius: const Radius.circular(1.5),
        crossAxisMargin: 3,
        mainAxisMargin: 3,
        interactive: false,
        timeToFade: const Duration(milliseconds: 1000),
        fadeDuration: const Duration(milliseconds: 160),
        thumbColor: dark ? const Color(0x7DFFFFFF) : const Color(0x59000000),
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
/// points past it: at first it keeps up with the finger and a little more, and then it gives less and less, up to .626 d + 37.8. Going
/// back, it retraces the same way, and a step that reaches the edge goes one to one up to it. Letting go, and flinging, are
/// [BouncingScrollPhysics]'s. Which list lies under a large title it learns through [GlassScrollBehavior], which a [GlassApp] gives, so
/// a list given these physics of its own learns it too; under a large title the app draws itself, set [largeTitle].
///
/// ```dart
/// ListView(physics: const GlassBouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), children: rows)
/// ```
class GlassBouncingScrollPhysics extends BouncingScrollPhysics {
  /// Creates it.
  const GlassBouncingScrollPhysics({
    super.decelerationRate,
    super.parent,
    this.largeTitle = false,
  }) : _scroll = null;

  const GlassBouncingScrollPhysics._of(
    this._scroll, {
    super.decelerationRate,
    super.parent,
    this.largeTitle = false,
  });

  /// Whether the list lies under a large title, and gives more. Under a [GlassNavigationBar] with [GlassNavigationBar.large] on and the
  /// list's controller it does without this.
  final bool largeTitle;

  // The controller of the list it moves, to learn at each step whether a large title rides on it.
  final ScrollController? _scroll;

  // Under no large title (Task details, a Form under an inline title, pulled past its top and past its foot; a List under an inline title): f from 0 to 500, within 4.8 points rms.
  static const _plain = .426, _plainFinger = .68;

  // Under a large title, fitted to deep pulls on a phone and on an iPad, f counted from where the
  // list starts moving: within 3.7 points of Apple's from 30 points of finger to 600. A quick part, the same on every list: how far it goes at
  // most, and the finger's scale for it.
  static const _quick = 37.8, _quickFinger = 46.4;
  // A deep part that grows with the list: how far it goes at most, and the finger's scale for it, as shares of the list's length.
  static const _deep = .626, _deepFinger = 1.185, _phone = 956.0;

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
        _scroll ?? _scrollOf(ancestor),
        parent: buildParent(ancestor),
        decelerationRate: decelerationRate,
        largeTitle: largeTitle,
      );

  // The list's controller, from the app's physics these are put over.
  static ScrollController? _scrollOf(ScrollPhysics? physics) {
    for (var p = physics; p != null; p = p.parent) {
      if (p is GlassBouncingScrollPhysics && p._scroll != null) {
        return p._scroll;
      }
    }
    return null;
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // A positive offset moves the list towards its start.
    final toStart = offset > 0,
        step = offset.abs(),
        sign = offset.sign,
        d = _length(position),
        scroll = _scroll;
    final large =
        largeTitle || (scroll != null && _largeTitles[scroll] != null);
    final ahead = toStart
        ? position.minScrollExtent - position.pixels
        : position.pixels - position.maxScrollExtent;
    final behind = toStart
        ? position.pixels - position.maxScrollExtent
        : position.minScrollExtent - position.pixels;
    if (behind > 0) {
      // Back from past the other edge: along the same curve, and one to one once there.
      final finger = _fingerFor(behind, d, large);
      return sign *
          (step <= finger
              ? behind - _past(finger - step, d, large)
              : behind + step - finger);
    }
    final room = math.max(-ahead, 0.0);
    if (step <= room) return offset;
    final past = math.max(ahead, 0.0);
    return sign *
        (room +
            _past(_fingerFor(past, d, large) + step - room, d, large) -
            past);
  }
}

// The controllers a large title rides on, each with how many bars mark it. Not exported.
final _largeTitles = Expando<int>('large titles');

/// Marks [controller] as what scrolls under a large title ([on]), or takes such a mark away, for the give of its list. Not exported.
void markLargeTitle(ScrollController controller, bool on) {
  final n = (_largeTitles[controller] ?? 0) + (on ? 1 : -1);
  _largeTitles[controller] = n > 0 ? n : null;
}

/// A page that comes in from the trailing side over the one before, which moves back by .3 of the way and darkens a little; going back
/// does the reverse, and a finger can take it back from the leading edge. As Apple's push and back swipe measure: the page comes on a
/// critically damped spring of 21.7 a second; under a finger it follows one to one, and when the finger lets go it finishes past
/// half way or when thrown (300 points a second), else it goes back, on a spring of 23 a second at .88 of critical damping that carries
/// the finger's speed. The page beneath dims by .1 of the way and a soft shadow lies along the new page's edge. Under Reduce Motion the
/// two cross-fade.
class GlassPageRoute<T> extends PageRoute<T> {
  /// A page of [builder].
  GlassPageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
    super.fullscreenDialog,
    super.requestFocus,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // The spring is still by .04 pt of a 440-point page after this.
  @override
  Duration get transitionDuration => const Duration(milliseconds: 550);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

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

  // With nothing else after the finger the drag is won as it comes down, by a tap or a scroll too, so the page is taken once it goes back.
  void _dragUpdate(DragUpdateDetails drag, double side, double width) {
    var by = drag.primaryDelta! * side;
    if (!_held) {
      final gone = drag.globalPosition - _down;
      by = gone.dx * side;
      if (by < 4 || by < gone.dy.abs()) return;
      _take();
    }
    controller!.value -= by / width;
  }

  void _take() {
    _held = true;
    if (_moving) return;
    _moving = true;
    final c = controller!;
    // Caught on its way in, it stays where it shows.
    if (c.isAnimating) {
      c.value = _curveIn(Moves.of(subtreeContext!)).transform(c.value);
    }
    navigator!.didStartUserGesture();
  }

  static Curve _curveIn(Moves moves) =>
      moves == Moves.all ? _curve : Curves.easeInOut;

  @override
  void dispose() {
    final nav = navigator;
    if (_moving && nav != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (nav.mounted && nav.userGestureInProgress) nav.didStopUserGesture();
      });
    }
    super.dispose();
  }

  void _dragEnd(double speed, double width) {
    if (!_held) return;
    _held = false;
    final c = controller!, nav = navigator!;
    // Past half way, or thrown, it goes; else it comes back.
    final go = speed > 300 || (speed > -300 && c.value < .5),
        sim = SpringSimulation(_release, c.value, go ? 0 : 1, -speed / width);
    void done(AnimationStatus status) {
      if (status.isAnimating || _held) return;
      c.removeStatusListener(done);
      if (!_moving) return;
      _moving = false;
      nav.didStopUserGesture();
    }

    c.addStatusListener(done);
    if (go) {
      nav.pop();
      final whole =
          subtreeContext != null && Moves.of(subtreeContext!) == Moves.all;
      c.animateBackWith(whole ? _Below(sim, (x) => _past = x) : sim);
    } else {
      c.animateWith(sim);
    }
  }

  // The page that lies over this one, or lay over it and is leaving.
  Route<dynamic>? _over;

  @override
  void didChangeNext(Route<dynamic>? nextRoute) {
    _over = nextRoute;
    super.didChangeNext(nextRoute);
  }

  @override
  void didPopNext(Route<dynamic> nextRoute) {
    _over = nextRoute;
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
      child: child,
    ),
    Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0,
  );

  // The leading edge, 20 points wide, takes a finger that goes back.
  Widget _swipeable(Widget page, double side) {
    if (fullscreenDialog) return page;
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
              final width = MediaQuery.sizeOf(context).width;
              return RawGestureDetector(
                behavior: HitTestBehavior.translucent,
                gestures: {
                  _BackSwipe: GestureRecognizerFactoryWithHandlers<_BackSwipe>(
                    () => _BackSwipe(() => _canSwipe, debugOwner: this),
                    (drag) => drag
                      // From where the finger came down, as iOS's edge does: the slop counts.
                      ..dragStartBehavior = DragStartBehavior.down
                      // Apple's thrown page leaves at about 9,300 points a second, past Flutter's usual cap of 8,000.
                      ..maxFlingVelocity = 10000
                      ..gestureSettings = MediaQuery.maybeGestureSettingsOf(
                        context,
                      )
                      ..onStart = ((d) => _down = d.globalPosition)
                      ..onUpdate = ((d) => _dragUpdate(d, side, width))
                      ..onEnd = ((d) => _dragEnd(
                        d.velocity.pixelsPerSecond.dx * side,
                        width,
                      )),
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
    required this.child,
  });

  // How far this page is in, and the one over it.
  final Animation<double> animation, secondary;

  // Whether a finger, or the spring it lets go into, moves this page, and the one over it. It then goes where the value says, straight.
  final bool byHand, overByHand;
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
    if (Moves.of(context) != Moves.all) {
      // Under Reduce Motion the pages cross-fade, and under a finger the fade follows it.
      return FadeTransition(
        opacity: widget.byHand
            ? widget.animation
            : widget.animation.drive(CurveTween(curve: Curves.easeInOut)),
        child: widget.child,
      );
    }
    final side = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0,
        into = widget.byHand ? widget.animation : _in,
        back = widget.overByHand ? widget.secondary : _over;
    return SlideTransition(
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
                  gradient: LinearGradient(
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
          SlideTransition(
            position: Tween(
              begin: Offset.zero,
              end: Offset(-side * .3, 0),
            ).animate(back),
            child: AnimatedBuilder(
              animation: back,
              // The page beneath darkens a little as the new one covers it.
              builder: (context, child) => back.value <= 0
                  ? child!
                  : Stack(
                      fit: StackFit.passthrough,
                      children: [
                        child!,
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ColoredBox(
                              color: const Color(0xFF000000).withValues(
                                alpha: .1 * math.max(back.value, 0.0),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

// A drag that starts only where the page may go.
class _BackSwipe extends HorizontalDragGestureRecognizer {
  _BackSwipe(this._allowed, {super.debugOwner});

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
