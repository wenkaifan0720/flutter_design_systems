import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawTapTargets;

/// Gives a low [child] the height a finger needs. What touches above or below it counts as at its edge, so that it still finds the place it is over.
class Reach extends SingleChildRenderObjectWidget {
  /// Creates it.
  const Reach({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(RawTapTargets.of(context).sizeOn().height);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReach).least = RawTapTargets.of(context)
          .sizeOn()
          .height;
}

class _RenderReach extends RenderShiftedBox {
  _RenderReach(this._least) : super(null);

  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  double _least;

  double _high(double child) => child < _least ? _least : child;

  // Where its height is given, the child has it.
  BoxConstraints _room(BoxConstraints constraints) => constraints.hasTightHeight
      ? constraints
      : constraints.copyWith(minHeight: 0);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _high(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _high(super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child?.getDryLayout(_room(constraints)) ?? Size.zero;
    return constraints.constrain(Size(size.width, _high(size.height)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(0, _least));
      return;
    }
    child.layout(_room(constraints), parentUsesSize: true);
    size = constraints.constrain(
      Size(child.size.width, _high(child.size.height)),
    );
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      (size.height - child.size.height) / 2,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    final at = (child.parentData! as BoxParentData).offset,
        inside = Offset(
          position.dx,
          (position.dy - at.dy).clamp(
            0,
            child.size.height - precisionErrorTolerance,
          ),
        );
    return result.addWithPaintOffset(
      offset: position - inside,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}

/// Lets a press from above or below a low [child] reach the last [width] points of it too, as far off as a finger or a pointer needs, without taking
/// room for that: a tag's cross. Past the edge of what holds the child, as of the [Wrap] it lies in, no press comes to it.
class EndReach extends SingleChildRenderObjectWidget {
  /// Creates it.
  const EndReach({super.key, required this.width, required Widget super.child});

  /// How wide what is pressed there is.
  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEndReach(
    width,
    RawTapTargets.of(context).sizeOn().height,
    Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEndReach)
        ..width = width
        ..least = RawTapTargets.of(context).sizeOn().height
        ..direction = Directionality.of(context);
}

class _RenderEndReach extends RenderProxyBox {
  _RenderEndReach(this.width, this.least, this.direction);

  double width, least;
  TextDirection direction;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (position.dy >= 0 && position.dy < size.height) {
      return super.hitTest(result, position: position);
    }
    final past = math.max((least - size.height) / 2, 0),
        across = switch (direction) {
          TextDirection.ltr => size.width - position.dx,
          TextDirection.rtl => position.dx,
        };
    if (position.dy < -past ||
        position.dy > size.height + past ||
        across > width) {
      return false;
    }
    final inside = Offset(position.dx, size.height / 2);
    return result.addWithPaintOffset(
      offset: position - inside,
      position: position,
      hitTest: (result, position) => super.hitTest(result, position: position),
    );
  }
}
