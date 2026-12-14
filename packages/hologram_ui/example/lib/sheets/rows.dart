import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Cards in rows: as many to a row as the page holds, each [width] wide (by
/// the reader's text size, never wider than the page), every card of a row
/// as tall as the row's tallest.
class SheetRows extends StatelessWidget {
  /// Rows of [children].
  const SheetRows(this.children, {super.key, this.width = 340, this.gap = 14});

  /// The cards.
  final List<Widget> children;

  /// A card's width at the usual text size.
  final double width;

  /// The room between cards and between rows.
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final each = math.min(
        MediaQuery.textScalerOf(context).scale(width),
        box.maxWidth,
      );
      final per = math.max(1, ((box.maxWidth + gap) / (each + gap)).floor());
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i += per) ...[
            if (i > 0) SizedBox(height: gap),
            _EvenRow(
              width: each,
              gap: gap,
              children: children.sublist(i, math.min(children.length, i + per)),
            ),
          ],
        ],
      );
    },
  );
}

class _EvenRow extends MultiChildRenderObjectWidget {
  const _EvenRow({
    required this.width,
    required this.gap,
    required super.children,
  });

  final double width;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEvenRow(width, gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderEvenRow renderObject) {
    renderObject
      ..width = width
      ..gap = gap
      ..direction = Directionality.of(context);
  }
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderEvenRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  _RenderEvenRow(this._width, this._gap, this._direction);

  double _width;
  set width(double v) {
    if (v == _width) return;
    _width = v;
    markNeedsLayout();
  }

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection v) {
    if (v == _direction) return;
    _direction = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  @override
  void performLayout() {
    // Each card at its own height first, then all at the tallest.
    var tallest = 0.0;
    var child = firstChild;
    while (child != null) {
      child.layout(
        BoxConstraints.tightFor(width: _width),
        parentUsesSize: true,
      );
      tallest = math.max(tallest, child.size.height);
      child = childAfter(child);
    }
    final n = childCount;
    final total = n * _width + math.max(0, n - 1) * _gap;
    var x = 0.0;
    child = firstChild;
    while (child != null) {
      child.layout(
        BoxConstraints.tightFor(width: _width, height: tallest),
        parentUsesSize: true,
      );
      final left = _direction == TextDirection.rtl ? total - x - _width : x;
      (child.parentData! as _Slot).offset = Offset(left, 0);
      x += _width + _gap;
      child = childAfter(child);
    }
    size = constraints.constrain(Size(total, tallest));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
