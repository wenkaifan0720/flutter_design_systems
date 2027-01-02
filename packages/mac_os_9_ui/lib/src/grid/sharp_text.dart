import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/fonts.dart';
import 'grid.dart';

/// Takes the soft rim off the letters in [child].
///
/// This package's letters fill whole pixels. macOS, iOS and Windows still draw a rim
/// of a part of a pixel round them, as they do for every typeface. What doesn't
/// cover its pixel is left out here.
///
/// A text with a letter that this package's typeface doesn't have stays as it is: that
/// letter comes from another typeface, whose lines need their soft edges.
///
/// It also moves each line of a centred text onto a whole pixel.
class MacOs9SharpText extends SingleChildRenderObjectWidget {
  /// Takes the rim off [child], a text in opaque colours.
  const MacOs9SharpText({super.key, required Widget super.child});

  static bool get _rimmed =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.iOS ||
        TargetPlatform.windows => true,
        _ => false,
      };

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSharpText(_rimmed, MacOs9Grid.of(context).unit);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSharpText)
        ..rimmed = _rimmed
        ..unit = MacOs9Grid.of(context).unit;
}

class _RenderSharpText extends RenderProxyBox {
  _RenderSharpText(this._rimmed, this._unit);

  bool _rimmed;
  set rimmed(bool value) {
    if (value == _rimmed) return;
    _rimmed = value;
    markNeedsPaint();
  }

  // The size of a pixel.
  double _unit;
  set unit(double value) {
    if (value == _unit) return;
    _unit = value;
    markNeedsPaint();
  }

  // Opacity 15/16 and less becomes 0, 1 stays 1: in a corner two rims lie over
  // each other.
  static const _sharp = ColorFilter.matrix(<double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 16, -3825,
  ]);

  // The text in the child, and whether the typefaces have all its letters.
  String? _words;
  bool _own = false;

  bool _ownLetters() {
    final all = StringBuffer();
    void visit(RenderObject object) {
      final text = switch (object) {
        RenderParagraph() => object.text,
        RenderEditable() => object.text,
        _ => null,
      };
      if (text != null) {
        all.write(text.toPlainText(includeSemanticsLabels: false));
      }
      object.visitChildren(visit);
    }

    visitChildren(visit);
    final words = all.toString();
    if (words != _words) {
      _words = words;
      _own = macOs9HasLetters(words);
    }
    return _own;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final text = child;
    if (text == null) return;
    final sharp = _rimmed && _ownLetters();
    if (text.needsCompositing) {
      if (sharp) {
        layer = context.pushColorFilter(
          offset,
          _sharp,
          super.paint,
          oldLayer: layer as ColorFilterLayer?,
        );
      } else {
        layer = null;
        super.paint(context, offset);
      }
      return;
    }
    layer = null;
    if (!sharp) return _paintLines(context, offset);
    // A letter may reach out of its line.
    context.canvas.saveLayer(
      (offset & size).inflate(16),
      Paint()..colorFilter = _sharp,
    );
    _paintLines(context, offset);
    context.canvas.restore();
  }

  // In a centred text the rest of a line is halved, so that it can begin between
  // two pixels.
  void _paintLines(PaintingContext context, Offset offset) {
    final text = child;
    final lines = text is RenderParagraph && text.textAlign == TextAlign.center
        ? _linesOf(text)
        : const <(double, double, double)>[];
    if (lines.every((line) => line.$3 == 0)) {
      return super.paint(context, offset);
    }
    final canvas = context.canvas;
    for (final (i, (top, bottom, by)) in lines.indexed) {
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTRB(
            offset.dx - 16,
            offset.dy + (i == 0 ? -16 : top),
            offset.dx + size.width + 16,
            offset.dy + (i == lines.length - 1 ? size.height + 16 : bottom),
          ),
          doAntiAlias: false,
        )
        ..translate(-by, 0);
      super.paint(context, offset);
      canvas.restore();
    }
  }

  // The top and the bottom of each line of [text], and how far it is from a whole
  // pixel.
  List<(double, double, double)> _linesOf(RenderParagraph text) {
    final boxes = text.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: text.text.toPlainText().length,
      ),
      boxHeightStyle: BoxHeightStyle.max,
    );
    final lines = <(double, double, double)>[];
    for (final box in boxes) {
      if (lines.isNotEmpty && box.top < lines.last.$2 - 1) continue;
      final from = box.left / _unit;
      final by = (from - (from + 1e-3).floorToDouble()) * _unit;
      lines.add((box.top, box.bottom, by.abs() < 1e-2 ? 0 : by));
    }
    return lines;
  }
}
