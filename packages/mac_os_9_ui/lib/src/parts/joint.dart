import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';

/// At which sides a button meets another one.
@immutable
class MacOs9Joint {
  /// Says where a button meets others.
  const MacOs9Joint({required this.start, required this.end});

  /// A button on its own.
  static const MacOs9Joint none = MacOs9Joint(start: false, end: false);

  /// The button at [index] of [count] in a row.
  const MacOs9Joint.at(int index, int count)
    : start = index > 0,
      end = index < count - 1;

  /// Whether one stands before it.
  final bool start;

  /// Whether one stands after it.
  final bool end;

  /// The joint of the button at [context].
  static MacOs9Joint of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MacOs9JointScope>()?.joint ??
      none;

  @override
  bool operator ==(Object other) =>
      other is MacOs9Joint && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Tells the button in [child] where it meets others.
class MacOs9JointScope extends InheritedWidget {
  /// Hands [joint] down.
  const MacOs9JointScope({
    super.key,
    required this.joint,
    required super.child,
  });

  /// Where the button meets others.
  final MacOs9Joint joint;

  @override
  bool updateShouldNotify(MacOs9JointScope oldWidget) =>
      oldWidget.joint != joint;
}

/// Joined buttons in a row, all of one height.
///
/// Each is as wide as it wants to be. If there is no room for that, the widest
/// give way first.
class MacOs9JoinedRow extends MultiChildRenderObjectWidget {
  /// Sets [children] side by side.
  const MacOs9JoinedRow({
    super.key,
    this.expand = false,
    required super.children,
  });

  /// Whether they share the whole width.
  final bool expand;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderJoinedRow(
    MacOs9Grid.of(context),
    Directionality.of(context),
    expand: expand,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderJoinedRow)
        ..grid = MacOs9Grid.of(context)
        ..textDirection = Directionality.of(context)
        ..expand = expand;
}

class _JoinedData extends ContainerBoxParentData<RenderBox> {}

class _RenderJoinedRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _JoinedData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _JoinedData> {
  _RenderJoinedRow(this._grid, this._textDirection, {required bool expand})
    : _expand = expand; // ignore: prefer_initializing_formals

  MacOs9Grid _grid;
  set grid(MacOs9Grid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _expand;
  set expand(bool value) {
    if (value == _expand) return;
    _expand = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _JoinedData) child.parentData = _JoinedData();
  }

  // The widths in pixels, for a room of [most].
  List<int> _widths(double most) {
    final wanted = [
      for (final child in getChildrenAsList())
        _grid.ceil(child.getMaxIntrinsicWidth(double.infinity)),
    ];
    final sum = wanted.fold(0, (sum, width) => sum + width);
    if (!most.isFinite) return wanted;
    final room = (most / _grid.unit + 1e-3).floor();
    if (sum <= room && !_expand) return wanted;
    // Each gets its share; what one doesn't need goes to the others.
    final widths = List.filled(wanted.length, 0);
    final open = [for (var i = 0; i < wanted.length; i++) i]
      ..sort((a, b) => wanted[b].compareTo(wanted[a]));
    var left = room;
    if (sum <= room) {
      // The widest first: those that need more than their share have it.
      for (var k = 0; k < open.length; k++) {
        final share = left ~/ (open.length - k);
        widths[open[k]] = math.max(wanted[open[k]], share);
        left -= widths[open[k]];
      }
      widths[open.last] += left;
      return widths;
    }
    for (var k = open.length - 1; k >= 0; k--) {
      final share = left ~/ (k + 1);
      widths[open[k]] = math.min(wanted[open[k]], share);
      left -= widths[open[k]];
    }
    return widths;
  }

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) layout, {
    bool places = false,
  }) {
    final children = getChildrenAsList();
    final widths = _widths(constraints.maxWidth);
    var height = constraints.minHeight;
    for (final (i, child) in children.indexed) {
      final size = layout(
        child,
        BoxConstraints(
          minWidth: _grid.size(widths[i]),
          maxWidth: _grid.size(widths[i]),
          maxHeight: constraints.maxHeight,
        ),
      );
      height = math.max(height, size.height);
    }
    final width = _grid.size(widths.fold(0, (sum, width) => sum + width));
    if (places) {
      var at = 0;
      for (final (i, child) in children.indexed) {
        layout(
          child,
          BoxConstraints.tightFor(width: _grid.size(widths[i]), height: height),
        );
        (child.parentData! as _JoinedData).offset = Offset(
          _textDirection == TextDirection.ltr
              ? _grid.size(at)
              : width - _grid.size(at + widths[i]),
          0,
        );
        at += widths[i];
      }
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void performLayout() => size = _lay(constraints, (child, constraints) {
    child.layout(constraints, parentUsesSize: true);
    return child.size;
  }, places: true);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _lay(
    constraints,
    (child, constraints) => child.getDryLayout(constraints),
  );

  double _sum(double Function(RenderBox child) width) =>
      getChildrenAsList().fold(0, (sum, child) => sum + width(child));

  @override
  double computeMinIntrinsicWidth(double height) =>
      _sum((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _sum((child) => child.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) => getChildrenAsList().fold(
    0,
    (most, child) =>
        math.max(most, child.getMinIntrinsicHeight(double.infinity)),
  );

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
