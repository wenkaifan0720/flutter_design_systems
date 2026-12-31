import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

import 'sizes.dart';
import 'type.dart';

/// Gives one line of words in the system's font the room it has on an iPhone and an iPad, and stands it there on the same pixel.
///
/// Apple's line is as high as the font asks for, up to the next pixel, and its baseline lies on the nearest one: 20.33 and 16.33 at 17 points on
/// a screen of three pixels a point. Flutter goes by whole points in both, 20 and 16, whatever height a style asks for, so that words stood a
/// pixel too high and what holds them was a pixel too low. A line of Chinese, Japanese or Arabic is as high as one of Latin letters on Apple's;
/// in Flutter it grew with the taller font that has the letters, by up to four points.
///
/// More than one line, words in a font of the app's own, and those with a Mac's sizes stay as they are.
class SystemLine extends SingleChildRenderObjectWidget {
  /// Creates it.
  const SystemLine({super.key, required Widget super.child});

  static double? _density(BuildContext context) =>
      inSystemFont(context) && !GlassSizes.isDesktopOf(context)
      ? MediaQuery.devicePixelRatioOf(context)
      : null;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSystemLine(_density(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSystemLine).density = _density(context);
}

class _RenderSystemLine extends RenderShiftedBox implements RawPaintsNothing {
  _RenderSystemLine(this._density) : super(null);

  // Pixels to a point; null where the line stays as it is.
  double? _density;
  set density(double? value) {
    if (value == _density) return;
    _density = value;
    markNeedsLayout();
  }

  // The font's own line and how far its baseline lies under the top, as shares of its size.
  static const _line = 1.1934, _ascent = .9522;

  // How high the line is and where its baseline lies, for the first words found in [object], and those words; null for words of another font.
  (double, double, RenderBox)? _of(RenderObject? object, double density) {
    (InlineSpan?, TextScaler, RenderBox)? words;
    void look(RenderObject o) {
      if (words != null) return;
      switch (o) {
        case RenderParagraph(:final text, :final textScaler):
          words = (text, textScaler, o);
        case RenderEditable(:final text, :final textScaler):
          words = (text, textScaler, o);
        default:
          o.visitChildren(look);
      }
    }

    if (object != null) look(object);
    if (words == null) return null;
    final (span, scaler, box) = words!;
    final style = span?.style, size = style?.fontSize;
    if (style == null ||
        size == null ||
        style.fontFamily != null &&
            style.fontFamily != SystemTextStyle.nameFor(TextDirection.rtl)) {
      return null;
    }
    final shown = scaler.scale(size);
    return (
      (_line * shown * density - .001).ceilToDouble() / density,
      (_ascent * shown * density).roundToDouble() / density,
      box,
    );
  }

  // The size the line takes with a child of [size], in [room], whose baseline lies at [baseline], and how far down the child goes.
  (Size, double) _place(BoxConstraints room, Size size, double? baseline) {
    final density = _density;
    if (density == null || baseline == null) return (size, 0);
    final line = _of(child, density);
    if (line == null) return (size, 0);
    final (high, base, words) = line;
    // Two lines and more; and a font without the system's measures, as a test's.
    if (size.height > 1.7 * high || baseline < base - 1) return (size, 0);
    // The letters are drawn on the whole point of their own box next to the baseline that Flutter tells, by up to half a point beside it.
    final told = words.getDryBaseline(room, TextBaseline.alphabetic) ?? 0;
    return (
      Size(size.width, high),
      base - baseline + told - (told + .5).floorToDouble(),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final room = constraints.copyWith(minHeight: 0);
    return constraints.constrain(
      _place(
        room,
        child.getDryLayout(room),
        _density == null
            ? null
            : child.getDryBaseline(room, TextBaseline.alphabetic),
      ).$1,
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final room = constraints.copyWith(minHeight: 0),
        line = child.getDryBaseline(room, baseline);
    if (line == null || _density == null) return line;
    return line +
        _place(
          room,
          child.getDryLayout(room),
          child.getDryBaseline(room, TextBaseline.alphabetic),
        ).$2;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final room = constraints.copyWith(minHeight: 0);
    child.layout(room, parentUsesSize: true);
    final (all, down) = _place(
      room,
      child.size,
      _density == null
          ? null
          : child.getDistanceToBaseline(
              TextBaseline.alphabetic,
              onlyReal: true,
            ),
    );
    size = constraints.constrain(all);
    (child.parentData! as BoxParentData).offset = Offset(0, down);
  }
}
