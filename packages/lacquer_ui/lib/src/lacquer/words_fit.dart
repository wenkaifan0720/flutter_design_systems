// How wide words stand at the reader's text size, so a part can keep a
// heading on its line or a word whole rather than break it.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The widest of [texts] in [style] at the reader's text size: of each
/// text's words, or of each text whole when [whole].
double lacquerWidestWord(
  BuildContext context,
  Iterable<String> texts,
  TextStyle style, {
  bool whole = false,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);
  var widest = 0.0;
  for (final text in texts) {
    for (final word in whole ? [text] : text.split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
  }
  return widest;
}
