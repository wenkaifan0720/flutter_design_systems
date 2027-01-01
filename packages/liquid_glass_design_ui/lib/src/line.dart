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
/// In a font of the app's own, and with a Mac's sizes, one line is as high as that font asks for, and no higher where the letters come from
/// another: with Arabic or Thai words a control grew by up to half. More than one line stays as it is.
class SystemLine extends SingleChildRenderObjectWidget {
  /// Creates it.
  const SystemLine({super.key, required Widget super.child}) : _own = false;

  /// One line no higher than the words' own font asks for, and otherwise as Flutter lays it out.
  const SystemLine.own({super.key, required Widget super.child}) : _own = true;

  final bool _own;

  double? _density(BuildContext context) =>
      !_own && inSystemFont(context) && !GlassSizes.isDesktopOf(context)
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

  // The first words in the child, how they are scaled, and what draws them.
  (InlineSpan?, TextScaler, RenderBox)? get _words {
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

    if (child case final child?) look(child);
    return words;
  }

  // How high the line is and where its baseline lies, for [words], and what draws them; null for words of another font.
  (double, double, RenderBox)? _of(
    (InlineSpan?, TextScaler, RenderBox)? words,
    double density,
  ) {
    if (words == null) return null;
    final (span, scaler, box) = words;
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

  // Whether letters in [text] may come from another font than its own: none of Latin ones do, and an icon is one of its font's own.
  static bool _mayBeOthers(String text) {
    var others = false;
    for (final unit in text.codeUnits) {
      // A line of its own begins, something else stands between the words, or it is an icon.
      if (unit == 0xA || unit >= 0xE000 && unit <= 0xF8FF || unit == 0xFFFC) {
        return false;
      }
      others |= unit > 0x24F;
    }
    return others;
  }

  // How high one line of [words] is in their own font alone and where its baseline lies, if letters of another make a child of [size] higher.
  (double, double)? _ownLine(
    (InlineSpan?, TextScaler, RenderBox)? words,
    Size size,
  ) {
    if (words
        case (
          TextSpan(:final style?) && final span,
          final scaler,
          final RenderParagraph box,
        )
        when _mayBeOthers(span.toPlainText(includeSemanticsLabels: false))) {
      // All of the child is one line.
      final one = box.getDryLayout(const BoxConstraints()).height;
      if ((size.height - one).abs() > .01) return null;
      final own = TextPainter(
        text: TextSpan(text: 'x', style: style),
        textDirection: box.textDirection,
        textScaler: scaler,
        textHeightBehavior: box.textHeightBehavior,
        strutStyle: box.strutStyle,
      )..layout();
      final high = own.height,
          base = own.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      own.dispose();
      return high < size.height ? (high, base) : null;
    }
    return null;
  }

  // The size the line takes with a child of [size], in [room], and how far down the child goes; [baseline] is where that one's lies.
  (Size, double) _place(
    BoxConstraints room,
    Size size,
    double? Function() baseline,
  ) {
    final density = _density, found = _words;
    final line = density == null ? null : _of(found, density);
    if (line == null) {
      if (_ownLine(found, size) case (final high, final base)) {
        if (baseline() case final told?) {
          return (Size(size.width, high), base.roundToDouble() - told.round());
        }
      }
      return (size, 0);
    }
    final told = baseline();
    if (told == null) return (size, 0);
    return _measured(room, size, told, line);
  }

  (Size, double) _measured(
    BoxConstraints room,
    Size size,
    double baseline,
    (double, double, RenderBox) line,
  ) {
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

  // The room for the child. One line with letters of a higher font has as much as it wants: in a control of a fixed height it would be cut off at
  // its foot before it is moved up to where it belongs.
  BoxConstraints _room(BoxConstraints constraints) {
    final room = constraints.copyWith(minHeight: 0);
    if (!room.hasBoundedHeight) return room;
    if (_words case (final InlineSpan span, _, final RenderParagraph box)
        when _mayBeOthers(span.toPlainText(includeSemanticsLabels: false))) {
      final one = box.getDryLayout(const BoxConstraints()).height;
      if (one > room.maxHeight) {
        final free = room.copyWith(maxHeight: double.infinity);
        if ((child!.getDryLayout(free).height - one).abs() < .01) return free;
      }
    }
    return room;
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
    final room = _room(constraints);
    return constraints.constrain(
      _place(
        room,
        child.getDryLayout(room),
        () => child.getDryBaseline(room, TextBaseline.alphabetic),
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
    final room = _room(constraints),
        line = child.getDryBaseline(room, baseline);
    if (line == null) return null;
    return line +
        _place(
          room,
          child.getDryLayout(room),
          () => child.getDryBaseline(room, TextBaseline.alphabetic),
        ).$2;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final room = _room(constraints);
    child.layout(room, parentUsesSize: true);
    final (all, down) = _place(
      room,
      child.size,
      () =>
          child.getDistanceToBaseline(TextBaseline.alphabetic, onlyReal: true),
    );
    size = constraints.constrain(all);
    (child.parentData! as BoxParentData).offset = Offset(0, down);
  }
}
