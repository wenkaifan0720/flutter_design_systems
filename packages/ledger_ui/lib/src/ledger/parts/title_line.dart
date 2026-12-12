/// A heading's words and what stands at the end of their line.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A [title] with its [end] after it, [gap] between them, both centred on the
/// line. The end keeps its own width while the title fits beside it, or while
/// it takes no more than half the line; past that it is given the room the
/// title leaves, and wraps or cuts its words there.
class LedgerTitleLine extends StatelessWidget {
  /// [title] with [end] after it.
  const LedgerTitleLine({
    super.key,
    required this.gap,
    required this.title,
    required this.end,
  });

  /// The room between the two.
  final double gap;

  /// The words the line starts with.
  final Widget title;

  /// What stands at its end.
  final Widget end;

  @override
  Widget build(BuildContext context) =>
      _TitleLine(gap: gap, title: title, end: end);
}

class _TitleLine
    extends SlottedMultiChildRenderObjectWidget<_TitleSlot, RenderBox> {
  const _TitleLine({required this.gap, required this.title, required this.end});

  final double gap;
  final Widget title;
  final Widget end;

  @override
  Iterable<_TitleSlot> get slots => _TitleSlot.values;

  @override
  Widget childForSlot(_TitleSlot slot) => switch (slot) {
    _TitleSlot.title => title,
    _TitleSlot.end => end,
  };

  @override
  _RenderTitleLine createRenderObject(BuildContext context) =>
      _RenderTitleLine(gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTitleLine renderObject) {
    renderObject
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

enum _TitleSlot { title, end }

class _RenderTitleLine extends RenderBox
    with SlottedContainerRenderObjectMixin<_TitleSlot, RenderBox> {
  _RenderTitleLine(this._gap, this._textDirection);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _title => childForSlot(_TitleSlot.title)!;
  RenderBox get _end => childForSlot(_TitleSlot.end)!;

  ({Size size, Size title, Size end}) _plan(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) layout,
  ) {
    final width = constraints.maxWidth;
    final tall = constraints.maxHeight;
    var end = layout(_end, BoxConstraints(maxWidth: width, maxHeight: tall));
    final Size title;
    if (width.isFinite) {
      if (end.width + _gap > width / 2) {
        // The title's own width, half the line at most, is kept for it.
        final words = layout(
          _title,
          BoxConstraints(maxWidth: width / 2, maxHeight: tall),
        );
        final room = math.max(0.0, width - _gap - words.width);
        if (end.width > room) {
          end = layout(_end, BoxConstraints(maxWidth: room, maxHeight: tall));
        }
      }
      title = layout(
        _title,
        BoxConstraints(
          minWidth: math.max(0, width - _gap - end.width),
          maxWidth: math.max(0, width - _gap - end.width),
          maxHeight: tall,
        ),
      );
    } else {
      title = layout(_title, BoxConstraints(maxHeight: tall));
    }
    return (
      size: constraints.constrain(
        Size(
          title.width + _gap + end.width,
          math.max(title.height, end.height),
        ),
      ),
      title: title,
      end: end,
    );
  }

  static Size _dry(RenderBox child, BoxConstraints constraints) =>
      child.getDryLayout(constraints);

  static Size _lay(RenderBox child, BoxConstraints constraints) {
    child.layout(constraints, parentUsesSize: true);
    return child.size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, _dry).size;

  @override
  void performLayout() {
    final plan = _plan(constraints, _lay);
    size = plan.size;
    final ltr = _textDirection == TextDirection.ltr;
    (_title.parentData! as BoxParentData).offset = Offset(
      ltr ? 0 : size.width - plan.title.width,
      (size.height - plan.title.height) / 2,
    );
    (_end.parentData! as BoxParentData).offset = Offset(
      ltr ? size.width - plan.end.width : 0,
      (size.height - plan.end.height) / 2,
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final down = _title.getDistanceToActualBaseline(baseline);
    return down == null
        ? null
        : down + (_title.parentData! as BoxParentData).offset.dy;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _title.getMinIntrinsicWidth(height) +
      _gap +
      _end.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _title.getMaxIntrinsicWidth(height) +
      _gap +
      _end.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_title, _end]) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_end, _title]) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
