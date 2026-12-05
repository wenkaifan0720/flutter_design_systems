/// A side sheet, headless: a modal route whose panel slides in from the
/// start or end edge, under a barrier. Focus moves into it and back to the
/// opener when it closes; Escape (wherever the focus is in it, and when its
/// barrier does not dismiss), a barrier tap and a drag toward its edge close
/// it; under Reduce Motion it fades instead of sliding.
library;

import 'package:flutter/widgets.dart';

import 'barrier.dart';
import 'internal/barrier_clip.dart';
import 'internal/gesture_focus.dart';
import 'internal/kept_clear.dart';
import 'internal/painted_barrier.dart';
import 'internal/route_requests.dart';
import 'internal/route_spring.dart';
import 'localizations.dart';
import 'motion.dart';
import 'open_request.dart';

/// Which edge a [RawSideSheetRoute] comes from.
///
/// {@category Overlays & routes}
enum RawSheetEdge {
  /// The reading start (left in English, right in Arabic).
  start,

  /// The reading end.
  end,
}

/// What a side sheet's panel gets to paint with.
///
/// {@category Overlays & routes}
@immutable
class RawSideSheetDetails {
  /// The sheet's info; the route makes it.
  const RawSideSheetDetails({
    required this.side,
    required this.animation,
    required this.dragging,
    required this.close,
  });

  /// The side it is on, resolved for the text direction
  /// ([AxisDirection.left] or [AxisDirection.right]).
  final AxisDirection side;

  /// Its presence, 0 (gone) to 1 (open), for a design system's own fades.
  final Animation<double> animation;

  /// Whether a finger is dragging it.
  final bool dragging;

  /// Closes it (its close button).
  final VoidCallback close;
}

/// A modal side sheet. Push it with `Navigator.push`; its panel is
/// [builder]'s, sized to [width] (at most the screen less [minGap]) and the
/// full height down to `RawAdaptiveShell`'s navigation bar where an app's
/// `RawToaster` keeps it clear, which stays whole under its barrier and
/// takes the bottom inset under it, as a bottom sheet stands on it. A
/// page's foot kept clear with `RawToasterKeepClear` is covered.
///
/// It opens, settles and closes on [motion], a spring by default, or
/// closes on its own [closeMotion], from wherever it is when it turns. A
/// drag moves it with the finger from
/// where it is drawn, and let go, it settles from there with the drag's
/// speed (back open, or closed past a third of its width or on a fling), so
/// no frame jumps.
///
/// ```dart
/// RawSideSheetRoute<void>(
///   builder: (context, sheet) => const SizedBox(width: 320),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawSideSheetRoute<T> extends PopupRoute<T> with RawRouteCloseRequests<T> {
  /// A sheet whose panel [builder] paints.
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

  /// How it opens, settles and closes: a spring ([RawMotion.spring]); a timed
  /// token or [RawMotion.none] runs as [RawMotionPolicy.springOf] gives it.
  /// Under Reduce Motion it fades on the effects spring instead. Null:
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 700)`, or the deprecated
  /// [dampingRatio] and [stiffness] when given.
  final RawMotion? motion;

  /// How it closes, for a design system whose page falls away on a motion of
  /// its own; null: [motion], or the deprecated [closeDampingRatio] and
  /// [closeStiffness] when given.
  final RawMotion? closeMotion;

  /// The spring's damping ratio (ζ): it opens and settles on it, and
  /// closes on it unless [closeDampingRatio] is given. Defaults to 1,
  /// critically damped.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness (k), and the close spring's unless
  /// [closeStiffness] is given. Defaults to 700.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  /// The close spring's damping ratio (ζ); null: [dampingRatio]. A design
  /// system whose sheet falls away on a spring of its own sets it with
  /// [closeStiffness].
  /// Deprecated: [closeMotion] holds it.
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeDampingRatio;

  /// The close spring's stiffness (k); null: [stiffness].
  /// Deprecated: [closeMotion] holds it.
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeStiffness;

  /// Paints the panel.
  final Widget Function(BuildContext context, RawSideSheetDetails sheet)
  builder;

  /// The edge it comes from.
  final RawSheetEdge edge;

  /// The panel's width.
  final double width;

  /// The least room left beside it on a narrow screen.
  final double minGap;

  /// Whether a drag toward its edge closes it.
  final bool dragToClose;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Paints the barrier in place of the barrier colour (a design system's own
  /// screen); null: the colour.
  final RawBarrierBuilder? barrierBuilder;

  /// Asked before a person closes it, with what asked: a drag toward its
  /// edge ([RawOpenChangeReason.drag]; refused, it settles open), Escape
  /// ([RawOpenChangeReason.escape]), a barrier tap
  /// ([RawOpenChangeReason.outsidePress]), Android's back
  /// ([RawOpenChangeReason.back]) and [RawSideSheetDetails.close]
  /// ([RawOpenChangeReason.close]). False refuses: it stays open. Null, the
  /// default: nothing is asked. As `RawModalRoute.onOpenChangeRequested`,
  /// a refusing `PopScope` answers first (a drag goes past it, as before).
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  RawOpenChangeRequestCallback? get closeRequest => onOpenChangeRequested;

  final Color _scrim;
  final bool _dismissOnBarrier;
  final ValueNotifier<double?> _drag = ValueNotifier(null);
  final GestureFocus _gestureFocus = GestureFocus();
  late final RouteSpring _spring = RouteSpring(
    motion: motion,
    closeMotion: closeMotion,
    dampingRatio: dampingRatio,
    stiffness: stiffness,
    closeDampingRatio: closeDampingRatio,
    closeStiffness: closeStiffness,
  );

  final String? _givenBarrierLabel;

  /// What a screen reader calls the barrier; null:
  /// [RawWidgetsLocalizations.sideSheetBarrierLabel].
  @override
  String? get barrierLabel {
    final context = navigator?.context;
    return _givenBarrierLabel ??
        (context == null
            ? null
            : RawWidgetsLocalizations.of(context).sideSheetBarrierLabel);
  }

  /// The barrier's colour; null while [barrierBuilder] paints it.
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
      onDismiss: asksBeforeClose
          ? () => requestClose(RawOpenChangeReason.outsidePress)
          : null,
    );
    final paint = barrierBuilder;
    return paint == null ? barrier : paintedBarrier(paint, animation!, barrier);
  }

  @override
  bool get barrierDismissible => _dismissOnBarrier;

  /// Nominal: the spring decides how long it takes ([createSimulation]).
  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  void install() {
    super.install();
    _spring.attach(controller!);
  }

  /// The spring from where the sheet is to open or gone, carrying a drag's
  /// speed.
  @override
  Simulation createSimulation({required bool forward}) =>
      _spring.simulation(navigator!.context, to: forward ? 1 : 0);

  @override
  void dispose() {
    _drag.dispose();
    _barrierClip.dispose();
    super.dispose();
  }

  void _dragStart() {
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
    // Thrown far enough to close, unless asked first and refused.
    final close =
        !settle &&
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
    final screen = MediaQuery.sizeOf(context).width;
    return width.clamp(0.0, (screen - minGap).clamp(0.0, screen));
  }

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
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: semanticLabel,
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
    // bottom inset under it.
    return KeptFloorBuilder(
      route: this,
      builder: (context, floor) => Padding(
        padding: EdgeInsets.only(bottom: floor),
        child: MediaQuery(
          data: KeptFloorBuilder.standingOn(MediaQuery.of(context), floor),
          child: panel,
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
    // The spring is the curve: the panel is where the route's value says.
    return SlideTransition(
      position: Tween(
        begin: Offset(from, 0),
        end: Offset.zero,
      ).animate(animation),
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
      onHorizontalDragEnd: (d) =>
          route._dragEnd(d.primaryVelocity! * sign / width),
      onHorizontalDragCancel: () => route._dragEnd(0, settle: true),
      child: child,
    );
  }
}
