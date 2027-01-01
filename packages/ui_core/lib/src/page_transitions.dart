/// Page transitions with iOS's swipe back.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'internal/drags.dart' show swipeBackEdge;
import 'internal/gesture_focus.dart';
import 'internal/route_spring.dart';
import 'internal/taken_pointer.dart';
import 'motion.dart';
import 'platform.dart';

/// Adds iOS's swipe back to the page transitions of [platforms] in [builders],
/// for a `PageTransitionsTheme`.
///
/// ```dart
/// rawSwipeBack({
///   TargetPlatform.iOS: const FadeUpwardsPageTransitionsBuilder(),
/// })
/// ```
///
/// {@category Overlays & routes}
Map<TargetPlatform, PageTransitionsBuilder> rawSwipeBack(
  Map<TargetPlatform, PageTransitionsBuilder> builders, {
  Set<TargetPlatform> platforms = const {TargetPlatform.iOS},
}) => {
  for (final MapEntry(:key, :value) in builders.entries)
    key: platforms.contains(key) && value is! SwipeBackPageTransitionsBuilder
        ? SwipeBackPageTransitionsBuilder(value)
        : value,
};

/// Adds iOS's swipe from the edge to go back to another page transition,
/// [builder].
///
/// A drag past half of the screen, or a fling, goes back. There is no swipe on
/// the first page, on a full-screen dialog and on a page that refuses to pop.
///
/// ```dart
/// const SwipeBackPageTransitionsBuilder(FadeUpwardsPageTransitionsBuilder())
/// ```
///
/// {@category Overlays & routes}
@immutable
class SwipeBackPageTransitionsBuilder extends PageTransitionsBuilder {
  /// [builder] with the swipe.
  const SwipeBackPageTransitionsBuilder(this.builder);

  /// The page transition for everything but the swipe.
  final PageTransitionsBuilder builder;

  @override
  Duration get transitionDuration => builder.transitionDuration;

  @override
  Duration get reverseTransitionDuration => builder.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      builder.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // The navigator rebuilds every route's transitions as a swipe starts and
    // ends; while it lasts, the look's transition rests.
    final swiping = route.popGestureInProgress;
    return _SwipeBack<T>(
      route: route,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      swiping: swiping,
      child: builder.buildTransitions<T>(
        route,
        context,
        swiping ? kAlwaysCompleteAnimation : animation,
        swiping ? kAlwaysDismissedAnimation : secondaryAnimation,
        child,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SwipeBackPageTransitionsBuilder && other.builder == builder;

  @override
  int get hashCode => Object.hash(SwipeBackPageTransitionsBuilder, builder);
}

// iOS's: a fling's least speed (screen widths a second) and a dropped swipe's
// longest settle.
const double _fling = 1;
const Duration _settleTime = Duration(milliseconds: 350);

class _SwipeBack<T> extends StatefulWidget {
  const _SwipeBack({
    required this.route,
    required this.animation,
    required this.secondaryAnimation,
    required this.swiping,
    required this.child,
  });

  final PageRoute<T> route;
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final bool swiping;
  final Widget child;

  @override
  State<_SwipeBack<T>> createState() => _SwipeBackState<T>();
}

class _SwipeBackState<T> extends State<_SwipeBack<T>>
    with SingleTickerProviderStateMixin {
  // From where the finger went down: where the page paints nothing at its
  // edge, the route's barrier is hit too and holds the gesture until the
  // drag passes its slop, which a drag from where it was accepted would
  // drop, the page trailing the finger by it.
  late final HorizontalDragGestureRecognizer _drag =
      HorizontalDragGestureRecognizer(debugOwner: this)
        ..dragStartBehavior = DragStartBehavior.down
        ..onStart = _start
        ..onUpdate = _update
        ..onEnd = _end
        ..onCancel = _cancel;
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: _settleTime,
  )..addListener(_settled);
  // From this page's swipe starting until the route is told it ended.
  NavigatorState? _gesture;
  // A swipe takes the focus out of the page; left there, it has it back.
  final GestureFocus _gestureFocus = GestureFocus();
  final TakenPointer _finger = TakenPointer();
  bool _dragging = false;

  PageRoute<T> get _route => widget.route;

  // A drag along the leading edge, in the page's direction: right in a
  // left-to-right layout.
  double _along(double dx) =>
      Directionality.of(context) == TextDirection.rtl ? -dx : dx;

  @override
  void dispose() {
    _drag.dispose();
    _settle.dispose();
    final navigator = _gesture;
    if (navigator != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted) navigator.didStopUserGesture();
      });
    }
    super.dispose();
  }

  // A first page, a page mid-transition, a full-screen dialog and a page
  // that refuses to pop take no swipe; nor does a page under another.
  bool get _canSwipe =>
      _gesture == null &&
      _route.isCurrent &&
      !_route.fullscreenDialog &&
      _route.popGestureEnabled;

  void _down(PointerDownEvent event) {
    if (_canSwipe) _drag.addPointer(event);
  }

  void _start(DragStartDetails details) {
    if (!_canSwipe) return;
    _gesture = _route.navigator;
    _dragging = true;
    _gestureFocus.hold(_route);
    _route.handleStartBackGesture(progress: _route.animation!.value);
  }

  void _update(DragUpdateDetails details) {
    final width = context.size?.width ?? 0;
    if (!_dragging || width <= 0) return;
    _route.handleUpdateBackGestureProgress(
      progress:
          (_route.animation!.value - _along(details.primaryDelta ?? 0) / width)
              .clamp(0.0, 1.0),
    );
  }

  void _end(DragEndDetails details) {
    // A call that takes the finger closes no page.
    if (_finger.isTaken) return _cancel();
    if (!_dragging) return;
    _dragging = false;
    final width = context.size?.width ?? 0;
    final speed = width <= 0
        ? 0.0
        : _along(details.velocity.pixelsPerSecond.dx) / width;
    final value = _route.animation!.value;
    _drop(pop: speed.abs() >= _fling ? speed > 0 : value < 0.5, from: value);
  }

  void _cancel() {
    if (!_dragging) return;
    _dragging = false;
    _drop(pop: false, from: _route.animation!.value);
  }

  // Runs the page the rest of the way, off or back, then tells the route:
  // a route told to pop mid-way would play the look's pop from the start.
  void _drop({required bool pop, required double from}) {
    final to = pop ? 0.0 : 1.0;
    _settle
      ..value = from
      ..animateTo(
        to,
        duration: _settleTime * math.max((to - from).abs(), 0.1),
        curve: Curves.fastLinearToSlowEaseIn,
      ).whenCompleteOrCancel(() {
        if (!mounted || _gesture == null) return;
        _gesture = null;
        if (pop) {
          _route.handleCommitBackGesture();
        } else {
          _route.handleCancelBackGesture();
        }
      });
  }

  void _settled() {
    if (_gesture != null && !_dragging) {
      _route.handleUpdateBackGestureProgress(progress: _settle.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    // A swipe back round this route's transition already: it plays the
    // swipe, and this one adds no second recognizer, no edge and no slide.
    final outer = context.getInheritedWidgetOfExactType<_SwipeBackRoute>();
    if (outer != null && identical(outer.route, widget.route)) {
      return widget.child;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final swiping = widget.swiping;
    // The same widgets swiping or not, so the page keeps its state. While a
    // swipe lasts, the page follows the finger and the one under it moves a
    // third of the way with it, as Cupertino's.
    final page = SlideTransition(
      position: swiping
          ? Tween(
              begin: Offset.zero,
              end: Offset(rtl ? 1 / 3 : -1 / 3, 0),
            ).animate(widget.secondaryAnimation)
          : const AlwaysStoppedAnimation(Offset.zero),
      child: SlideTransition(
        position: swiping
            ? Tween(
                begin: Offset(rtl ? -1 : 1, 0),
                end: Offset.zero,
              ).animate(widget.animation)
            : const AlwaysStoppedAnimation(Offset.zero),
        child: widget.child,
      ),
    );
    final padding = MediaQuery.paddingOf(context);
    final stack = Stack(
      fit: StackFit.passthrough,
      children: [
        page,
        PositionedDirectional(
          start: 0,
          width: math.max(rtl ? padding.right : padding.left, swipeBackEdge),
          top: 0,
          bottom: 0,
          child: Listener(
            onPointerDown: _down,
            onPointerCancel: _finger.onCancel,
            behavior: HitTestBehavior.translucent,
          ),
        ),
      ],
    );
    return _SwipeBackRoute(route: widget.route, child: stack);
  }
}

// The route a swipe back plays round, for one nested inside it to see.
class _SwipeBackRoute extends InheritedWidget {
  const _SwipeBackRoute({required this.route, required super.child});

  final PageRoute<Object?> route;

  @override
  bool updateShouldNotify(_SwipeBackRoute oldWidget) =>
      !identical(route, oldWidget.route);
}

/// A page for a [Navigator]'s list of pages, as Material's `MaterialPage`, with
/// your own [transitionsBuilder].
///
/// On iOS it adds the swipe back, and with Reduce Motion it fades. A new page
/// with the same key updates the open one and keeps its state. To push a page,
/// use [RawPageRoute].
///
/// ```dart
/// Navigator(
///   pages: const [
///     RawPage<void>(
///       transitionsBuilder: FadeUpwardsPageTransitionsBuilder(),
///       child: Text('Recipes'),
///     ),
///   ],
///   onDidRemovePage: (page) {},
/// )
/// ```
///
/// {@category Overlays & routes}
class RawPage<T> extends Page<T> {
  /// A page with [child].
  const RawPage({
    required this.child,
    required this.transitionsBuilder,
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

  /// The page transition. Leave out iOS's swipe back, which the route adds on
  /// iOS.
  final PageTransitionsBuilder transitionsBuilder;

  /// Whether the page keeps its state while another one covers it.
  final bool maintainState;

  /// Whether it is a full-screen dialog: it has no swipe back, and the page
  /// below doesn't move when it opens.
  final bool fullscreenDialog;

  /// Whether it may be drawn from a snapshot during a transition
  /// ([ModalRoute.allowSnapshotting]).
  final bool allowSnapshotting;

  @override
  Route<T> createRoute(BuildContext context) => _PageBasedRawPageRoute<T>(this);
}

/// A page route with your own [transitionsBuilder], for `Navigator.push`, as
/// Material's `MaterialPageRoute`.
///
/// On iOS it adds the swipe back, and with Reduce Motion it fades.
///
/// ```dart
/// RawPageRoute<void>(
///   transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
///   builder: (context) => const Text('Recipe'),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Overlays & routes}
class RawPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, _RawPageTransitions<T> {
  /// A page that [builder] builds.
  RawPageRoute({
    required this.builder,
    required this.transitionsBuilder,
    this.maintainState = true,
    super.settings,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
    super.barrierDismissible,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  /// The page transition. Leave out iOS's swipe back, which the route adds on
  /// iOS.
  @override
  final PageTransitionsBuilder transitionsBuilder;

  @override
  final bool maintainState;

  @override
  Widget _content(BuildContext context) => builder(context);

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

// RawPage's route: it reads the page it holds now.
class _PageBasedRawPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, _RawPageTransitions<T> {
  _PageBasedRawPageRoute(RawPage<T> page)
    : super(settings: page, allowSnapshotting: page.allowSnapshotting);

  RawPage<T> get _page => settings as RawPage<T>;

  @override
  PageTransitionsBuilder get transitionsBuilder => _page.transitionsBuilder;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  Widget _content(BuildContext context) => _page.child;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}

/// Shortens a page route's transition to 100 ms at most with Reduce Motion. Use
/// it for a route of your own; [RawPageRoute] and [RawPage] have it already.
///
/// Set [motionDuration] and [reverseMotionDuration] in place of
/// [transitionDuration] and [reverseTransitionDuration]. You still have to
/// replace the movement by a fade yourself, when [rawReduceMotionOf] is true.
///
/// ```dart
/// class NotesPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
///   NotesPageRoute({required this.builder});
///
///   final WidgetBuilder builder;
///
///   @override
///   Duration get motionDuration => const Duration(milliseconds: 320);
///
///   @override
///   Color? get barrierColor => null;
///
///   @override
///   String? get barrierLabel => null;
///
///   @override
///   bool get maintainState => true;
///
///   @override
///   Widget buildPage(BuildContext context, _, _) => builder(context);
///
///   @override
///   Widget buildTransitions(
///     BuildContext context,
///     Animation<double> animation,
///     _,
///     Widget child,
///   ) => rawReduceMotionOf(context)
///       ? FadeTransition(opacity: animation, child: child)
///       : ScaleTransition(scale: animation, child: child);
/// }
/// ```
///
/// {@category Overlays & routes}
mixin RawPageRouteTimes<T> on PageRoute<T> {
  /// How long the page takes to open without Reduce Motion.
  Duration get motionDuration;

  /// How long it takes to close without Reduce Motion; [motionDuration] by
  /// default.
  Duration get reverseMotionDuration => motionDuration;

  @override
  Duration get transitionDuration => _timeOf(motionDuration);

  @override
  Duration get reverseTransitionDuration => _timeOf(reverseMotionDuration);

  // [own], or under Reduce Motion a short fade's time.
  Duration _timeOf(Duration own) {
    final at = navigator?.context;
    if (at == null || !at.mounted) return own;
    return RawMotion.durationOf(
      RawMotion.timed(duration: own),
      mode: motionModeNow(at),
      effects: true,
    );
  }

  @override
  bool didPop(T? result) {
    // The reader may have turned Reduce Motion on or off since it came.
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }
}

// What RawPage's route and RawPageRoute share: the look's transition, with
// the swipe back on iOS and a fade under Reduce Motion.
mixin _RawPageTransitions<T> on RawPageRouteTimes<T> {
  PageTransitionsBuilder get transitionsBuilder;

  Widget _content(BuildContext context);

  @override
  Duration get motionDuration => transitionsBuilder.transitionDuration;

  @override
  Duration get reverseMotionDuration =>
      transitionsBuilder.reverseTransitionDuration;

  // A Material or Cupertino page under this one plays its exit only by the
  // transition this route hands it: the look's own, its secondary animation
  // alone, where the look's builder hands none. One per builder, so a page
  // of the same transition under this one plays its own exit, as before.
  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      transitionsBuilder.delegatedTransition ??
      (_exits[transitionsBuilder] ??= _exitOf(transitionsBuilder));

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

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
    child: _content(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final given = transitionsBuilder;
    final swipe = given is SwipeBackPageTransitionsBuilder;
    final bare = swipe ? given.builder : given;
    final PageTransitionsBuilder played = rawReduceMotionOf(context)
        ? const _FadePageTransitionsBuilder()
        : bare;
    final onIOS = RawPlatformScope.of(context) == TargetPlatform.iOS;
    return (onIOS || swipe ? SwipeBackPageTransitionsBuilder(played) : played)
        .buildTransitions<T>(
          this,
          context,
          animation,
          secondaryAnimation,
          child,
        );
  }
}

// The exit each look's transition plays on a page under its own, by
// builder.
final _exits = Expando<DelegatedTransitionBuilder>('exits');

// [given]'s exit, played on the page under one of its pages: its transition
// with that page entered, moved by the page coming over it. Nothing under
// Reduce Motion, where a page fades in over the one under it.
DelegatedTransitionBuilder _exitOf(PageTransitionsBuilder given) {
  final bare = given is SwipeBackPageTransitionsBuilder ? given.builder : given;
  return (context, animation, secondaryAnimation, allowSnapshotting, child) {
    final route = ModalRoute.of<Object?>(context);
    if (child == null ||
        route is! PageRoute<Object?> ||
        rawReduceMotionOf(context)) {
      return child;
    }
    return bare.buildTransitions<Object?>(
      route,
      context,
      kAlwaysCompleteAnimation,
      secondaryAnimation,
      child,
    );
  };
}

// Reduce Motion's page transition: a fade on the route's animation.
class _FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}
