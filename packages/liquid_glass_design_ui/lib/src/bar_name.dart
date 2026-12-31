import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'cut_words.dart' show CutWords;
import 'fonts.dart' show Fonts;

/// The name of a tab: on one line, in its size, and never smaller. As on an iPhone its letters are set closer where there is less room, and what
/// has no room then is cut off with an ellipsis. A pointer that rests on it brings all of it, as [CutWords] says.
class BarName extends StatelessWidget {
  /// Creates it.
  const BarName(this.name, {super.key, this.spoken, required this.style});

  /// The words.
  final String name;

  /// What a screen reader says instead of them.
  final String? spoken;

  /// Their look, over the one around them.
  final TextStyle style;

  // How much closer an iPhone sets the letters at most, for each point of their size.
  static const _closest = .12;

  // Whether every letter stands alone. Those of Arabic and of India's scripts are joined, and come apart where they are set closer.
  static bool _alone(String name) => name.runes.every(
    (c) => c < 0x600 || c >= 0x1E00 && c < 0xA800 || c >= 0xAC00 && c < 0xFB00,
  );

  @override
  Widget build(BuildContext context) {
    Fonts.follow(context);
    var style = DefaultTextStyle.of(context).style.merge(this.style);
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: name, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size,
        line = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    painter.dispose();
    return CutWords(
      spacing: style.letterSpacing ?? 0,
      child: _Closer(
        size: size,
        line: line,
        builder: (context, room) {
          var closer = 0.0;
          if (room.maxWidth < size.width && _alone(name)) {
            closer = math.min(
              // A little more than it takes, or the last letter would be cut off for a rounding.
              (size.width - room.maxWidth) / name.characters.length + .001,
              _closest * style.fontSize!,
            );
          }
          return Text(
            name,
            semanticsLabel: spoken,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: closer == 0
                ? this.style
                : this.style.copyWith(
                    letterSpacing: (style.letterSpacing ?? 0) - closer,
                  ),
          );
        },
      ),
    );
  }
}

// Builds the name for the room it has, and says before that how much it would like: [size], its letters [line] under the top.
class _Closer extends ConstrainedLayoutBuilder<BoxConstraints> {
  const _Closer({
    required this.size,
    required this.line,
    required super.builder,
  });

  final Size size;
  final double line;

  @override
  RenderAbstractLayoutBuilderMixin<BoxConstraints, RenderBox>
  createRenderObject(BuildContext context) => _RenderCloser(size, line);

  @override
  void updateRenderObject(BuildContext context, _RenderCloser renderObject) =>
      renderObject
        .._line = line
        ..whole = size;
}

class _RenderCloser extends RenderBox
    with
        RenderObjectWithChildMixin<RenderBox>,
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<BoxConstraints, RenderBox> {
  _RenderCloser(this._whole, this._line);

  Size _whole;
  set whole(Size value) {
    if (value == _whole) return;
    _whole = value;
    markNeedsLayout();
  }

  double _line;

  @override
  double computeMinIntrinsicWidth(double height) => _whole.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _whole.width;

  @override
  double computeMinIntrinsicHeight(double width) => _whole.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _whole.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_whole);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => baseline == TextBaseline.alphabetic ? _line : null;

  @override
  void performLayout() {
    runLayoutCallback();
    size = constraints.constrain(
      (child!..layout(constraints, parentUsesSize: true)).size,
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      child?.getDistanceToActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      child?.hitTest(result, position: position) ?? false;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child case final child?) context.paintChild(child, offset);
  }
}
