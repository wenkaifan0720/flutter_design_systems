import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A [field] one writes in and beside it the [button] that does something with the
/// words, as a chat has.
///
/// The button stands on the middle of the last line, however many lines there are
/// and however large the reader has the letters. A [Row] knows no lines: at its foot
/// a button sinks under a line that is higher than itself.
///
/// Many a field sets its letters a little off its own middle, for the eye. The button
/// goes by the field then, whose edges are seen beside its own.
class FieldAndButton extends MultiChildRenderObjectWidget {
  /// [field] with [button] at its end.
  FieldAndButton({
    super.key,
    this.spacing = 0,
    this.grain = 0,
    required Widget field,
    required Widget button,
  }) : super(children: [field, button]);

  /// The room between the two.
  final double spacing;

  /// The size of the squares a design system draws in, if it does: the button moves
  /// by whole ones.
  final double grain;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFieldAndButton(spacing, grain, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFieldAndButton)
      ..spacing = spacing
      ..grain = grain
      ..textDirection = Directionality.of(context);
  }
}

class _FieldAndButtonData extends ContainerBoxParentData<RenderBox> {}

class _RenderFieldAndButton extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FieldAndButtonData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FieldAndButtonData> {
  _RenderFieldAndButton(this._spacing, this._grain, this._textDirection);

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _grain;
  set grain(double value) {
    if (value == _grain) return;
    _grain = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _field => firstChild!;
  RenderBox get _button => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FieldAndButtonData) {
      child.parentData = _FieldAndButtonData();
    }
  }

  BoxConstraints _beside(double width, double button) =>
      BoxConstraints.tightFor(width: math.max(0, width - _spacing - button));

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    _button.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
    final button = _button.size;
    _field.layout(_beside(width, button.width), parentUsesSize: true);
    final field = _field.size;

    var top = _lastLine() - button.height / 2;
    if (_grain > 0) top = (top / _grain).roundToDouble() * _grain;
    final under = math.max(0.0, -top), over = math.max(0.0, top);
    size = constraints.constrain(
      Size(width, math.max(under + field.height, over + button.height)),
    );
    final ltr = _textDirection == TextDirection.ltr;
    (_field.parentData! as _FieldAndButtonData).offset = Offset(
      ltr ? 0 : width - field.width,
      under,
    );
    (_button.parentData! as _FieldAndButtonData).offset = Offset(
      ltr ? width - button.width : 0,
      over,
    );
  }

  /// How far the middle of the last line is from the field's top.
  double _lastLine() {
    RenderEditable? words;
    void look(RenderObject part) {
      if (words != null) return;
      if (part is RenderEditable) {
        words = part;
      } else {
        part.visitChildren(look);
      }
    }

    look(_field);
    var middle = _field.size.height / 2;
    if (words case final words?) {
      // What lies deeper than a child can be read in a layout callback alone.
      invokeLayoutCallback((BoxConstraints _) {
        final lines = MatrixUtils.transformRect(
          words.getTransformTo(_field),
          Offset.zero & words.size,
        );
        // A design system may lay its words out larger than it shows them.
        final shown = words.size.height > 0
            ? lines.height / words.size.height
            : 1.0;
        final line = words.preferredLineHeight * shown;
        middle = lines.bottom - line / 2;
        final over = lines.top, under = _field.size.height - lines.bottom;
        // For the eye: less than a twelfth of the line, whatever its size.
        final off = (under - over) / 2;
        if (off.abs() * 12 < line) middle += off;
      });
    }
    return middle;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    assert(
      debugCannotComputeDryLayout(
        reason:
            'Where the last line stands is known once the field has a size.',
      ),
    );
    return Size.zero;
  }

  double _height(
    double width,
    double Function(RenderBox box, double width) of,
  ) {
    final button = math.min(
      width,
      _button.getMaxIntrinsicWidth(double.infinity),
    );
    return math.max(
      of(_field, math.max(0, width - _spacing - button)),
      of(_button, button),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (box, width) => box.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (box, width) => box.getMaxIntrinsicHeight(width));

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
