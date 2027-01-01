/// A list row that can be pressed, with a separate control on it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show MouseTrackerAnnotation;
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';

/// A list row that can be pressed, with a separate [control] on it, such as a
/// menu button or a switch.
///
/// [builder] builds the row, usually a `RawButton`. It gets an empty space as
/// large as the control: put that where the control should stand. A press on
/// the control doesn't press the row.
///
/// Give it a limited width, as for a [Row] with an [Expanded].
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
  /// A row with [control] on it.
  const RawListRow({super.key, required this.builder, required this.control});

  /// Builds the row. Put `room` where the control should stand; in a
  /// `SizedBox(height: 0)` it doesn't make the content higher.
  final Widget Function(BuildContext context, Widget room) builder;

  /// The control, which is pressed and focused apart from the row.
  final Widget control;

  @override
  Widget build(BuildContext context) => _Parts(
    row: Builder(builder: (context) => builder(context, _Room(context))),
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
    with SlottedContainerRenderObjectMixin<_Part, RenderBox>
    implements RawPaintsNothing {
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
  const _Room(this.row);

  // Where the row is built: another row may lie between it and the room.
  final BuildContext row;

  @override
  _RenderRoom createRenderObject(BuildContext context) =>
      _RenderRoom(row.findAncestorRenderObjectOfType<_RenderListRow>()!);

  @override
  void updateRenderObject(BuildContext context, _RenderRoom renderObject) =>
      renderObject.listRow = row
          .findAncestorRenderObjectOfType<_RenderListRow>()!;
}

class _RenderRoom extends RenderBox {
  _RenderRoom(this._listRow);

  _RenderListRow _listRow;
  set listRow(_RenderListRow value) {
    if (_listRow == value) return;
    _leave();
    _listRow = value;
    if (attached) value._room = this;
    markNeedsLayout();
  }

  Size get _wanted => _listRow._roomSize;

  void _leave() {
    if (_listRow._room == this) _listRow._room = null;
  }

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
    _listRow._room = this;
  }

  @override
  void detach() {
    _leave();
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
