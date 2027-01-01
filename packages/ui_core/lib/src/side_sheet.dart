/// Side sheets.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'above_keyboard.dart';
import 'barrier.dart';
import 'internal/barrier_clip.dart';
import 'internal/gesture_focus.dart';
import 'internal/kept_clear.dart';
import 'internal/page_node.dart';
import 'internal/painted_barrier.dart';
import 'internal/route_requests.dart';
import 'internal/route_spring.dart';
import 'internal/screen_part.dart';
import 'internal/shadow_way.dart';
import 'internal/taken_pointer.dart';
import 'localizations.dart';
import 'motion.dart';
import 'open_request.dart';

/// The edge a [RawSideSheetRoute] comes from.
///
/// {@category Overlays & routes}
enum RawSheetEdge {
  /// The start: the left in left-to-right text.
  start,

  /// The end: the right in left-to-right text.
  end,
}

/// What the builder of a [RawSideSheetRoute] gets.
///
/// {@category Overlays & routes}
@immutable
class RawSideSheetDetails {
  /// Made by the route.
  const RawSideSheetDetails({
    required this.side,
    required this.animation,
    required this.dragging,
    required this.close,
  });

  /// The side it is on, [AxisDirection.left] or [AxisDirection.right].
  final AxisDirection side;

  /// How far the sheet is open: 0 is closed, 1 is open. A spring can go past 1,
  /// so limit it to 1 for an `Opacity`.
  final Animation<double> animation;

  /// Whether the user is dragging it.
  final bool dragging;

  /// Closes the sheet, for a close button. A `PopScope` or
  /// `onOpenChangeRequested` can refuse.
  final VoidCallback close;
}

/// A panel that slides in from the side. Push it with `Navigator.push` and draw
/// the panel in [builder].
///
/// It is as high as the window, but stands above a `RawAdaptiveShell`'s
/// navigation bar and the on-screen keyboard. Escape, Android's back button, a
/// tap on the barrier and a drag to its edge close it; with Reduce Motion it
/// fades. On a folding screen held like a book it stays in the half at its edge.
///
/// ```dart
/// RawSideSheetRoute<void>(
///   builder: (context, sheet) => const SizedBox(width: 320),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawSideSheetRoute<T> extends PopupRoute<T> with RawRouteCloseRequests<T> {
  /// A sheet with the panel that [builder] draws.
  RawSideSheetRoute({
    required this.builder,
    this.edge = RawSheetEdge.end,
    this.width = 360,
    this.minGap = 56,
    Color barrierColor = const Color(0x66000000),
    this.barrierBuilder,
    String? barrierLabel,
    bool barrierDismissible = true,
    this.dragToClose = true,
    this.semanticLabel,
    this.motion,
    this.closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.closeDampingRatio,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.closeStiffness,
    this.onOpenChangeRequested,
    super.settings,
  }) : _scrim = barrierColor,
       _givenBarrierLabel = barrierLabel,
       _dismissOnBarrier = barrierDismissible;

  /// How it opens, settles and closes; with Reduce Motion it fades. Null is
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 700)`, or the old
  /// [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration, unless it is
  /// [RawTimedMotion.exact].
  final RawMotion? motion;

  /// How it closes; null uses [motion], or the old [closeDampingRatio] and
  /// [closeStiffness].
  final RawMotion? closeMotion;

  /// The spring's damping ratio. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  /// The damping ratio of the closing spring; null uses [dampingRatio]. Use
  /// [closeMotion].
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeDampingRatio;

  /// The stiffness of the closing spring; null uses [stiffness]. Use
  /// [closeMotion].
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeStiffness;

  /// Builds the panel.
  final Widget Function(BuildContext context, RawSideSheetDetails sheet)
  builder;

  /// The edge it comes from.
  final RawSheetEdge edge;

  /// The panel's width; narrower on a small screen, to leave [minGap].
  final double width;

  /// The least space left beside the panel.
  final double minGap;

  /// Whether a drag to its edge closes it.
  final bool dragToClose;

  /// The sheet's name for a screen reader; null uses its title, which is its
  /// first `Semantics` with `header`, or else
  /// [RawWidgetsLocalizations.dialogLabel].
  final String? semanticLabel;

  /// Draws the barrier in place of its colour; null uses the colour.
  final RawBarrierBuilder? barrierBuilder;

  /// Asked before the user closes it; return false to refuse, and a dragged
  /// sheet springs back. Null allows everything. `Navigator.pop` doesn't ask.
  ///
  /// A `PopScope` in the sheet is asked first, but not for a drag.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  RawOpenChangeRequestCallback? get closeRequest => onOpenChangeRequested;

  final Color _scrim;
  final bool _dismissOnBarrier;
  final ValueNotifier<double?> _drag = ValueNotifier(null);
  final GestureFocus _gestureFocus = GestureFocus();
  final TakenPointer _finger = TakenPointer();
  late final RouteSpring _spring = RouteSpring(
    motion: motion,
    closeMotion: closeMotion,
    dampingRatio: dampingRatio,
    stiffness: stiffness,
    closeDampingRatio: closeDampingRatio,
    closeStiffness: closeStiffness,
  );

  final String? _givenBarrierLabel;

  /// The barrier's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.sideSheetBarrierLabel].
  @override
  String? get barrierLabel {
    final context = navigator?.context;
    return _givenBarrierLabel ??
        (context == null
            ? null
            : RawWidgetsLocalizations.of(context).sideSheetBarrierLabel);
  }

  /// The barrier's colour; null when [barrierBuilder] draws it.
  @override
  Color? get barrierColor => barrierBuilder == null ? _scrim : null;

  // What the panel covers of the barrier, from its side of the screen: a
  // screen reader outlines the barrier beside it, where a tap reaches it.
  final ValueNotifier<EdgeInsets> _barrierClip = ValueNotifier(EdgeInsets.zero);

  @override
  Widget buildModalBarrier() {
    final barrier = clippedModalBarrier(
      this,
      _barrierClip,
      onDismiss: () => requestClose(RawOpenChangeReason.outsidePress),
    );
    final paint = barrierBuilder;
    return paint == null ? barrier : paintedBarrier(paint, animation!, barrier);
  }

  @override
  bool get barrierDismissible => _dismissOnBarrier;

  /// Keeps Tab inside: from the last control it goes to the first.
  @override
  TraversalEdgeBehavior get traversalEdgeBehavior =>
      TraversalEdgeBehavior.closedLoop;

  /// Not the real duration, which [motion] decides.
  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  void install() {
    super.install();
    _spring.attach(controller!);
  }

  /// The spring that opens or closes it.
  @override
  Simulation createSimulation({required bool forward}) =>
      _spring.simulation(navigator!.context, to: forward ? 1 : 0);

  @override
  void didComplete(T? result) {
    _gone = true;
    super.didComplete(result);
  }

  @override
  void dispose() {
    if (_drag.value != null) stopGestureLater(navigator);
    _drag.dispose();
    _barrierClip.dispose();
    super.dispose();
  }

  // Popped or taken away: it is on its way out, or out, and a finger still on
  // it moves it no more.
  bool _gone = false;

  void _dragStart() {
    if (_drag.value != null || !isCurrent) return;
    // The finger takes the panel from where it is drawn, even part way
    // through opening.
    controller!.stop();
    _drag.value = 0;
    // A user gesture takes the focus out of the route; let go open, the
    // route has it back.
    _gestureFocus.hold(this);
    navigator?.didStartUserGesture();
  }

  // [delta]: the drag toward the edge, in sheet widths.
  void _dragUpdate(double delta) {
    if (_drag.value == null || _gone) return;
    final c = controller!;
    c.value -= delta;
    _drag.value = 1 - c.value;
  }

  // [fling]: the speed toward the edge, in sheet widths a second.
  void _dragEnd(double fling, {bool settle = false}) {
    // A pointer that never became a drag (a tap on the sheet's content)
    // ends in a cancel: nothing moved and no user gesture was started.
    if (_drag.value == null) return;
    _drag.value = null;
    // Closed under the finger (Back, the app): the pop took the finger away.
    if (_gone) {
      navigator?.didStopUserGesture();
      return;
    }
    // Thrown far enough to close, unless asked first and refused. Under a
    // route that came over it meanwhile it stays: that one is on top.
    final close =
        !settle &&
        isCurrent &&
        (fling > 1 || (fling > -1 && controller!.value < 2 / 3)) &&
        allowsClose(RawOpenChangeReason.drag);
    // It settles from where it was let go, on the spring, at the drag's
    // speed (sheet widths a second toward open).
    if (close) {
      _spring.carry = -fling;
      navigator?.pop();
      _spring.carry = null;
    } else {
      _spring.settle(navigator!.context, 1, velocity: -fling);
    }
    navigator?.didStopUserGesture();
  }

  double _panelWidth(BuildContext context) {
    final room = _partOf(context).width;
    return width.clamp(0.0, (room - minGap).clamp(0.0, room));
  }

  Rect _partOf(BuildContext context) => screenPartOf(
    context,
    toward: _side(context) == AxisDirection.left
        ? Alignment.topLeft
        : Alignment.topRight,
  );

  AxisDirection _side(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final left = (edge == RawSheetEdge.start) != rtl;
    return left ? AxisDirection.left : AxisDirection.right;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final side = _side(context);
    final w = _panelWidth(context);
    final part = _partOf(context);
    final round = roundPart(part, MediaQuery.sizeOf(context));
    _barrierClip.value = side == AxisDirection.left
        ? EdgeInsets.only(left: w)
        : EdgeInsets.only(right: w);
    final panel = Align(
      alignment: side == AxisDirection.left
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: SizedBox(
        width: w,
        height: double.infinity,
        child: PageNode(
          label: semanticLabel,
          fallbackLabel: RawWidgetsLocalizations.of(context).dialogLabel,
          child: _DragToClose(
            route: this,
            enabled: dragToClose,
            side: side,
            width: w,
            child: escapeCloses(
              context,
              onEscape: () => requestClose(RawOpenChangeReason.escape),
              ValueListenableBuilder<double?>(
                valueListenable: _drag,
                builder: (context, drag, _) => builder(
                  context,
                  RawSideSheetDetails(
                    side: side,
                    animation: animation,
                    dragging: drag != null,
                    close: () => requestClose(RawOpenChangeReason.close),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // It stands on the shell's navigation bar the nearest toaster keeps
    // clear (not on a page's foot, which it covers); the bar takes the
    // bottom inset under it. A keyboard comes up over the bar.
    final standing = Builder(
      builder: (context) {
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        return RawAboveKeyboard(
          child: KeptFloorBuilder(
            route: this,
            builder: (context, floor) {
              final under = math.max(0.0, floor - round.bottom - keyboard);
              return Padding(
                padding: EdgeInsets.only(bottom: under),
                child: MediaQuery(
                  data: KeptFloorBuilder.standingOn(
                    MediaQuery.of(context),
                    under,
                  ),
                  child: panel,
                ),
              );
            },
          ),
        );
      },
    );
    return Padding(
      padding: round,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).removeDisplayFeatures(part),
          child: standing,
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (rawReduceMotionOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    // The page is the screen's width; the panel moves its own, so a finger
    // and the panel move together.
    final screen = MediaQuery.sizeOf(context).width;
    final panel = screen == 0 ? 1.0 : _panelWidth(context) / screen;
    final from = (_side(context) == AxisDirection.left ? -1.0 : 1.0) * panel;
    // The spring is the curve: the panel is where the route's value says, and
    // its shadow leaves the window with it.
    return SlideTransition(
      position: animation.drive(
        Animatable.fromCallback((t) {
          final further = screen == 0 ? 0.0 : rawShadowWay(t) / screen;
          return Offset(from * (1 - t) + from.sign * further, 0);
        }),
      ),
      child: child,
    );
  }
}

// A drag toward the sheet's edge moves it with the finger; past a third of
// its width or a fling, it closes, else it goes back.
class _DragToClose extends StatelessWidget {
  const _DragToClose({
    required this.route,
    required this.enabled,
    required this.side,
    required this.width,
    required this.child,
  });

  final RawSideSheetRoute<Object?> route;
  final bool enabled;
  final AxisDirection side;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final sign = side == AxisDirection.left ? -1.0 : 1.0;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) => route._dragStart(),
      onHorizontalDragUpdate: (d) =>
          route._dragUpdate(d.primaryDelta! * sign / width),
      // A call that takes the finger closes nothing.
      onHorizontalDragEnd: (d) => route._finger.isTaken
          ? route._dragEnd(0, settle: true)
          : route._dragEnd(d.primaryVelocity! * sign / width),
      onHorizontalDragCancel: () => route._dragEnd(0, settle: true),
      child: route._finger.listen(child),
    );
  }
}
