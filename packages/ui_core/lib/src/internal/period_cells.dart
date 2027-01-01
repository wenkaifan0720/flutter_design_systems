/// The months, quarters or years on a page of a calendar.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// How many cells stand in a row, which the arrow keys go by.
class PeriodColumns {
  /// Calls [onOther] when a layout has another count than the cells were built for.
  PeriodColumns(this.onOther);

  /// As last laid out.
  int count = 1;

  /// Called while the cells are laid out.
  final VoidCallback onOther;
}

/// Cells of one width in rows: as many in a row as their labels have room for.
class PeriodCells extends MultiChildRenderObjectWidget {
  /// Rows with one of [counts] cells each, the first that fits.
  const PeriodCells({
    super.key,
    required this.counts,
    required this.builtFor,
    required this.columns,
    this.minHeight = 0,
    required super.children,
  });

  /// How many may stand in a row, from the most to the fewest.
  final List<int> counts;

  /// The count that the children were built for.
  final int builtFor;

  /// Gets how many there are.
  final PeriodColumns columns;

  /// The height that the rows fill at least.
  final double minHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPeriodCells(
    counts,
    builtFor,
    columns,
    minHeight,
    Directionality.of(context),
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderPeriodCells).update(
    counts,
    builtFor,
    columns,
    minHeight,
    Directionality.of(context),
  );
}

class _CellData extends ContainerBoxParentData<RenderBox> {}

class _RenderPeriodCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellData> {
  _RenderPeriodCells(
    this._counts,
    this._builtFor,
    this._columns,
    this._minHeight,
    this._direction,
  );

  List<int> _counts;
  int _builtFor;
  PeriodColumns _columns;
  double _minHeight;
  TextDirection _direction;

  void update(
    List<int> counts,
    int builtFor,
    PeriodColumns columns,
    double minHeight,
    TextDirection direction,
  ) {
    _counts = counts;
    _builtFor = builtFor;
    _columns = columns;
    _minHeight = minHeight;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellData) child.parentData = _CellData();
  }

  double get _widest {
    var widest = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      widest = math.max(widest, child.getMaxIntrinsicWidth(double.infinity));
    }
    return widest;
  }

  int _countIn(double width) {
    final widest = _widest;
    return _counts.firstWhere(
      (count) => widest <= width / count,
      orElse: () => _counts.last,
    );
  }

  // Lays the cells out with [layoutChild]; [place] gets where each stands.
  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild, [
    void Function(RenderBox child, Offset at)? place,
  ]) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : _widest * _counts.first;
    final count = _countIn(width);
    if (place != null) {
      _columns.count = count;
      if (count != _builtFor) _columns.onOther();
    }
    final cell = BoxConstraints.tightFor(width: width / count).copyWith(
      minHeight: _minHeight / math.max(1, (childCount / count).ceil()),
    );
    var top = 0.0;
    for (var child = firstChild; child != null;) {
      final row = <(RenderBox, Size)>[];
      for (; child != null && row.length < count; child = childAfter(child)) {
        row.add((child, layoutChild(child, cell)));
      }
      final height = row.fold(
        0.0,
        (most, one) => math.max(most, one.$2.height),
      );
      for (final (i, (box, size)) in row.indexed) {
        final column = _direction == TextDirection.rtl ? count - 1 - i : i;
        place?.call(
          box,
          Offset(column * width / count, top + (height - size.height) / 2),
        );
      }
      top += height;
    }
    return constraints.constrain(Size(width, top));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() => size = _layout(
    constraints,
    ChildLayoutHelper.layoutChild,
    (child, at) => (child.parentData! as _CellData).offset = at,
  );

  @override
  double computeMinIntrinsicWidth(double height) => _widest * _counts.last;

  @override
  double computeMaxIntrinsicWidth(double height) => _widest * _counts.first;

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
