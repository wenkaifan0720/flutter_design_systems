import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Stands [child] past its room by [start] and [end] on the two sides: it is
/// laid out that much wider and drawn that far out, while it takes only its
/// room in the layout. A row's lit plate bleeds past the keyline this way,
/// its words padded back onto it.
class ComicOverhang extends SingleChildRenderObjectWidget {
  /// [child] standing [start] and [end] past its room.
  const ComicOverhang({
    super.key,
    required this.start,
    required this.end,
    super.child,
  });

  /// How far it stands past the reading start.
  final double start;

  /// How far it stands past the reading end.
  final double end;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderComicOverhang(
    start: start,
    end: end,
    direction: Directionality.of(context),
  );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicOverhang renderObject,
  ) {
    renderObject
      ..start = start
      ..end = end
      ..direction = Directionality.of(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', start))
      ..add(DoubleProperty('end', end));
  }
}

/// The render box of a [ComicOverhang].
class RenderComicOverhang extends RenderShiftedBox {
  /// A box standing its child [start] and [end] past its room.
  RenderComicOverhang({
    required this._start,
    required this._end,
    required this._direction,
  }) : super(null);

  double _start;
  set start(double value) {
    if (value == _start) return;
    _start = value;
    markNeedsLayout();
  }

  double _end;
  set end(double value) {
    if (value == _end) return;
    _end = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double get _left => _direction == TextDirection.rtl ? _end : _start;
  double get _wide => _start + _end;

  BoxConstraints _inner(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth + _wide,
    maxWidth: c.maxWidth.isFinite ? c.maxWidth + _wide : double.infinity,
    minHeight: c.minHeight,
    maxHeight: c.maxHeight,
  );

  Size _outer(BoxConstraints c, Size inner) =>
      c.constrain(Size(math.max(0, inner.width - _wide), inner.height));

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, (child?.getMinIntrinsicWidth(height) ?? 0) - _wide);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, (child?.getMaxIntrinsicWidth(height) ?? 0) - _wide);

  @override
  double computeMinIntrinsicHeight(double width) =>
      child?.getMinIntrinsicHeight(width + _wide) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child?.getMaxIntrinsicHeight(width + _wide) ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final inner = child?.getDryLayout(_inner(constraints));
    return inner == null ? constraints.smallest : _outer(constraints, inner);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = _outer(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Offset(-_left, 0);
  }

  // The bleed answers a pointer as the rest of the child does.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final reach = Rect.fromLTWH(-_left, 0, size.width + _wide, size.height);
    if (!reach.contains(position)) return false;
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
