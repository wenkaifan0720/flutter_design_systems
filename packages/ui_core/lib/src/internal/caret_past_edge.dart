/// Lets a field's caret stand past the edge of its box. Inside ui_core; not
/// exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../backdrop_blur.dart';

/// [EditableText] keeps the caret's width and a pixel free at its right edge.
/// Left to right that is past the end of a full line. Right to left it is where
/// the words begin: they stood that far in from a hint and a label, and the caret
/// of an empty field stood in the hint's first letter. The editable is [room]
/// wider than the box then, so that its words begin at the box's edge, and the
/// caret before the first of them stands past it.
class CaretPastEdge extends SingleChildRenderObjectWidget {
  /// [child], [room] wider than the box that is given.
  const CaretPastEdge({super.key, required this.room, required super.child});

  /// How far the caret may stand past the right edge.
  final double room;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCaretPastEdge(room);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderCaretPastEdge).room = room;
}

class _RenderCaretPastEdge extends RenderProxyBox implements RawPaintsNothing {
  _RenderCaretPastEdge(this._room);

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  BoxConstraints _wider(BoxConstraints constraints) => constraints.copyWith(
    minWidth: constraints.minWidth + _room,
    maxWidth: constraints.maxWidth + _room,
  );

  Size _narrower(Size editable) =>
      Size(math.max(0, editable.width - _room), editable.height);

  @override
  void performLayout() {
    child!.layout(_wider(constraints), parentUsesSize: true);
    size = constraints.constrain(_narrower(child!.size));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _narrower(child!.getDryLayout(_wider(constraints))),
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child!.getDryBaseline(_wider(constraints), baseline);

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - _room);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - _room);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width + _room);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width + _room);
}
