import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The category labels under a chart's plot, each centred on its own sample at any width. A label takes a second line
/// between its words, never inside one: where that doesn't hold it, every second (or third...) sample is named
/// instead.
class NeumorphicAxisLabels extends StatelessWidget {
  /// Labels under a plot whose samples stand at [middle], [slot] apart.
  const NeumorphicAxisLabels({
    super.key,
    required this.labels,
    required this.middle,
    required this.slot,
    required this.style,
    this.now,
    this.nowStyle,
  });

  /// A label per sample.
  final List<String> labels;

  /// Where sample `i` stands in a row `width` wide, from its left edge.
  final double Function(double width, int i) middle;

  /// The room from one sample to the next in a row `width` wide.
  final double Function(double width) slot;

  /// The labels' text.
  final TextStyle style;

  /// The sample whose label takes [nowStyle] and always shows.
  final int? now;

  /// The text of [now]'s label; [style] when null.
  final TextStyle? nowStyle;

  TextStyle _styleOf(int i) => i == now ? nowStyle ?? style : style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final count = labels.length;
        // More than a space between words parts one label from the next.
        final air = scaler.scale(6);
        double room(int i, int every) {
          final x = middle(width, i);
          return math.max(
            1.0,
            math.min(
              slot(width) * every - air,
              math.min(2 * x, 2 * (width - x)),
            ),
          );
        }

        final painters = [
          for (final (i, label) in labels.indexed)
            TextPainter(
              text: TextSpan(text: label, style: base.merge(_styleOf(i))),
              textAlign: TextAlign.center,
              textDirection: Directionality.of(context),
              textScaler: scaler,
            )..layout(),
        ];
        final kept = now != null && now! >= 0 && now! < count ? now! : 0;
        bool whole(int every) {
          for (var i = kept % every; i < count; i += every) {
            final own = room(i, every);
            if (painters[i].minIntrinsicWidth > own) return false;
            painters[i].layout(maxWidth: own);
            if (painters[i].computeLineMetrics().length > 2) return false;
          }
          return true;
        }

        var every = 1;
        while (every < count && !whole(every)) {
          every++;
        }
        var height = 0.0;
        for (var i = kept % every; i < count; i += every) {
          painters[i].layout(maxWidth: room(i, every));
          height = math.max(height, painters[i].height);
        }
        for (final painter in painters) {
          painter.dispose();
        }
        // The width is the row's own; only the height is the labels'.
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = kept % every; i < count; i += every)
                Positioned(
                  left: middle(width, i) - room(i, every) / 2,
                  top: 0,
                  width: room(i, every),
                  child: Text(
                    labels[i],
                    style: _styleOf(i),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
