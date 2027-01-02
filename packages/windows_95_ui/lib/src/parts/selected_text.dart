import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Turns the letters that are selected in the text field [child] to the
/// opposite of their colour, as white on dark blue.
///
/// Flutter draws a selection behind the letters and leaves them as they are. So
/// this draws it itself, in the opposite of [color], and then turns letters and
/// selection round together. Give the field no selection colour of its own.
class Win95SelectedText extends SingleChildRenderObjectWidget {
  /// Turns what [controller] has selected in [child].
  const Win95SelectedText({
    super.key,
    required this.controller,
    required this.scroll,
    required this.color,
    required this.shown,
    this.turnsLetters = true,
    required Widget super.child,
  });

  /// The controller of the field.
  final TextEditingController controller;

  /// The scroll controller of the field.
  final ScrollController scroll;

  /// Whether the field shows its selection: while it has the focus.
  final bool shown;

  /// The colour of the selection.
  final Color color;

  /// Whether the letters get the opposite of their colour. Light letters, as in
  /// dark mode, stay as they are.
  final bool turnsLetters;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSelectedText(controller, scroll, color, shown, turnsLetters);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderSelectedText)
      ..controller = controller
      ..scroll = scroll
      ..color = color
      ..shown = shown
      ..turnsLetters = turnsLetters;
  }
}

class _RenderSelectedText extends RenderProxyBox {
  _RenderSelectedText(
    this._controller,
    this._scroll,
    this._color,
    this._shown,
    this._turnsLetters,
  );

  bool _turnsLetters;
  set turnsLetters(bool value) {
    if (value == _turnsLetters) return;
    _turnsLetters = value;
    markNeedsPaint();
  }

  TextEditingController _controller;
  set controller(TextEditingController value) {
    if (value == _controller) return;
    if (attached) _controller.removeListener(markNeedsPaint);
    _controller = value;
    if (attached) _controller.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  ScrollController _scroll;
  set scroll(ScrollController value) {
    if (value == _scroll) return;
    if (attached) _scroll.removeListener(markNeedsPaint);
    _scroll = value;
    if (attached) _scroll.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  bool _shown;
  set shown(bool value) {
    if (value == _shown) return;
    _shown = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller.addListener(markNeedsPaint);
    _scroll.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _controller.removeListener(markNeedsPaint);
    _scroll.removeListener(markNeedsPaint);
    super.detach();
  }

  RenderEditable? _editable() {
    RenderEditable? found;
    void visit(RenderObject object) {
      if (found != null) return;
      if (object is RenderEditable) {
        found = object;
      } else {
        object.visitChildren(visit);
      }
    }

    visitChildren(visit);
    return found;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final editable = _shown ? _editable() : null;
    final selection = editable?.selection;
    if (editable == null || selection == null || selection.isCollapsed) {
      super.paint(context, offset);
      return;
    }
    final place = editable.getTransformTo(this);
    final rects = [
      for (final box in editable.getBoxesForSelection(selection))
        MatrixUtils.transformRect(place, box.toRect()).shift(offset),
    ];
    void fill(Color color, BlendMode mode) {
      final canvas = context.canvas
        ..save()
        ..clipRect(offset & size, doAntiAlias: false);
      final paint = Paint()
        ..color = color
        ..blendMode = mode
        ..isAntiAlias = false;
      for (final rect in rects) {
        canvas.drawRect(rect, paint);
      }
      canvas.restore();
    }

    if (!_turnsLetters) {
      fill(_color, BlendMode.srcOver);
      super.paint(context, offset);
      return;
    }
    final opposite = Color.from(
      alpha: 1,
      red: 1 - _color.r,
      green: 1 - _color.g,
      blue: 1 - _color.b,
    );
    fill(opposite, BlendMode.srcOver);
    super.paint(context, offset);
    fill(const Color(0xFFFFFFFF), BlendMode.difference);
  }
}
