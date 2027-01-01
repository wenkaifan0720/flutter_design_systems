/// Turns the months of a calendar with a finger. Inside ui_core; not exported.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../motion.dart';
import '../platform.dart';
import 'taken_pointer.dart';

/// Where a calendar is between two months, while a finger pulls it and until it
/// rests.
class MonthTurn {
  /// Turns with [turn], and calls [changed] when [beside] changes.
  MonthTurn({
    required TickerProvider vsync,
    required this.canTurn,
    required this.turn,
    required this.changed,
  }) : at = AnimationController.unbounded(vsync: vsync);

  /// Whether there is a month after (1) or before (-1) the one shown.
  final bool Function(int way) canTurn;

  /// Shows the month after (1) or before (-1).
  final void Function(int way) turn;

  /// Called when [beside] changes.
  final VoidCallback changed;

  /// How wide a month is.
  double width = 0;

  /// How far it is pulled to the month after, at 1, or before, at -1.
  final AnimationController at;

  /// Which month is seen beside the one shown: the one after (1), the one
  /// before (-1) or none (0).
  int get beside => _beside;
  int _beside = 0;

  bool _turning = false;

  void _show(int way) {
    if (way == _beside) return;
    _beside = way;
    changed();
  }

  /// How many months a way of [dx] pixels is.
  double monthsOf(double dx, TextDirection direction) {
    if (width == 0) return 0;
    return direction == TextDirection.rtl ? dx / width : -dx / width;
  }

  /// A finger takes it, also while it still moves.
  void hold() => at.stop();

  /// The finger moves it on by [by] months.
  void pull(double by, {required bool gives}) {
    final to = (at.value + by).clamp(-1.0, 1.0);
    final way = to.sign.toInt();
    if (way == 0 || canTurn(way)) {
      at.value = to;
      _show(way);
      return;
    }
    // Past the last month it gives a little on Apple's systems.
    at.value = gives ? (at.value + by * 0.3).clamp(-0.25, 0.25) : 0;
    _show(0);
  }

  /// The finger lets it go at [speed] months a second. It turns when it was
  /// thrown or pulled more than half way.
  void letGo(double speed, {required bool thrown, required bool still}) {
    final from = at.value;
    final to = thrown
        ? (from * speed < 0 ? 0 : speed.sign.toInt())
        : from.abs() > 0.5
        ? from.sign.toInt()
        : 0;
    if (to != 0 && canTurn(to)) {
      _turning = true;
      turn(to);
      _turning = false;
      // The month that was shown is beside the new one now.
      at.value = from - to;
      _show(-to);
    }
    if (still) {
      rest();
      return;
    }
    at
        .animateWith(
          rawSpringSimulation(_spring, from: at.value, to: 0, velocity: speed),
        )
        .whenComplete(rest);
  }

  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 300,
  );

  /// It is still, with nothing beside.
  void rest() {
    if (_turning) return;
    at.value = 0;
    _show(0);
  }

  /// Stops for good.
  void dispose() => at.dispose();
}

/// The weeks of a month that a finger can pull aside, and those of the month
/// beside it.
class PulledWeeks extends StatefulWidget {
  /// The weeks of a month in [children], and then of the one beside it when
  /// there is one.
  const PulledWeeks({
    super.key,
    required this.turn,
    required this.enabled,
    this.trackpad = false,
    required this.children,
  });

  /// Where it is.
  final MonthTurn turn;

  /// Whether a finger can pull it.
  final bool enabled;

  /// Whether two fingers on a trackpad can, too.
  final bool trackpad;

  /// The weeks.
  final List<Widget> children;

  @override
  State<PulledWeeks> createState() => _PulledWeeksState();
}

class _PulledWeeksState extends State<PulledWeeks> {
  final TakenPointer _finger = TakenPointer();

  // A pull in a list that scrolls sideways is the list's.
  bool _isMine() {
    if (!widget.enabled) return false;
    var around = context.findAncestorStateOfType<ScrollableState>();
    while (around != null) {
      final position = around.position;
      if (position.axis == Axis.horizontal &&
          position.hasContentDimensions &&
          position.maxScrollExtent > position.minScrollExtent) {
        return false;
      }
      around = around.context.findAncestorStateOfType<ScrollableState>();
    }
    return true;
  }

  double _months(double dx) =>
      widget.turn.monthsOf(dx, Directionality.of(context));

  void _end(DragEndDetails details) {
    final speed = _finger.isTaken ? 0.0 : details.primaryVelocity ?? 0;
    widget.turn.letGo(
      _months(speed),
      thrown: speed.abs() > 300,
      still: rawReduceMotionOf(context),
    );
  }

  @override
  Widget build(BuildContext context) => _finger.listen(
    RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      gestures: {
        _MonthDrag: GestureRecognizerFactoryWithHandlers<_MonthDrag>(
          () => _MonthDrag(debugOwner: this),
          (drag) => drag
            ..isMine = _isMine
            ..supportedDevices = {
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
              PointerDeviceKind.invertedStylus,
              if (widget.trackpad) PointerDeviceKind.trackpad,
            }
            ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
            ..onStart = ((_) => widget.turn.hold())
            ..onUpdate = ((details) => widget.turn.pull(
              _months(details.primaryDelta ?? 0),
              gives: switch (RawPlatformScope.of(context)) {
                TargetPlatform.iOS || TargetPlatform.macOS => true,
                _ => false,
              },
            ))
            ..onEnd = _end,
        ),
      },
      child: _Weeks(
        turn: widget.turn,
        beside: widget.turn.beside,
        direction: Directionality.of(context),
        children: widget.children,
      ),
    ),
  );
}

// A finger's or a pen's drag. A mouse has the header's arrows.
class _MonthDrag extends HorizontalDragGestureRecognizer {
  _MonthDrag({super.debugOwner});

  ValueGetter<bool>? isMine;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      (isMine?.call() ?? true) && super.isPointerAllowed(event);
}

/// Gives a month a layer of its own while it moves, so that its days are not
/// painted again in each frame. A month that stands still has none: its text
/// stands on the page's pixels.
class MonthLayer extends SingleChildRenderObjectWidget {
  /// A month that moves when [isMoving].
  const MonthLayer({super.key, required this.isMoving, super.child});

  /// Whether it moves.
  final bool isMoving;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMonthLayer(isMoving);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderMonthLayer).isMoving = isMoving;
}

class _RenderMonthLayer extends RenderProxyBox {
  _RenderMonthLayer(this._isMoving);

  bool _isMoving;
  set isMoving(bool value) {
    if (value == _isMoving) return;
    _isMoving = value;
    markNeedsCompositingBitsUpdate();
  }

  @override
  bool get isRepaintBoundary => _isMoving;
}

class _Weeks extends MultiChildRenderObjectWidget {
  const _Weeks({
    required this.turn,
    required this.beside,
    required this.direction,
    required super.children,
  });

  final MonthTurn turn;
  final int beside;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWeeks(turn, beside, direction);

  @override
  void updateRenderObject(BuildContext context, _RenderWeeks renderObject) =>
      renderObject
        ..turn = turn
        ..beside = beside
        ..direction = direction;
}

class _WeeksData extends ContainerBoxParentData<RenderBox> {}

// Two months side by side, moved by the turn. The height goes from the one's to the
// other's, as not all have as many weeks.
class _RenderWeeks extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _WeeksData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _WeeksData> {
  _RenderWeeks(this._turn, this._beside, this._direction);

  // Room for a focus ring above and below while the sides are cut.
  static const double _ring = 5;

  Animation<double> get _at => _turn.at;

  MonthTurn _turn;
  set turn(MonthTurn value) {
    if (value == _turn) return;
    if (attached) {
      _at.removeListener(_moved);
      value.at.addListener(_moved);
    }
    _turn = value;
    markNeedsLayout();
  }

  int _beside;
  set beside(int value) {
    if (value == _beside) return;
    _beside = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  void _moved() {
    final shown = firstChild, other = lastChild;
    if (shown == null || !shown.hasSize || !other!.hasSize) return;
    if (shown.size.height != other.size.height) {
      markNeedsLayout();
      return;
    }
    _place();
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _at.addListener(_moved);
  }

  @override
  void detach() {
    _at.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _WeeksData) child.parentData = _WeeksData();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      firstChild?.getMinIntrinsicHeight(width) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      firstChild?.getMaxIntrinsicHeight(width) ?? 0;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      firstChild?.getDistanceToActualBaseline(baseline);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => firstChild?.getDryBaseline(constraints, baseline);

  Size _sizeOf(BoxConstraints constraints, Size Function(RenderBox) measure) {
    final shown = firstChild;
    if (shown == null) return constraints.smallest;
    final size = measure(shown);
    final other = childAfter(shown);
    if (other == null) return constraints.constrain(size);
    final height = lerpDouble(
      size.height,
      measure(other).height,
      math.min(1, _at.value.abs()),
    )!;
    return constraints.constrain(Size(size.width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeOf(constraints, (child) => child.getDryLayout(constraints));

  @override
  void performLayout() {
    size = _sizeOf(constraints, (child) {
      child.layout(constraints, parentUsesSize: true);
      return child.size;
    });
    _turn.width = size.width;
    _place();
  }

  void _place() {
    final way = _direction == TextDirection.rtl ? -size.width : size.width;
    var month = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      (child.parentData! as _WeeksData).offset = Offset(
        (month - _at.value) * way,
        0,
      );
      month = _beside;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _at.value == 0 ? null : _cut;

  Rect get _cut => Rect.fromLTRB(0, -_ring, size.width, size.height + _ring);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_at.value == 0) {
      _clip.layer = null;
      // The month beside is out of sight.
      if (firstChild case final shown?) {
        context.paintChild(shown, offset);
      }
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      _cut,
      defaultPaint,
      oldLayer: _clip.layer,
    );
  }
}
