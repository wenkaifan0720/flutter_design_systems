import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays [child] out [by] wider on each side than the room it is given and
/// paints it that far out, so a row's state surface (its hover, focus and
/// press) stands round the row's content with room on every side while the
/// content stays on the keyline it had. Taps and the pointer reach the row
/// out there too.
class StateBleed extends SingleChildRenderObjectWidget {
  /// A row whose surface reaches [by] past each side of its slot.
  const StateBleed({super.key, required this.by, super.child})
    : assert(by >= 0);

  /// How far past each side the surface reaches.
  final double by;

  @override
  RenderStateBleed createRenderObject(BuildContext context) =>
      RenderStateBleed(by);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderStateBleed renderObject,
  ) => renderObject.by = by;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('by', by));
  }
}

/// The render object of a [StateBleed].
class RenderStateBleed extends RenderProxyBox {
  /// Bleeds its child [by] past each side.
  RenderStateBleed(this._by);

  double _by;

  /// How far past each side its child reaches.
  double get by => _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  BoxConstraints _wider(BoxConstraints c) => c.hasBoundedWidth
      ? BoxConstraints(
          minWidth: c.minWidth + 2 * by,
          maxWidth: c.maxWidth + 2 * by,
          minHeight: c.minHeight,
          maxHeight: c.maxHeight,
        )
      : c;

  Size _own(BoxConstraints c, Size child) =>
      c.constrain(Size(math.max(0, child.width - 2 * by), child.height));

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - 2 * by);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - 2 * by);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width + 2 * by);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width + 2 * by);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return _own(constraints, child.getDryLayout(_wider(constraints)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(_wider(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_wider(constraints), parentUsesSize: true);
    size = _own(constraints, child.size);
  }

  Offset get _shift => Offset(-by, 0);

  @override
  Rect get paintBounds =>
      Rect.fromLTWH(-by, 0, size.width + 2 * by, size.height);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset + _shift);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!paintBounds.contains(position)) return false;
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: _shift,
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(-by, 0, 0, 1);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('by', by));
  }
}
