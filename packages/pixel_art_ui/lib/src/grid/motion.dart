import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'grid.dart';

/// A curve in [count] equal steps: a value holds still for a frame, then
/// jumps, as a sprite does. The last step lands at 1.
///
/// ```dart
/// CurvedAnimation(parent: controller, curve: const PixelSteps(4))
/// ```
///
/// {@category Motion}
@immutable
class PixelSteps extends Curve {
  /// [count] steps.
  const PixelSteps(this.count) : assert(count > 0);

  /// How many steps.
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

/// Pixel's motion: frame-based, at [framesPerSecond], every change a number
/// of whole frames with no easing and no fade. Reduce Motion lands each at
/// its end.
///
/// ```dart
/// final motion = PixelMotion.standard;
/// AnimationController(vsync: this, duration: motion.frames(4));
/// ```
///
/// {@category Motion}
@immutable
class PixelMotion with Diagnosticable {
  /// Motion at [framesPerSecond].
  const PixelMotion({this.framesPerSecond = 12}) : assert(framesPerSecond > 0);

  /// Twelve frames a second.
  static const PixelMotion standard = PixelMotion();

  /// The frames a second.
  final double framesPerSecond;

  /// [count] frames.
  Duration frames(int count) =>
      Duration(microseconds: (count * 1000000 / framesPerSecond).round());

  /// A ui_core motion token for a travel of [count] frames, in steps.
  RawMotion travel(int count) =>
      RawMotion.timed(duration: frames(count), curve: PixelSteps(count));

  /// Whether motion is off in [context] (Reduce Motion, or a motion scope).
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

/// Builds [builder] with the frame, from 0 up to [frames], of a stepped
/// travel toward [value] (0 at false, [frames] at true): a switch's thumb, a
/// press's sink. It lands at once under Reduce Motion.
///
/// {@category Motion}
class PixelFrames extends StatefulWidget {
  /// Steps toward [value] in [frames] frames of [motion].
  const PixelFrames({
    super.key,
    required this.value,
    required this.frames,
    required this.builder,
    this.motion = PixelMotion.standard,
  });

  /// The end it travels to.
  final bool value;

  /// The frames of a whole travel.
  final int frames;

  /// The motion it steps at.
  final PixelMotion motion;

  /// Builds the frame.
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
    if (oldWidget.value != widget.value) {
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

/// Shows the top [fraction] of [child] (from the start of [axis]), the cut
/// on a whole art pixel: a menu or a sheet unrolling in steps. [child] is
/// laid out in the room this box is given, at the size it has when fully
/// shown; this box takes the part shown.
///
/// {@category Motion}
class PixelReveal extends SingleChildRenderObjectWidget {
  /// The first [fraction] of [child].
  const PixelReveal({
    super.key,
    required this.fraction,
    this.axis = Axis.vertical,
    super.child,
  });

  /// How much shows, 0 to 1.
  final double fraction;

  /// The direction it unrolls in.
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

/// The render box of a [PixelReveal].
class RenderPixelReveal extends RenderProxyBox {
  /// Shows [_fraction] of its child along [_axis], cut on [_grid].
  RenderPixelReveal(this._fraction, this._axis, this._grid);

  double _fraction;

  /// How much shows, 0 to 1.
  set fraction(double value) {
    if (value == _fraction) return;
    _fraction = value;
    markNeedsLayout();
  }

  Axis _axis;

  /// The direction it unrolls in.
  set axis(Axis value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsLayout();
  }

  PixelGrid _grid;

  /// The grid the cut falls on.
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

/// Pixel's answer to Reduce Motion over [child]: when the reader asks for
/// it, every motion below lands at once (ui_core's [RawMotionMode.off]),
/// so nothing fades in its place.
///
/// {@category Motion}
class PixelMotionScope extends StatelessWidget {
  /// Pixel's motion over [child].
  const PixelMotionScope({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawMotionScope(
    mode: rawReduceMotionOf(context) ? RawMotionMode.off : RawMotionMode.full,
    child: child,
  );
}
