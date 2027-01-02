/// A guided tour of a screen, step by step ([RawTour]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'internal/announce.dart';
import 'internal/overlay_order.dart';
import 'internal/screen_part.dart';
import 'internal/way_left.dart';
import 'localizations.dart';
import 'motion.dart';

/// A step of a [RawTour]: a widget to point at, and where the card with the
/// text goes.
///
/// {@category Overlays}
@immutable
class RawTourStep {
  /// A step for the widget with the key [target].
  const RawTourStep({
    this.target,
    this.semanticLabel,
    this.placement = const RawPopoverPlacement(
      align: RawPopoverAlign.center,
      gap: 12,
      matchAnchorWidth: false,
    ),
    this.padding = const EdgeInsets.all(8),
    this.radius = 8,
    this.targetInteractive = false,
  });

  /// The key of the widget to point at; null shows the card in the middle of
  /// the screen.
  final GlobalKey? target;

  /// The title of the step, for a screen reader; null reads only the number of
  /// the step.
  final String? semanticLabel;

  /// Where the card goes beside the target. It moves to the other side if it
  /// doesn't fit.
  final RawPopoverPlacement placement;

  /// The space between the target and the edge of the light area round it.
  final EdgeInsets padding;

  /// The corner radius of the light area.
  final double radius;

  /// Whether the target can be used during the step, such as when the step asks
  /// people to press it.
  final bool targetInteractive;
}

/// What [RawTour.cardBuilder] gets to build the card of a step.
///
/// {@category Overlays}
@immutable
class RawTourDetails {
  /// Made by the [RawTour].
  const RawTourDetails({
    required this.step,
    required this.count,
    required this.stepLabel,
    required this.next,
    required this.back,
    required this.skip,
    required this.targetRect,
    required this.side,
    this.animation = kAlwaysCompleteAnimation,
  });

  /// The number of the step, from 0.
  final int step;

  /// The number of steps.
  final int count;

  /// The text "Step 2 of 5", in the app's language.
  final String stepLabel;

  /// Goes to the next step, or finishes the tour on the last one.
  final VoidCallback next;

  /// Goes to the step before; null on the first one.
  final VoidCallback? back;

  /// Ends the tour.
  final VoidCallback skip;

  /// The light area round the target; null if the step has no target.
  final Rect? targetRect;

  /// The side of the target the card is on, such as for an arrow; null if the
  /// step has no target.
  final RawPopoverSide? side;

  /// From 0 to 1 as the tour appears, and back to 0 as it ends. Animate the
  /// card with it if you give the tour a [RawTour.motion]; without one the card
  /// fades by itself.
  final Animation<double> animation;

  /// Whether this is the first step.
  bool get isFirst => step == 0;

  /// Whether this is the last step.
  bool get isLast => step == count - 1;
}

/// Builds the card of a step.
///
/// {@category Overlays}
typedef RawTourCardBuilder = Widget Function(
  BuildContext context,
  RawTourDetails details,
);

/// Builds the dark area round [hole], the light area of the target; [hole] is
/// null if the step has no target.
///
/// {@category Overlays}
typedef RawTourBarrierBuilder = Widget Function(
  BuildContext context,
  Rect? hole,
  double radius,
);

/// A guided tour: it darkens the screen except for one widget at a time, and
/// shows a card with a text beside that widget.
///
/// Give each widget a [GlobalKey], and set [step] to 0 to start and to null to
/// end. Rebuild with the new step in [onStepChanged].
///
/// The tour scrolls to a widget that is out of view. In a lazy list, first
/// scroll to it yourself, so that the widget exists. Escape ends the tour, and
/// Tab stays in the card.
///
/// ```dart
/// RawTour(
///   steps: const [RawTourStep(semanticLabel: 'Welcome')],
///   step: 0,
///   onStepChanged: (step) {},
///   cardBuilder: (context, tour) => Text(tour.stepLabel),
///   child: const SizedBox(),
/// )
/// ```
///
/// {@category Overlays}
class RawTour extends StatefulWidget {
  /// A tour with [steps] over [child].
  const RawTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.cardBuilder,
    required this.child,
    this.barrierBuilder,
    this.motion,
    this.closeMotion,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<RawTourStep> steps;

  /// The step that shows, from 0; null shows no tour.
  final int? step;

  /// Called with the step to go to, or with null when the tour ends. Rebuild
  /// with it as [step].
  final ValueChanged<int?> onStepChanged;

  /// Called when the tour ends after the last step, before [onStepChanged].
  final VoidCallback? onFinish;

  /// Called when the tour is ended early, before [onStepChanged].
  final VoidCallback? onSkip;

  /// Builds the card of a step.
  final RawTourCardBuilder cardBuilder;

  /// Builds the dark area; null uses a [RawTourBarrier].
  final RawTourBarrierBuilder? barrierBuilder;

  /// How the tour appears and ends; null fades it in and out. If you set it,
  /// only the dark area fades by itself: animate the card with
  /// [RawTourDetails.animation].
  final RawMotion? motion;

  /// How the tour ends; null uses [motion].
  final RawMotion? closeMotion;

  /// The screen with the widgets.
  final Widget child;

  @override
  State<RawTour> createState() => _RawTourState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback>.has('onSkip', onSkip))
      ..add(
        ObjectFlagProperty<RawTourCardBuilder>.has('cardBuilder', cardBuilder),
      )
      ..add(
        ObjectFlagProperty<RawTourBarrierBuilder>.has(
          'barrierBuilder',
          barrierBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      );
  }
}

class _RawTourState extends State<RawTour> with TickerProviderStateMixin {
  final OverlayPortalController _portal = OverlayPortalController();
  // The tour coming, and going as it ends.
  late final AnimationController _seen;
  // Its going, while it ends.
  RawWayLeft? _left;
  // What shows, as it was built last: a tour that ends fades out as this.
  Widget? _layers;
  // From one step to the next: the spotlight and the card go over together.
  late final AnimationController _way;
  late final CurvedAnimation _along;
  // Where each was as it set out, and where the card was last laid.
  Rect? _holeFrom;
  Offset? _cardFrom;
  Offset? _cardAt;
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'RawTour card');
  final GlobalKey _card = GlobalKey(debugLabel: 'RawTour card');
  FocusNode? _before;
  Rect? _target;
  bool _checking = false;
  // The step has changed, and its target is not measured yet: all stands as it
  // did.
  bool _changes = false;

  int? get _step {
    final s = widget.step;
    return s == null || s < 0 || s >= widget.steps.length ? null : s;
  }

  @override
  void initState() {
    super.initState();
    _way = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1,
    );
    _along = CurvedAnimation(parent: _way, curve: Curves.easeInOut);
    _seen = AnimationController.unbounded(vsync: this)
      ..addListener(_letGo)
      ..addStatusListener((status) {
        if (status.isDismissed && _step == null) _gone();
      });
    if (_step != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _opened(null));
    }
  }

  @override
  void didUpdateWidget(RawTour oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.step;
    if (widget.step != old) {
      _changes = true;
      SchedulerBinding.instance.addPostFrameCallback((_) => _opened(old));
    }
  }

  // In a hidden tab nothing moves: a tour that ends there would stay.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (TickerMode.valuesOf(context).enabled || !_seen.isAnimating) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _seen.value = _step == null ? 0 : 1;
    });
  }

  @override
  void dispose() {
    _along.dispose();
    _way.dispose();
    _seen.dispose();
    _scope.dispose();
    super.dispose();
  }

  // The spotlight now: on its way to the target, or round it, wherever the
  // target scrolls to.
  Rect? get _hole {
    final from = _holeFrom, to = _target;
    return from == null || to == null ? to : Rect.lerp(from, to, _along.value);
  }

  // Brings the tour in (1) or takes it away (0), from where it is: at once
  // with motion off, and in a hidden tab.
  void _bring(double target) {
    // From step to step.
    if (target == 1 && _seen.value == 1 && !_seen.isAnimating) return;
    final policy = RawMotionPolicy.of(context);
    final motion = target == 0
        ? widget.closeMotion ?? widget.motion
        : widget.motion;
    if (motion is RawNoMotion ||
        policy.mode == RawMotionMode.off ||
        !TickerMode.valuesOf(context).enabled) {
      _seen.value = target;
      if (target == 0) _gone();
      return;
    }
    final simulation = policy.simulationOf(
      motion ?? const RawMotion.timed(duration: Duration(milliseconds: 150)),
      from: _seen.value,
      to: target,
      velocity: _seen.velocity,
      // Under reduced motion a short fade, whatever the look's own.
      effects: motion == null || policy.reduceMotion,
    );
    _left = target == 0 ? RawWayLeft(simulation, presence: _seen.value) : null;
    target == 0
        ? _seen.animateBackWith(simulation)
        : _seen.animateWith(simulation);
  }

  // Ending: once nothing more can be seen of its going, it is gone. It doesn't
  // stand there until its spring has ended.
  void _letGo() {
    final elapsed = _seen.lastElapsedDuration;
    if (elapsed == null ||
        !(_left?.isOver(
              _scope.context?.findRenderObject(),
              presence: _seen.value,
              elapsed: elapsed,
            ) ??
            false)) {
      return;
    }
    _seen.value = 0;
    _gone();
  }

  // The tour has ended, and faded out.
  void _gone() {
    _left = null;
    if (_portal.isShowing) _portal.hide();
    _holeFrom = _target = _cardFrom = _cardAt = _layers = null;
  }

  // The step changed from [old]: open, move or close.
  void _opened(int? old) {
    if (!mounted) return;
    _changes = false;
    final step = _step;
    if (step == null) {
      _portal.isShowing ? _bring(0) : _gone();
      final before = _before;
      _before = null;
      if (before != null && before.context != null && before.canRequestFocus) {
        before.requestFocus();
      }
      return;
    }
    final glides =
        _portal.isShowing &&
        RawMotionPolicy.of(context).mode == RawMotionMode.full;
    _before ??= FocusManager.instance.primaryFocus;
    if (!_portal.isShowing) _portal.show();
    _bring(1);
    _holeFrom = glides ? _hole : null;
    _cardFrom = glides ? _cardAt : null;
    _target = _measure();
    glides ? _way.forward(from: 0) : _way.value = 1;
    setState(() {});
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _step != step) return;
      // Once the card has its size.
      _reveal(step);
      // Into the card: a control that asked for autofocus keeps it (its
      // request lands just after this frame, so this waits for it), as does
      // the control that moved the tour on; else the card's first control.
      scheduleMicrotask(() {
        if (!mounted || _step != step) return;
        final primary = FocusManager.instance.primaryFocus;
        final inside =
            primary != null &&
            primary != _scope &&
            primary.ancestors.contains(_scope);
        if (!inside) {
          final first = ReadingOrderTraversalPolicy().findFirstFocus(_scope);
          (first ?? _scope).requestFocus();
        }
      });
      final l = RawWidgetsLocalizations.of(context);
      final label = l.tourStepLabel(step + 1, widget.steps.length);
      rawAnnounce(
        context,
        [?widget.steps[step].semanticLabel, label].join(l.listSeparator),
      );
    });
  }

  // Scrolls the step's target to the middle of the scrollables round it,
  // only when it or its card is cut off where it stands: the target past the
  // edge of a scrollable, or the card, with no room beside it, over the
  // spotlight. A target and card in full view stay where they are.
  void _reveal(int step) {
    final target = widget.steps[step].target?.currentContext;
    if (target == null || !target.mounted) return;
    if (_inView(target) && !_cardCovers(step)) return;
    final glide = RawMotionPolicy.of(context).mode == RawMotionMode.full;
    final duration = glide ? const Duration(milliseconds: 300) : Duration.zero;
    Scrollable.ensureVisible(
      target,
      alignment: 0.5,
      duration: duration,
      curve: Curves.easeInOut,
    );
  }

  // Whether [target] is whole inside each scrollable round it, along the
  // way that one scrolls.
  static bool _inView(BuildContext target) {
    final box = target.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    // Half a pixel either way for rounding.
    const slack = 0.5;
    for (
      var scrollable = Scrollable.maybeOf(target);
      scrollable != null;
      scrollable = Scrollable.maybeOf(scrollable.context)
    ) {
      final viewport = scrollable.context.findRenderObject();
      if (viewport is! RenderBox || !viewport.hasSize) return false;
      final view = MatrixUtils.transformRect(
        viewport.getTransformTo(null),
        Offset.zero & viewport.size,
      );
      final inside = switch (scrollable.position.axis) {
        Axis.vertical =>
          rect.top >= view.top - slack && rect.bottom <= view.bottom + slack,
        Axis.horizontal =>
          rect.left >= view.left - slack && rect.right <= view.right + slack,
      };
      if (!inside) return false;
    }
    return true;
  }

  // Where the card of [target] can stand in an overlay of [size]. On a folding
  // phone it is one half: the target's, or without one that of a dialog.
  Rect _roomFor(Rect? target, BuildContext context, Size size) {
    final direction = Directionality.of(context);
    final start = direction == TextDirection.rtl ? size.width : 0.0;
    return screenHalfOf(
          target ?? Rect.fromLTWH(start, 0, 0, 0),
          overlay: Overlay.maybeOf(context)?.context.findRenderObject(),
          view: MediaQuery.maybeOf(context),
          textDirection: direction,
        ) ??
        Offset.zero & size;
  }

  // Whether the step's card, laid beside the target where it stands, finds
  // no room and lies over the spotlight.
  bool _cardCovers(int step) {
    final hole = _measure();
    final card = _card.currentContext?.findRenderObject();
    final overlay = Overlay.maybeOf(context)?.context.findRenderObject();
    if (hole == null ||
        card is! RenderBox ||
        !card.hasSize ||
        overlay is! RenderBox ||
        !overlay.hasSize) {
      return false;
    }
    final placement = widget.steps[step].placement;
    final direction = Directionality.of(context);
    final size = overlay.size;
    final room = _roomFor(hole, context, size);
    final at = _CardLayout(
      target: hole,
      side: _sideFor(placement, hole, room, direction),
      room: room,
      placement: placement,
      direction: direction,
    ).getPositionForChild(size, card.size);
    return (at & card.size).overlaps(hole);
  }

  // The target's rect in the overlay, padding included.
  Rect? _measure() {
    final step = _step;
    if (step == null) return null;
    final s = widget.steps[step];
    final box = s.target?.currentContext?.findRenderObject();
    final overlay = Overlay.maybeOf(context)?.context.findRenderObject();
    if (box is! RenderBox ||
        !box.attached ||
        !box.hasSize ||
        overlay is! RenderBox ||
        !overlay.hasSize) {
      return null;
    }
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(overlay),
      Offset.zero & box.size,
    );
    return s.padding.inflateRect(rect);
  }

  // After each frame while a step shows: follow the target if it moved (a
  // scroll, a resize, or the page moving by itself as a font or a picture
  // arrives late). The check re-arms itself for the next frame until the step
  // closes; it never asks for a frame of its own.
  void _follow() {
    if (_checking) return;
    _checking = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _checking = false;
      if (!mounted || _step == null) return;
      final now = _changes ? _target : _measure();
      if (now != _target) setState(() => _target = now);
      _follow();
    });
  }

  void _go(int? step) => widget.onStepChanged(step);

  void _skip() {
    widget.onSkip?.call();
    _go(null);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _skip();
    return KeyEventResult.handled;
  }

  // The tour; ended, it goes as it stood, and the page has the pointers, the
  // focus and the screen reader back at once.
  Widget _overlay(BuildContext context) {
    final step = _step;
    if (step != null) _layers = _layersOf(context, step);
    return IgnorePointer(
      ignoring: step == null,
      child: ExcludeSemantics(
        excluding: step == null,
        child: ExcludeFocus(
          excluding: step == null,
          child: _layers ?? const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _layersOf(BuildContext context, int step) {
    _follow();
    final s = widget.steps[step];
    final count = widget.steps.length;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final target = _target;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final room = _roomFor(target, context, size);
        final side = target == null
            ? null
            : _sideFor(s.placement, target, room, direction);
        final details = RawTourDetails(
          step: step,
          count: count,
          stepLabel: l.tourStepLabel(step + 1, count),
          next: () {
            if (step == count - 1) {
              widget.onFinish?.call();
              _go(null);
            } else {
              _go(step + 1);
            }
          },
          back: step == 0 ? null : () => _go(step - 1),
          skip: _skip,
          targetRect: target,
          side: side,
          animation: _seen,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: FadeTransition(
                opacity: _seen,
                child: AnimatedBuilder(
                  animation: _along,
                  builder: (context, _) {
                    final hole = _hole;
                    return _Barrier(
                      hole: s.targetInteractive ? hole : null,
                      child: ExcludeSemantics(
                        child:
                            widget.barrierBuilder?.call(
                              context,
                              hole,
                              s.radius,
                            ) ??
                            RawTourBarrier(hole: hole, radius: s.radius),
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _CardLayout(
                  target: target,
                  side: side,
                  room: room,
                  placement: s.placement,
                  direction: direction,
                  from: _changes ? _cardAt : _cardFrom,
                  along: _changes ? kAlwaysDismissedAnimation : _along,
                  onPlaced: (at) => _cardAt = at,
                ),
                child: FocusScope(
                  node: _scope,
                  onKeyEvent: _key,
                  child: Semantics(
                    container: true,
                    scopesRoute: true,
                    namesRoute: true,
                    explicitChildNodes: true,
                    label: [
                      ?s.semanticLabel,
                      details.stepLabel,
                    ].join(l.listSeparator),
                    child: KeyedSubtree(
                      key: _card,
                      child: widget.motion == null
                          ? FadeTransition(
                              opacity: _seen,
                              child: widget.cardBuilder(context, details),
                            )
                          : widget.cardBuilder(context, details),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: (_) {
          if (_step != null) _follow();
          return false;
        },
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (context) =>
              HeardWhenMoved(child: _overlay(context)),
          // The screen behind the card is hidden from a screen reader while
          // the tour shows, as behind a dialog.
          child: ExcludeSemantics(
            excluding: _step != null,
            child: widget.child,
          ),
        ),
      );
}

RawPopoverSide _sideFor(
  RawPopoverPlacement placement,
  Rect target,
  Rect bounds,
  TextDirection direction,
) {
  final side = placement.side;
  double room(RawPopoverSide s) {
    final rtl = direction == TextDirection.rtl;
    return switch (s) {
          RawPopoverSide.below => bounds.bottom - target.bottom,
          RawPopoverSide.above => target.top - bounds.top,
          RawPopoverSide.start when !rtl => target.left - bounds.left,
          RawPopoverSide.end when rtl => target.left - bounds.left,
          _ => bounds.right - target.right,
        } -
        placement.gap -
        placement.margin;
  }

  if (!placement.flip || room(side) >= placement.preferredExtent) return side;
  final other = side.opposite;
  return room(other) > room(side) ? other : side;
}

class _CardLayout extends SingleChildLayoutDelegate {
  _CardLayout({
    required this.target,
    required this.side,
    required this.room,
    required this.placement,
    required this.direction,
    this.from,
    this.along,
    this.onPlaced,
  }) : super(relayout: along);

  /// Where the card starts to move from; null doesn't move it.
  final Offset? from;
  final Animation<double>? along;

  /// Called with the place of the card.
  final ValueChanged<Offset>? onPlaced;

  final Rect? target;
  final RawPopoverSide? side;
  final Rect room;
  final RawPopoverPlacement placement;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final m = placement.margin;
    return BoxConstraints(
      maxWidth: math.max(0, math.min(placement.maxWidth, room.width - 2 * m)),
      maxHeight: math.max(0, room.height - 2 * m),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final from = this.from;
    final to = _placeOf(child);
    final at = from == null ? to : Offset.lerp(from, to, along?.value ?? 1)!;
    onPlaced?.call(at);
    return at;
  }

  Offset _placeOf(Size child) {
    final m = placement.margin;
    final left = room.left + m;
    final top = room.top + m;
    double clampX(double x) =>
        x.clamp(left, math.max(left, room.right - child.width - m));
    double clampY(double y) =>
        y.clamp(top, math.max(top, room.bottom - child.height - m));
    final t = target;
    final s = side;
    if (t == null || s == null) {
      return room.center - child.center(Offset.zero);
    }
    final rtl = direction == TextDirection.rtl;
    final gap = placement.gap;
    // Along the side: lined up from the reading start.
    double alongX() => switch ((placement.align, rtl)) {
      (RawPopoverAlign.start, false) || (RawPopoverAlign.end, true) => t.left,
      (RawPopoverAlign.end, false) ||
      (RawPopoverAlign.start, true) => t.right - child.width,
      (RawPopoverAlign.center, _) => t.center.dx - child.width / 2,
    };
    double alongY() => switch (placement.align) {
      RawPopoverAlign.start => t.top,
      RawPopoverAlign.end => t.bottom - child.height,
      RawPopoverAlign.center => t.center.dy - child.height / 2,
    };
    final onLeft = (s == RawPopoverSide.start) != rtl;
    return switch (s) {
      RawPopoverSide.below => Offset(clampX(alongX()), clampY(t.bottom + gap)),
      RawPopoverSide.above => Offset(
        clampX(alongX()),
        clampY(t.top - gap - child.height),
      ),
      RawPopoverSide.start || RawPopoverSide.end => Offset(
        clampX(onLeft ? t.left - gap - child.width : t.right + gap),
        clampY(alongY()),
      ),
    };
  }

  @override
  bool shouldRelayout(_CardLayout old) =>
      old.target != target ||
      old.side != side ||
      old.room != room ||
      old.placement != placement ||
      old.direction != direction ||
      old.from != from ||
      old.along != along;
}

// Holds every pointer but those inside [hole].
class _Barrier extends SingleChildRenderObjectWidget {
  const _Barrier({required this.hole, required super.child});

  final Rect? hole;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBarrier(hole);

  @override
  void updateRenderObject(BuildContext context, _RenderBarrier renderObject) {
    renderObject.hole = hole;
  }
}

class _RenderBarrier extends RenderProxyBox {
  _RenderBarrier(this.hole);

  Rect? hole;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final h = hole;
    if (h != null && h.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}

/// The default dark area of a [RawTour]: [color] everywhere except in [hole].
///
/// ```dart
/// const RawTourBarrier(hole: Rect.fromLTWH(16, 80, 120, 40))
/// ```
///
/// {@category Overlays}
class RawTourBarrier extends StatelessWidget {
  /// A dark area with a light [hole].
  const RawTourBarrier({
    super.key,
    required this.hole,
    this.radius = 8,
    this.color = const Color(0x80000000),
  });

  /// The light area; null darkens the whole screen.
  final Rect? hole;

  /// The corner radius of [hole].
  final double radius;

  /// The colour over the screen.
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _BarrierPainter(hole, radius, color),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Rect>('hole', hole))
      ..add(DoubleProperty('radius', radius, defaultValue: 8.0))
      ..add(
        ColorProperty('color', color, defaultValue: const Color(0x80000000)),
      );
  }
}

class _BarrierPainter extends CustomPainter {
  _BarrierPainter(this.hole, this.radius, this.color);

  final Rect? hole;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // The hole is a second contour of one even-odd path: a Path.combine
    // difference comes back uncut on the web (CanvasKit and skwasm).
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (hole case final h?) {
      path.addRRect(RRect.fromRectAndRadius(h, Radius.circular(radius)));
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BarrierPainter old) =>
      old.hole != hole || old.radius != radius || old.color != color;
}
