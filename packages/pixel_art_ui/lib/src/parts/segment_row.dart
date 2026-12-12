import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';

/// [children] side by side in whole art pixels, as a segmented control lays
/// its choices. While every child stands on a line they share the width
/// equally ([expanded]) or take their own. Too little room for that gives
/// each the width its words need, then wraps them, every child as tall as the
/// tallest; where a word is wider than its share they stack, one to a row. So
/// no choice's words are ever cut.
class PixelSegmentRow extends MultiChildRenderObjectWidget {
  /// A row of [children].
  const PixelSegmentRow({
    super.key,
    this.expanded = false,
    required super.children,
  });

  /// Whether the row fills the width it is given.
  final bool expanded;

  @override
  RenderPixelSegmentRow createRenderObject(BuildContext context) =>
      RenderPixelSegmentRow(
        grid: PixelGrid.of(context),
        textDirection: Directionality.of(context),
        expanded: expanded,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPixelSegmentRow renderObject,
  ) {
    renderObject
      ..grid = PixelGrid.of(context)
      ..textDirection = Directionality.of(context)
      ..expanded = expanded;
  }
}

/// The parent data of a [RenderPixelSegmentRow]'s children.
class PixelSegmentRowParentData extends ContainerBoxParentData<RenderBox> {}

/// [PixelSegmentRow]'s render object.
class RenderPixelSegmentRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, PixelSegmentRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, PixelSegmentRowParentData> {
  /// Lays its children out on [grid].
  RenderPixelSegmentRow({
    required this._grid,
    required this._textDirection,
    required this._expanded,
  });

  /// The grid its children's edges land on.
  PixelGrid get grid => _grid;
  PixelGrid _grid;
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  /// Which side the first child stands on.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// Whether it fills the width it is given.
  bool get expanded => _expanded;
  bool _expanded;
  set expanded(bool value) {
    if (value == _expanded) return;
    _expanded = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! PixelSegmentRowParentData) {
      child.parentData = PixelSegmentRowParentData();
    }
  }

  // A width in art pixels that holds [value].
  int _cells(double value) => (value / grid.unit - 1e-6).ceil();

  // Each child's width in art pixels, side by side in [room] of them, or null
  // where they stack.
  List<int>? _shares(List<RenderBox> children, int? room) {
    final needs = [
      for (final child in children)
        _cells(child.getMaxIntrinsicWidth(double.infinity)),
    ];
    if (room == null) return needs;
    final count = children.length;
    final need = needs.fold(0, (sum, cells) => sum + cells);
    final widest = needs.fold(0, math.max);
    if (expanded && widest <= room ~/ count) {
      return [
        for (var i = 0; i < count; i++)
          i == count - 1 ? room - (room ~/ count) * i : room ~/ count,
      ];
    }
    if (need <= room) {
      return expanded ? _spread(needs, needs, room - need) : needs;
    }
    final least = [
      for (final child in children)
        _cells(child.getMinIntrinsicWidth(double.infinity)),
    ];
    final floor = least.fold(0, (sum, cells) => sum + cells);
    if (floor > room) return null;
    return _spread(least, [
      for (final (i, cells) in needs.indexed) cells - least[i],
    ], room - floor);
  }

  // [from], with [spare] more art pixels shared out by [weights].
  List<int> _spread(List<int> from, List<int> weights, int spare) {
    final total = weights.fold(0, (sum, weight) => sum + weight);
    var weight = 0, given = 0;
    return [
      for (final (i, cells) in from.indexed)
        () {
          weight += weights[i];
          final upTo = total == 0 ? 0 : spare * weight ~/ total;
          final share = upTo - given;
          given = upTo;
          return cells + share;
        }(),
    ];
  }

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) layout, {
    bool place = false,
  }) {
    final children = getChildrenAsList();
    if (children.isEmpty) return constraints.smallest;
    final bounded = constraints.hasBoundedWidth;
    final room = bounded
        ? (constraints.maxWidth / grid.unit + 1e-6).floor()
        : null;
    final shares = _shares(children, room);
    void put(RenderBox child, double x, double y) {
      if (place) {
        (child.parentData! as PixelSegmentRowParentData).offset = Offset(x, y);
      }
    }

    if (shares == null) {
      final width = grid.art(room!);
      var y = 0.0;
      for (final child in children) {
        put(child, 0, y);
        y += layout(child, BoxConstraints.tightFor(width: width)).height;
      }
      return constraints.constrain(Size(width, y));
    }
    var height = constraints.minHeight;
    for (final (i, child) in children.indexed) {
      height = math.max(
        height,
        child.getMinIntrinsicHeight(grid.art(shares[i])),
      );
    }
    height = grid.art(_cells(height));
    final width = grid.art(shares.fold(0, (sum, cells) => sum + cells));
    var x = 0.0;
    for (final (i, child) in children.indexed) {
      final size = Size(grid.art(shares[i]), height);
      layout(child, BoxConstraints.tight(size));
      put(
        child,
        textDirection == TextDirection.rtl ? width - x - size.width : x,
        0,
      );
      x += size.width;
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (widest, child) => math.max(
      widest,
      grid.art(_cells(child.getMinIntrinsicWidth(double.infinity))),
    ),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final needs = _shares(getChildrenAsList(), null)!;
    return grid.art(
      expanded
          ? needs.fold(0, math.max) * needs.length
          : needs.fold(0, (sum, cells) => sum + cells),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, (child, inner) => child.getDryLayout(inner));

  @override
  void performLayout() {
    size = _lay(constraints, (child, inner) {
      child.layout(inner, parentUsesSize: true);
      return child.size;
    }, place: true);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
