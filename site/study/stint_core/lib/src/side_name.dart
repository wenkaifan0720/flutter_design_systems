import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A sidebar's name (its mark and words) with its middle [middle] down from
/// the sidebar's top: the middle of the title in the page bar beside it, so
/// the name and the page's title read on one line. What follows in the
/// sidebar starts under the name. Stood at the sidebar's own top padding, a
/// name read as a line above the page's head.
///
/// A name taller than twice [middle] starts at the top.
class StintSideName extends SingleChildRenderObjectWidget {
  /// Creates a [StintSideName].
  const StintSideName({super.key, required this.middle, required super.child});

  /// How far down the page bar's title has its middle.
  final double middle;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSideName(middle);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderSideName).middle = middle;
  }
}

class _RenderSideName extends RenderShiftedBox {
  _RenderSideName(this._middle) : super(null);

  double _middle;
  set middle(double value) {
    if (value == _middle) return;
    _middle = value;
    markNeedsLayout();
  }

  double _top(double height) =>
      (_middle - height / 2).clamp(0.0, double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) {
    final h = child?.getMinIntrinsicHeight(width) ?? 0;
    return _top(h) + h;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final h = child?.getMaxIntrinsicHeight(width) ?? 0;
    return _top(h) + h;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMinIntrinsicWidth(double.infinity) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  // The name keeps the width it is given; only its height is its own.
  BoxConstraints _inner(BoxConstraints c) => c.copyWith(minHeight: 0);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    final size = c.getDryLayout(_inner(constraints));
    return constraints.constrain(
      Size(size.width, _top(size.height) + size.height),
    );
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(_inner(constraints), parentUsesSize: true);
    final top = _top(c.size.height);
    (c.parentData! as BoxParentData).offset = Offset(0, top);
    size = constraints.constrain(Size(c.size.width, top + c.size.height));
  }
}
