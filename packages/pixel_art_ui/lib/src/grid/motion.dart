import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'grid.dart';

/// A curve in [count] equal steps, with nothing between them.
///
/// ```dart
/// CurvedAnimation(parent: controller, curve: const PixelSteps(4))
/// ```
///
/// {@category Motion}
@immutable
class PixelSteps extends Curve {
  /// A curve in [count] steps.
  const PixelSteps(this.count) : assert(count > 0);

  /// The number of steps.
  final int count;

  @override
  double transformInternal(double t) =>
      t >= 1 ? 1 : (t * count).floor() / count;

  @override
  bool operator ==(Object other) => other is PixelSteps && other.count == count;

  @override
  int get hashCode => count.hashCode;

  @override
  String toString() => 'PixelSteps($count)';
}

/// The timing of Pixel's animations: they change in steps, [framesPerSecond] of
/// them in a second. With Reduce Motion on, changes happen at once.
///
/// ```dart
/// final motion = PixelMotion.standard;
/// AnimationController(vsync: this, duration: motion.frames(4));
/// ```
///
/// {@category Motion}
@immutable
class PixelMotion with Diagnosticable {
  /// A timing of [framesPerSecond].
  const PixelMotion({this.framesPerSecond = 12}) : assert(framesPerSecond > 0);

  /// Pixel's own: 12 steps in a second.
  static const PixelMotion standard = PixelMotion();

  /// The steps in a second.
  final double framesPerSecond;

  /// The time that [count] steps take.
  Duration frames(int count) =>
      Duration(microseconds: (count * 1000000 / framesPerSecond).round());

  /// An animation in [count] steps, for the widgets of ui_core.
  RawMotion travel(int count) =>
      RawMotion.timed(duration: frames(count), curve: PixelSteps(count));

  /// Whether animations are off in [context], such as with Reduce Motion on.
  static bool reducedIn(BuildContext context) => rawReduceMotionOf(context);

  @override
  bool operator ==(Object other) =>
      other is PixelMotion && other.framesPerSecond == framesPerSecond;

  @override
  int get hashCode => framesPerSecond.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('framesPerSecond', framesPerSecond));
  }
}

/// Counts steps up to [frames] when [value] becomes true, and back to 0 when it
/// becomes false, for an animation of your own. With Reduce Motion on it jumps
/// to the end.
///
/// {@category Motion}
class PixelFrames extends StatefulWidget {
  /// Counts [frames] steps when [value] changes.
  const PixelFrames({
    super.key,
    required this.value,
    required this.frames,
    required this.builder,
    this.motion = PixelMotion.standard,
    this.heldAt,
  });

  /// The end it goes to: [frames] when true, 0 when false.
  final bool value;

  /// The number of steps.
  final int frames;

  /// The timing.
  final PixelMotion motion;

  /// Where a finger or a mouse holds it, from 0 to 1. Null when nothing holds it.
  final double? heldAt;

  /// Builds the content for a step, from 0 to [frames].
  final Widget Function(BuildContext context, int frame) builder;

  @override
  State<PixelFrames> createState() => _PixelFramesState();
}

class _PixelFramesState extends State<PixelFrames>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.motion.frames(widget.frames),
    value: widget.value ? 1 : 0,
  );

  @override
  void didUpdateWidget(PixelFrames oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.motion.frames(widget.frames);
    if (widget.heldAt case final at?) {
      _controller.value = at;
    } else if (oldWidget.value != widget.value || oldWidget.heldAt != null) {
      if (PixelMotion.reducedIn(context)) {
        _controller.value = widget.value ? 1 : 0;
      } else if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) =>
        widget.builder(context, (_controller.value * widget.frames).floor()),
  );
}

/// Shows only the first part of its child, for a menu or a sheet that opens in
/// steps.
///
/// The child keeps its full size; this widget is only as large as what shows.
///
/// {@category Motion}
class PixelReveal extends SingleChildRenderObjectWidget {
  /// Shows [fraction] of [child].
  const PixelReveal({
    super.key,
    required this.fraction,
    this.axis = Axis.vertical,
    super.child,
  });

  /// How much shows, from 0 to 1.
  final double fraction;

  /// The direction it opens in.
  final Axis axis;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderPixelReveal(fraction, axis, PixelGrid.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPixelReveal renderObject,
  ) {
    renderObject
      ..fraction = fraction
      ..axis = axis
      ..grid = PixelGrid.of(context);
  }
}

/// The render object of a [PixelReveal].
class RenderPixelReveal extends RenderProxyBox {
  /// Shows a part of its child.
  RenderPixelReveal(this._fraction, this._axis, this._grid);

  double _fraction;

  /// How much shows, from 0 to 1.
  set fraction(double value) {
    if (value == _fraction) return;
    _fraction = value;
    markNeedsLayout();
  }

  Axis _axis;

  /// The direction it opens in.
  set axis(Axis value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsLayout();
  }

  PixelGrid _grid;

  /// The grid; it opens by whole pixels of it.
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    final t = _fraction.clamp(0.0, 1.0);
    final room = _axis == Axis.vertical
        ? constraints.copyWith(minHeight: 0)
        : constraints.copyWith(minWidth: 0);
    box.layout(room, parentUsesSize: true);
    final full = box.size;
    // Whole art pixels: [PixelGrid.round] counts them.
    double cut(double extent) => t >= 1
        ? extent
        : (_grid.round(extent * t) * _grid.unit).clamp(0.0, extent).toDouble();
    size = constraints.constrain(
      _axis == Axis.vertical
          ? Size(full.width, cut(full.height))
          : Size(cut(full.width), full.height),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final box = child;
    if (box == null || size.isEmpty) return;
    if (size == box.size) {
      context.paintChild(box, offset);
      return;
    }
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) => context.paintChild(box, offset),
      oldLayer: layer as ClipRectLayer?,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      size.contains(position) && super.hitTest(result, position: position);
}

/// Turns every animation in [child] off while Reduce Motion is on, fades too.
/// [PixelHost] has one.
///
/// {@category Motion}
class PixelMotionScope extends StatelessWidget {
  /// Follows Reduce Motion in [child].
  const PixelMotionScope({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawMotionScope(
    mode: rawReduceMotionOf(context) ? RawMotionMode.off : RawMotionMode.full,
    child: child,
  );
}
