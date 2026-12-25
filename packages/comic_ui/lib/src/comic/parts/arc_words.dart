/// The words in the middle of a gauge's and a dial's arc.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWholeLetters;

/// The reading in the middle of an arc over what it measures. The reading
/// shrinks to stay inside the arc, the label never under its own size: a long
/// one wraps onto a second line where there is room for it and ends in an
/// ellipsis.
class ComicArcWords extends StatelessWidget {
  /// [reading] over [label].
  const ComicArcWords({
    super.key,
    required this.reading,
    required this.readingStyle,
    required this.label,
    required this.labelStyle,
  });

  /// The value, written.
  final String reading;

  /// The reading's style.
  final TextStyle readingStyle;

  /// What it measures; null, the reading alone.
  final String? label;

  /// The label's style.
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(reading, maxLines: 1, style: readingStyle),
    );
    final label = this.label;
    if (label == null) return Center(child: number);
    final ambient = DefaultTextStyle.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    Size sizeOf(
      String text,
      TextStyle style,
      TextScaler scaler, {
      int lines = 1,
      double width = double.infinity,
    }) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: ambient.style.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: lines,
        textHeightBehavior:
            DefaultTextHeightBehavior.maybeOf(context) ??
            ambient.textHeightBehavior,
      )..layout(maxWidth: width);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    return LayoutBuilder(
      builder: (context, box) {
        final room = box.biggest;
        // The label grows with the reader's text while its longest word fits
        // and a line of it leaves the reading half the room.
        final line = sizeOf(label, labelStyle, TextScaler.noScaling).height;
        final word = label
            .split(' ')
            .map((w) => sizeOf(w, labelStyle, TextScaler.noScaling).width)
            .reduce(math.max);
        final grown = scaler.clamp(
          maxScaleFactor: math.max(
            1,
            math.min(room.height / 2 / line, room.width / word),
          ),
        );
        final one = sizeOf(label, labelStyle, grown);
        final two = sizeOf(
          label,
          labelStyle,
          grown,
          lines: 2,
          width: room.width,
        ).height;
        final figure = sizeOf(reading, readingStyle, scaler);
        final tall = figure.height * math.min(1, room.width / figure.width);
        final wraps =
            one.width > room.width &&
            word <= room.width &&
            room.height - two >= math.min(tall, room.height * 0.4);
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    0,
                    room.height - (wraps ? two : one.height),
                  ),
                ),
                child: number,
              ),
              RawWholeLetters(
                child: Text(
                  label,
                  maxLines: wraps ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  textScaler: grown,
                  style: labelStyle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
