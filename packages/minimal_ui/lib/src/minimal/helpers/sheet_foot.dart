/// The end of what a sheet holds. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The [room] a sheet without buttons keeps below its content, for a list in it
/// that reaches the edge with [MinimalToSheetFoot].
class MinimalSheetFoot extends InheritedWidget {
  /// Tells [child] that there is [room] below it.
  const MinimalSheetFoot({super.key, required this.room, required super.child});

  /// The height of the room.
  final double room;

  /// The [room] of the sheet around [context]; null without one.
  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalSheetFoot>()?.room;

  @override
  bool updateShouldNotify(MinimalSheetFoot oldWidget) => room != oldWidget.room;
}

/// Lets [child] reach [by] below its place, over the room of a
/// [MinimalSheetFoot].
class MinimalToSheetFoot extends SingleChildRenderObjectWidget {
  /// Lets [child] reach [by] below its place.
  const MinimalToSheetFoot({super.key, required this.by, super.child});

  /// How far it reaches.
  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderToSheetFoot(by);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderToSheetFoot).by = by;
}

class _RenderToSheetFoot extends RenderProxyBox {
  _RenderToSheetFoot(this._by);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  BoxConstraints _taller(BoxConstraints c) =>
      c.copyWith(minHeight: c.minHeight + _by, maxHeight: c.maxHeight + _by);

  Size _own(BoxConstraints c, Size child) =>
      c.constrain(Size(child.width, math.max(0, child.height - _by)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(0, super.computeMinIntrinsicHeight(width) - _by);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(0, super.computeMaxIntrinsicHeight(width) - _by);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _own(constraints, child!.getDryLayout(_taller(constraints)));

  @override
  void performLayout() {
    child!.layout(_taller(constraints), parentUsesSize: true);
    size = _own(constraints, child!.size);
  }

  @override
  Rect get paintBounds => Offset.zero & Size(size.width, size.height + _by);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!paintBounds.contains(position)) return false;
    final hit = hitTestChildren(result, position: position);
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}
