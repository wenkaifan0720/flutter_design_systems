/// A list's row that presses, with a control of its own at the row's end.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show MouseTrackerAnnotation;
import 'package:flutter/widgets.dart';

/// A list's row that presses, and the [control] that stands on it, at its end in
/// most rows: a menu button, a switch, a remove button.
///
/// The row is as wide as the list, so whatever it draws for a pointer, a press,
/// the focus or a selection runs to the end, under the control. The two are
/// separate: a screen reader and the Tab key reach the row, then the control,
/// and a press on the control doesn't press the row or show it pressed. A
/// pointer on the control is still on the row, which stays hovered.
///
/// [builder] builds the row, a `RawButton` in most cases. It is handed the room
/// for the control, a widget as large as the control, to put among the row's
/// content: the control stands centred on it. A room squeezed to no height (in a
/// `SizedBox(height: 0)`) lets the control stand over the row's own padding.
///
/// The row is at least as high as the control. Like a [Row] with an [Expanded]
/// child, it needs a bounded width.
///
/// ```dart
/// RawListRow(
///   control: RawButton(
///     semanticLabel: 'Actions',
///     onPressed: () {},
///     builder: (context, states, _) => const SizedBox.square(dimension: 40),
///   ),
///   builder: (context, room) => RawButton(
///     onPressed: () {},
///     builder: (context, states, _) => ColoredBox(
///       color: states.contains(WidgetState.hovered)
///           ? const Color(0x14000000)
///           : const Color(0x00000000),
///       child: Row(
///         children: [
///           const Expanded(child: Text('Report.pdf')),
///           room,
///         ],
///       ),
///     ),
///   ),
/// )
/// ```
///
/// {@category Layout}
class RawListRow extends StatelessWidget {
  /// A row that presses, with [control] on it.
  const RawListRow({super.key, required this.builder, required this.control});

  /// Builds the row at the full width, with the room for [control] in it.
  final Widget Function(BuildContext context, Widget room) builder;

  /// What stands on the row, with its own press, focus and semantics.
  final Widget control;

  @override
  Widget build(BuildContext context) => _Parts(
    row: Builder(builder: (context) => builder(context, const _Room())),
    control: control,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<Widget Function(BuildContext, Widget)>.has(
        'builder',
        builder,
      ),
    );
  }
}

enum _Part { row, control }

class _Parts extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Parts({required this.row, required this.control});

  final Widget row;
  final Widget control;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget childForSlot(_Part slot) => switch (slot) {
    _Part.row => row,
    _Part.control => control,
  };

  @override
  _RenderListRow createRenderObject(BuildContext context) => _RenderListRow();
}

class _RenderListRow extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  // The control's room in the row, and its size as it was last laid out.
  _RenderRoom? _room;
  Size? _controlSize;

  Size get _roomSize {
    if (_controlSize case final size?) return size;
    final width = _control.getMaxIntrinsicWidth(double.infinity);
    return Size(width, _control.getMaxIntrinsicHeight(width));
  }

  RenderBox get _row => childForSlot(_Part.row)!;
  RenderBox get _control => childForSlot(_Part.control)!;

  // In the order they are painted and read: the control is over the row.
  @override
  Iterable<RenderBox> get children => [
    for (final part in _Part.values) ?childForSlot(part),
  ];

  @override
  double computeMinIntrinsicWidth(double height) =>
      _row.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _row.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    _row.getMinIntrinsicHeight(width),
    _control.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _row.getMaxIntrinsicHeight(width),
    _control.getMaxIntrinsicHeight(width),
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _row.getDistanceToActualBaseline(baseline);

  BoxConstraints _rowConstraints(BoxConstraints constraints, Size control) =>
      constraints
          .tighten(width: constraints.maxWidth)
          .enforce(BoxConstraints(minHeight: control.height));

  @override
  Size computeDryLayout(BoxConstraints constraints) => _row.getDryLayout(
    _rowConstraints(constraints, _control.getDryLayout(constraints.loosen())),
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _row.getDryBaseline(
    _rowConstraints(constraints, _control.getDryLayout(constraints.loosen())),
    baseline,
  );

  @override
  void performLayout() {
    assert(
      constraints.hasBoundedWidth,
      'A RawListRow is as wide as its list: it needs a bounded width.',
    );
    _control.layout(constraints.loosen(), parentUsesSize: true);
    final control = Size.copy(_control.size);
    if (_controlSize != control) {
      _controlSize = control;
      if (_room case final room?) {
        invokeLayoutCallback<BoxConstraints>((_) => room.markNeedsLayout());
      }
    }
    _row.layout(_rowConstraints(constraints, control), parentUsesSize: true);
    size = _row.size;
  }

  // Read when it is painted, not kept from the layout: a row may move the room
  // without this box being laid out again.
  Offset _offsetOf(RenderObject child) => switch (_room) {
    final room? when child == _control =>
      room.centreIn(this) - _control.size.center(Offset.zero),
    _ => Offset.zero,
  };

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final offset = _offsetOf(child);
    transform.translateByDouble(offset.dx, offset.dy, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + _offsetOf(child));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hits(RenderBox child, BoxHitTestResult result) =>
        result.addWithPaintOffset(
          offset: _offsetOf(child),
          position: position,
          hitTest: (result, position) =>
              child.hitTest(result, position: position),
        );
    if (!hits(_control, result)) return hits(_row, result);
    // On the control the row takes no press, but the pointer is still on it:
    // what follows a hover hears it, and nothing else does.
    final under = BoxHitTestResult();
    hits(_row, under);
    final heard = {for (final entry in result.path) entry.target};
    for (final entry in under.path) {
      if (entry.target is MouseTrackerAnnotation && heard.add(entry.target)) {
        result.add(HitTestEntry(entry.target));
      }
    }
    return true;
  }
}

// The control's room at the end of the row's content.
class _Room extends LeafRenderObjectWidget {
  const _Room();

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRoom();
}

class _RenderRoom extends RenderBox {
  _RenderListRow? _listRow;

  Size get _wanted => _listRow?._roomSize ?? Size.zero;

  // Its middle in [row], from where each box down to it lies.
  Offset centreIn(_RenderListRow row) {
    var centre = size.center(Offset.zero);
    for (
      RenderObject? box = this;
      box != null && box != row;
      box = box.parent
    ) {
      if (box.parentData case BoxParentData(:final offset)) centre += offset;
    }
    return centre;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderListRow) {
      above = above.parent;
    }
    _listRow = (above as _RenderListRow?)?.._room = this;
  }

  @override
  void detach() {
    if (_listRow?._room == this) _listRow?._room = null;
    _listRow = null;
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _wanted.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _wanted.width;

  @override
  double computeMinIntrinsicHeight(double width) => _wanted.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _wanted.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_wanted);

  @override
  void performLayout() => size = computeDryLayout(constraints);
}
