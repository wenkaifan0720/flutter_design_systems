/// An event of a schedule that is pressed a little beside it. Inside ui_core; not
/// exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets a press above or below [child] reach it, as if it were on its edge.
///
/// What is round it lets such a press through only where nothing else is drawn
/// later.
class ScheduleReach extends SingleChildRenderObjectWidget {
  /// Reaches [above] and [below] the child.
  const ScheduleReach({
    super.key,
    this.above = 0,
    this.below = 0,
    required super.child,
  });

  /// How far it reaches.
  final double above, below;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(above, below);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderReach)
      ..above = above
      ..below = below;
  }
}

class _RenderReach extends RenderProxyBox {
  _RenderReach(this.above, this.below);

  double above, below;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null || size.isEmpty) return false;
    if (size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    final isBeside =
        position.dx >= 0 &&
        position.dx < size.width &&
        position.dy >= -above &&
        position.dy < size.height + below;
    if (!isBeside) return false;
    final edge = Offset(position.dx, position.dy < 0 ? 0 : size.height - 0.01);
    // What is hit hears of the press where it is, and not of this edge.
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(edge),
      position: edge,
      hitTest: (result, _) => child.hitTest(result, position: edge),
    );
  }
}
