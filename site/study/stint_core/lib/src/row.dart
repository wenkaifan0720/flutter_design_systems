import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show MouseTrackerAnnotation;
import 'package:flutter/widgets.dart';

enum _Part { row, control }

/// A list's row that presses, and the [control] that stands on it at its end:
/// its menu key, its checkbox.
///
/// The [row] is as wide as the list, so its hover, its press, its focus and
/// its chosen fill run to the end, under the control.
///
/// The two are siblings. A screen reader reaches the row, then the control,
/// and a press on the control is the control's alone: the row neither opens
/// nor looks pressed. A pointer that rests on the control still rests on the
/// row, which stays lit.
class StintRow extends StatelessWidget {
  /// Creates a [StintRow].
  const StintRow({
    super.key,
    required this.row,
    this.control,
    this.reach = EdgeInsets.zero,
  });

  /// The row, at the full width; a [StintRowSpace] at its end keeps its words
  /// clear of the [control].
  final Widget row;

  /// What stands on the row's end, centred on its height.
  final Widget? control;

  /// How far the row runs past the room it takes in the list: into the page's
  /// margin at its sides, over the rules above and under it, and under what
  /// the list itself stands at a row's end. The row pads its words by as much,
  /// so they keep their places inside its fill, as the [control] does.
  final EdgeInsetsGeometry reach;

  @override
  Widget build(BuildContext context) =>
      _Parts(row: row, control: control, reach: reach);
}

class _Parts extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Parts({required this.row, required this.control, required this.reach});

  final Widget row;
  final Widget? control;
  final EdgeInsetsGeometry reach;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget? childForSlot(_Part slot) => switch (slot) {
    _Part.row => row,
    _Part.control => control,
  };

  @override
  SlottedContainerRenderObjectMixin<_Part, RenderBox> createRenderObject(
    BuildContext context,
  ) {
    final direction = Directionality.of(context);
    return _RenderRow(reach.resolve(direction), direction);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    SlottedContainerRenderObjectMixin<_Part, RenderBox> renderObject,
  ) {
    final direction = Directionality.of(context);
    (renderObject as _RenderRow)
      ..reach = reach.resolve(direction)
      ..textDirection = direction;
  }
}

class _RenderRow extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  _RenderRow(this._reach, this._textDirection);

  EdgeInsets _reach;
  set reach(EdgeInsets value) {
    if (_reach == value) return;
    _reach = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // The room the row keeps for the control, and how wide that is.
  _RenderRowSpace? _space;
  double? _controlWidth;
  double get _controlExtent =>
      _controlWidth ?? _control?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  RenderBox get _row => childForSlot(_Part.row)!;
  RenderBox? get _control => childForSlot(_Part.control);

  // The row before the control: the order they are painted and read in.
  @override
  Iterable<RenderBox> get children => [
    for (final part in _Part.values) ?childForSlot(part),
  ];

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, _row.getMinIntrinsicWidth(height) - _reach.horizontal);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, _row.getMaxIntrinsicWidth(height) - _reach.horizontal);

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    _row.getMinIntrinsicHeight(width + _reach.horizontal) - _reach.vertical,
    _control?.getMinIntrinsicHeight(width) ?? 0,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _row.getMaxIntrinsicHeight(width + _reach.horizontal) - _reach.vertical,
    _control?.getMaxIntrinsicHeight(width) ?? 0,
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      switch (_row.getDistanceToActualBaseline(baseline)) {
        final distance? => distance - _reach.top,
        null => null,
      };

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, ChildLayoutHelper.dryLayoutChild).$1;

  // This size and the control's. The row is never lower than its control.
  (Size, Size) _lay(
    BoxConstraints constraints,
    ChildLayouter layoutChild, [
    void Function(double width)? controlled,
  ]) {
    final width = constraints.maxWidth;
    final control = switch (_control) {
      final control? => layoutChild(control, constraints.loosen()),
      null => Size.zero,
    };
    controlled?.call(control.width);
    final least = math.max(constraints.minHeight, control.height);
    final row = layoutChild(
      _row,
      BoxConstraints(
        minWidth: width + _reach.horizontal,
        maxWidth: width + _reach.horizontal,
        minHeight: least + _reach.vertical,
        maxHeight: constraints.maxHeight + _reach.vertical,
      ),
    );
    return (
      constraints.constrain(Size(width, row.height - _reach.vertical)),
      control,
    );
  }

  @override
  void performLayout() {
    final (size, control) = _lay(
      constraints,
      ChildLayoutHelper.layoutChild,
      _keepRoom,
    );
    this.size = size;
    _place(_row, -_reach.topLeft);
    if (_control case final child?) {
      _place(
        child,
        Offset(
          _textDirection == TextDirection.ltr ? size.width - control.width : 0,
          (size.height - control.height) / 2,
        ),
      );
    }
  }

  void _keepRoom(double width) {
    if (_controlWidth == width) return;
    _controlWidth = width;
    if (_space case final space?) {
      invokeLayoutCallback<BoxConstraints>((_) => space.markNeedsLayout());
    }
  }

  void _place(RenderBox child, Offset offset) =>
      (child.parentData! as BoxParentData).offset = offset;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  // The row answers wherever it is painted, past this box's edges too.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!_reach.inflateRect(Offset.zero & size).contains(position) ||
        !hitTestChildren(result, position: position)) {
      return false;
    }
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hits(RenderBox child, BoxHitTestResult result) =>
        result.addWithPaintOffset(
          offset: (child.parentData! as BoxParentData).offset,
          position: position,
          hitTest: (result, position) =>
              child.hitTest(result, position: position),
        );
    final control = _control;
    if (control == null || !hits(control, result)) return hits(_row, result);
    // On the control the row takes no press, but the pointer still rests on it.
    final under = BoxHitTestResult();
    hits(_row, under);
    _rest(result, under);
    return true;
  }
}

/// The room of the control that stands on a [StintRow]'s end, as wide as the
/// control is: in the row's own slot at its end, it keeps the row's words
/// clear of it.
class StintRowSpace extends LeafRenderObjectWidget {
  /// Creates a [StintRowSpace].
  const StintRowSpace({super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRowSpace();
}

class _RenderRowSpace extends RenderBox {
  _RenderRow? _row;

  double get _width => _row?._controlExtent ?? 0;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderRow) {
      above = above.parent;
    }
    _row = (above as _RenderRow?)?.._space = this;
  }

  @override
  void detach() {
    if (_row?._space == this) _row?._space = null;
    _row = null;
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _width;

  @override
  double computeMaxIntrinsicWidth(double height) => _width;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size(_width, 0));

  @override
  void performLayout() => size = computeDryLayout(constraints);
}

/// Adds to [result] what follows a resting pointer [under] what it hit, and
/// nothing that takes a press.
void _rest(BoxHitTestResult result, BoxHitTestResult under) {
  final hit = {for (final entry in result.path) entry.target};
  for (final entry in under.path) {
    if (entry.target is MouseTrackerAnnotation && hit.add(entry.target)) {
      result.add(HitTestEntry(entry.target));
    }
  }
}

/// A row in its look's own form, or a list of them, whose highlight is whole: a
/// pointer on what stands beside a row's own part, the key at its end or the
/// grip that puts it in order, rests on the row too, which stays lit. A press
/// on a [StintRowKey] in it is that key's alone.
class StintWholeRow extends SingleChildRenderObjectWidget {
  /// Creates a [StintWholeRow].
  const StintWholeRow({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWholeRow();
}

/// A key that stands in a row that presses, in the row's own slot for it: a
/// press on it does not press the row, in the [StintWholeRow] they share.
class StintRowKey extends SingleChildRenderObjectWidget {
  /// Creates a [StintRowKey].
  const StintRowKey({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRowKey();
}

class _RenderRowKey extends RenderProxyBox {}

class _RenderWholeRow extends RenderProxyBox {
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!super.hitTestChildren(_PastKey(result), position: position)) {
      return false;
    }
    // At the same height, on the row's words.
    final under = BoxHitTestResult();
    super.hitTestChildren(under, position: Offset(size.width / 2, position.dy));
    _rest(result, under);
    return true;
  }
}

/// A hit test that leaves out, once it has passed a [StintRowKey] on its way
/// up, what takes a press.
class _PastKey extends BoxHitTestResult {
  _PastKey(super.result) : super.wrap();

  bool _passed = false;

  @override
  void add(HitTestEntry entry) {
    if (_passed && entry.target is! MouseTrackerAnnotation) return;
    super.add(entry);
    _passed = _passed || entry.target is _RenderRowKey;
  }
}

/// A list whose rows are moved by a grip, each row's fill running under its
/// grip: a pointer on the grip rests on the row too.
///
/// [builder] builds the list; it passes each row through the function it is
/// given, which hands the row the width the list keeps beside it (the grip and
/// the list's own padding), for the row's [StintRow.reach].
class StintGripList extends StatelessWidget {
  const StintGripList({super.key, required this.builder});
  final Widget Function(Widget Function(Widget Function(double beside)) row)
  builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, list) => StintWholeRow(
      child: builder(
        (row) => LayoutBuilder(
          builder: (_, box) => row(list.maxWidth - box.maxWidth),
        ),
      ),
    ),
  );
}
