import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show PredictiveBackEvent;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face/scene.dart';
import 'theme/motion.dart';
import 'theme/theme.dart';

/// A page of a [HyperApp]. A swipe from the edge of the screen and Android's back gesture close it.
///
/// It is a plain page, even when the one before has a picture behind it. For a page with a picture of its own, use a
/// [HyperScene].
///
/// ```dart
/// Navigator.push(
///   context,
///   HyperPageRoute<void>(builder: (context) => const TaskDetails()),
/// );
/// ```
///
/// {@category App}
class HyperPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A page built by [builder].
  HyperPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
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
  Duration get motionDuration => const Duration(milliseconds: 500);

  // The place it is open in, over the place's first page.
  HyperPlaceScope? _place;

  void _covers() {
    if (isFirst) return;
    final place = navigator?.context
        .getInheritedWidgetOfExactType<HyperPlaceScope>();
    if (place == null || place.navigator.currentState != navigator) return;
    _place = place..onPage(this, true);
  }

  void _uncovers() {
    _place?.onPage(this, false);
    _place = null;
  }

  @override
  TickerFuture didPush() {
    _covers();
    return super.didPush();
  }

  @override
  void didAdd() {
    super.didAdd();
    _covers();
  }

  @override
  void didReplace(Route<dynamic>? oldRoute) {
    super.didReplace(oldRoute);
    _covers();
  }

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) _uncovers();
    return popped;
  }

  @override
  void dispose() {
    _uncovers();
    super.dispose();
  }

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is PageRoute && !nextRoute.fullscreenDialog;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: RawStatusBarScrollToTop(child: builder(context)),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = HyperScene(
      backdrop: null,
      child: Builder(
        builder: (context) =>
            ColoredBox(color: HyperTheme.of(context).colors.page, child: child),
      ),
    );
    final held = navigator?.userGestureInProgress ?? false;
    return _BackSwipe<T>(
      route: this,
      child: rawReduceMotionOf(context) && !held
          ? FadeTransition(opacity: animation, child: page)
          : _Slide(
              animation: animation,
              over: secondaryAnimation,
              held: held,
              child: page,
            ),
    );
  }
}

/// A destination of a scaffold with a [navigator] of its own, which is told of the pages opened in it.
class HyperPlaceScope extends InheritedWidget {
  /// The destination around [child], and its navigator.
  const HyperPlaceScope({
    super.key,
    required this.navigator,
    required this.onPage,
    required super.child,
  });

  /// The key of its navigator.
  final GlobalKey<NavigatorState> navigator;

  /// Called with a page and whether it is open.
  final void Function(Route<dynamic> page, bool isOpen) onPage;

  @override
  bool updateShouldNotify(HyperPlaceScope old) => false;
}

/// A page for a [Navigator] with a list of pages, or for a router. It opens and closes as a [HyperPageRoute] does.
///
/// ```dart
/// Navigator(
///   pages: [
///     const HyperPage<void>(child: Tasks()),
///     if (open != null) HyperPage<void>(child: TaskPage(open!)),
///   ],
///   onDidRemovePage: (page) => close(),
/// )
/// ```
///
/// {@category App}
class HyperPage<T> extends Page<T> {
  /// A page that shows [child].
  const HyperPage({
    required this.child,
    this.maintainState = true,
    this.fullscreenDialog = false,
    this.allowSnapshotting = true,
    super.key,
    super.canPop,
    super.onPopInvoked,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The content.
  final Widget child;

  /// As [ModalRoute.maintainState].
  final bool maintainState;

  /// As [PageRoute.fullscreenDialog].
  final bool fullscreenDialog;

  /// As [TransitionRoute.allowSnapshotting].
  final bool allowSnapshotting;

  @override
  Route<T> createRoute(BuildContext context) => _PagedRoute<T>(this);
}

// The route of a [HyperPage]: what the router says of the page counts.
class _PagedRoute<T> extends HyperPageRoute<T> {
  _PagedRoute(HyperPage<T> page)
    : super(
        settings: page,
        allowSnapshotting: page.allowSnapshotting,
        builder: (context) => page.child,
      );

  HyperPage<T> get _page => settings as HyperPage<T>;

  @override
  WidgetBuilder get builder =>
      (context) => _page.child;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;
}

// The page's own way in and out, and its way aside for the one that comes over
// it. Under a finger it is simply where the finger has it.
class _Slide extends StatefulWidget {
  const _Slide({
    required this.animation,
    required this.over,
    required this.held,
    required this.child,
  });

  final Animation<double> animation, over;
  final bool held;
  final Widget child;

  @override
  State<_Slide> createState() => _SlideState();
}

class _SlideState extends State<_Slide> {
  // A spring of 0.95 and 0.8 s, laid over the half second.
  static const _way = HyperSpringCurve(0.95, 61.685, 1);
  late CurvedAnimation _in, _aside;

  @override
  void initState() {
    super.initState();
    _curve();
  }

  void _curve() {
    _in = CurvedAnimation(
      parent: widget.animation,
      curve: _way,
      reverseCurve: _way.flipped,
    );
    _aside = CurvedAnimation(
      parent: widget.over,
      curve: _way,
      reverseCurve: _way.flipped,
    );
  }

  @override
  void didUpdateWidget(_Slide old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation && old.over == widget.over) return;
    _in.dispose();
    _aside.dispose();
    _curve();
  }

  @override
  void dispose() {
    _in.dispose();
    _aside.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final inside = widget.held ? widget.animation : _in;
    final aside = widget.held ? widget.over : _aside;
    return SlideTransition(
      position: inside.drive(
        Tween(begin: const Offset(1, 0), end: Offset.zero),
      ),
      textDirection: direction,
      child: AnimatedBuilder(
        animation: inside,
        // The round corners of a screen, until the page is in its place.
        builder: (context, child) {
          final left = ((1 - inside.value) / 0.06).clamp(0.0, 1.0);
          return ClipRRect(
            borderRadius: BorderRadius.circular(48 * left),
            // As one picture: cut piece by piece, everything on the page would
            // need a second program from the graphics card.
            clipBehavior: left > 0 ? Clip.antiAliasWithSaveLayer : Clip.none,
            child: child,
          );
        },
        child: DecoratedBoxTransition(
          // What the page leaves behind on its way aside.
          decoration: aside.drive(_Dark(const Color(0xFF000000), (p) => p)),
          child: SlideTransition(
            position: aside.drive(
              Tween(begin: Offset.zero, end: const Offset(-0.25, 0)),
            ),
            textDirection: direction,
            child: DecoratedBoxTransition(
              position: DecorationPosition.foreground,
              decoration: aside.drive(
                _Dark(const Color(0xFF000000), (p) => 0.5 + 0.25 * p),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

// A colour that is there almost at once when a page leaves its place, and goes
// only when it is back; [most] says how much of it shows on the way.
class _Dark extends Animatable<Decoration> {
  _Dark(this.color, this.most);

  final Color color;
  final double Function(double p) most;

  @override
  Decoration transform(double t) {
    final p = t.clamp(0.0, 1.0);
    final alpha = most(p) * (p / 0.08).clamp(0.0, 1.0);
    return BoxDecoration(color: color.withValues(alpha: alpha));
  }
}

// Takes the page back with a finger from the screen's edge, or with Android's
// back gesture.
class _BackSwipe<T> extends StatefulWidget {
  const _BackSwipe({required this.route, required this.child});

  final PageRoute<T> route;
  final Widget child;

  @override
  State<_BackSwipe<T>> createState() => _BackSwipeState<T>();
}

class _BackSwipeState<T> extends State<_BackSwipe<T>>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  // How far from the edge a finger may begin, and how fast a throw is, in
  // widths a second.
  static const double _edge = 24, _fast = 1;

  late final HorizontalDragGestureRecognizer _drag =
      HorizontalDragGestureRecognizer(
          debugOwner: this,
          supportedDevices: {PointerDeviceKind.touch},
        )
        ..onStart = ((_) => _begin())
        ..onUpdate = _follow
        ..onEnd = _let
        ..onCancel = (() => _settle(back: false));
  late final AnimationController _rest = AnimationController.unbounded(
    vsync: this,
  )..addListener(_moved);
  NavigatorState? _navigator;
  bool _held = false;

  PageRoute<T> get _route => widget.route;

  bool get _may =>
      _navigator == null &&
      _route.isCurrent &&
      !_route.isFirst &&
      !_route.fullscreenDialog &&
      _route.popGestureEnabled;

  double _along(double dx) =>
      Directionality.of(context) == TextDirection.rtl ? -dx : dx;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _drag.dispose();
    _rest.dispose();
    final navigator = _navigator;
    if (navigator != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted) navigator.didStopUserGesture();
      });
    }
    super.dispose();
  }

  void _begin() {
    if (!_may) return;
    _navigator = _route.navigator;
    _held = true;
    _route.handleStartBackGesture(progress: _route.animation!.value);
  }

  void _follow(DragUpdateDetails details) {
    final width = context.size?.width ?? 0;
    if (!_held || width <= 0) return;
    _route.handleUpdateBackGestureProgress(
      progress:
          (_route.animation!.value - _along(details.primaryDelta ?? 0) / width)
              .clamp(0.0, 1.0),
    );
  }

  void _let(DragEndDetails details) {
    final width = context.size?.width ?? 0;
    final speed = width <= 0
        ? 0.0
        : _along(details.velocity.pixelsPerSecond.dx) / width;
    _settle(
      back: speed.abs() >= _fast ? speed > 0 : _route.animation!.value < 0.5,
      speed: speed,
    );
  }

  static final _letGo = rawSpring(dampingRatio: 1, stiffness: 146);

  // Goes the rest of the way on the spring, then tells the route.
  void _settle({required bool back, double speed = 0}) {
    if (!_held) return;
    _held = false;
    final to = back ? 0.0 : 1.0;
    _rest
      ..value = _route.animation!.value
      ..animateWith(
        rawSpringSimulation(
          _letGo,
          from: _rest.value,
          to: to,
          velocity: -speed,
        ),
      ).whenCompleteOrCancel(() {
        if (!mounted || _navigator == null) return;
        _navigator = null;
        back
            ? _route.handleCommitBackGesture()
            : _route.handleCancelBackGesture();
      });
  }

  void _moved() {
    if (_navigator == null || _held) return;
    _route.handleUpdateBackGestureProgress(
      progress: _rest.value.clamp(0.0, 1.0),
    );
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (backEvent.isButtonEvent || !_may) return false;
    _begin();
    return _held;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    if (!_held) return;
    _route.handleUpdateBackGestureProgress(
      progress: (1 - backEvent.progress).clamp(0.0, 1.0),
    );
  }

  @override
  void handleCommitBackGesture() => _settle(back: true);

  @override
  void handleCancelBackGesture() => _settle(back: false);

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final inset = rtl ? padding.right : padding.left;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (!_route.isFirst)
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: inset > _edge ? inset : _edge,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (event) {
                if (_may) _drag.addPointer(event);
              },
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('held', value: _held, ifTrue: 'held'));
  }
}
