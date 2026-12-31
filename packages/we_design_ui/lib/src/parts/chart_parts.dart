import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import 'common.dart';
import 'scroll_area.dart';

// What the charts share. Not exported.

/// The colour of the series at [index].
Color weSeriesColor(WeColors c, int index, int count) {
  final green = c.isDark && c.accent == WeColors.dark.accent
      ? const Color(0xFF2AAE67)
      : c.accent;
  final all = [green, c.indigo, c.warning, c.purple, c.blue, c.yellow];
  return RawPalette.seriesColor(all, index, on: [c.card], ratio: 3);
}

/// The style of the small texts around a chart.
TextStyle weChartLabels(WePart part) => part.text(
  part.type.caption.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(part.colors.inkMuted),
);

/// A row of the box with the values.
@immutable
class WeReadoutRow {
  /// A row with [value].
  const WeReadoutRow({this.mark, this.label, required this.value});

  /// The colour sample of the series.
  final Widget? mark;

  /// The name of the series.
  final String? label;

  /// The value as text.
  final String value;
}

/// The focus ring around the area of a chart.
class WePlotFocus extends StatelessWidget {
  /// A focus ring around [plot] while [part] has the focus.
  const WePlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final WePart part;

  /// The area of the chart without the texts.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(5),
    child: IgnorePointer(
      child: WeFocusFrame(
        part: part,
        radius: part.corners.control,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The box with the values of the picked point, over a chart.
class WeReadout extends StatelessWidget {
  /// A box with [title] and [rows], above [anchor], or beside it when there is
  /// no space.
  const WeReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final WePart part;

  /// Where the picked point is.
  final Rect anchor;

  /// The space between [anchor] and the box.
  final double gap;

  /// The value of x as text.
  final String title;

  /// The values.
  final List<WeReadoutRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final text = part.type.secondary;
    final quiet = text.copyWith(color: c.inkMuted);
    final value = text.copyWith(
      color: c.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Over(anchor, gap, part.direction),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: WeSurface(
                face: WeFace(
                  fill: c.raised,
                  radius: part.corners.menu,
                  lift: 1,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title.isNotEmpty) Text(title, style: quiet),
                      for (final row in rows)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (row.mark != null) ...[
                              row.mark!,
                              const SizedBox(width: 6),
                            ],
                            if (row.label != null) ...[
                              Flexible(child: Text(row.label!, style: quiet)),
                              const SizedBox(width: 12),
                            ],
                            Text(row.value, style: value),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Places a readout over its mark, or where that has no room beside it, on the
// side the words run to first.
class _Over extends SingleChildLayoutDelegate {
  const _Over(this.anchor, this.gap, this.direction);

  final Rect anchor;
  final double gap;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    double within(double at, double room) => math.max(0, math.min(at, room));
    final over = anchor.top - gap - child.height;
    if (over >= -12) {
      return Offset(
        within(anchor.center.dx - child.width / 2, size.width - child.width),
        over,
      );
    }
    final right = anchor.right + gap;
    final left = anchor.left - gap - child.width;
    final fitsRight = right + child.width <= size.width;
    final toRight = direction == TextDirection.ltr
        ? fitsRight || left < 0
        : left < 0 && fitsRight;
    return Offset(
      within(toRight ? right : left, size.width - child.width),
      within(anchor.top - 6, size.height - child.height),
    );
  }

  @override
  bool shouldRelayout(_Over old) =>
      old.anchor != anchor || old.gap != gap || old.direction != direction;
}

/// The names of the series, below a chart.
class WeChartLegend extends StatelessWidget {
  /// The names in [entries].
  const WeChartLegend({super.key, required this.part, required this.entries});

  /// The chart.
  final WePart part;

  /// A colour sample and a name for each series.
  final List<(Widget, String)> entries;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 20,
      runSpacing: 6,
      children: [
        for (final (mark, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: part.text(
                    part.type.caption,
                    part.ink(part.colors.inkMuted),
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

/// The colour sample of a bar, a slice or a cell.
class WeSwatch extends StatelessWidget {
  /// A dot in [color].
  const WeSwatch(this.color, {super.key});

  /// The colour.
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

/// Paints [words] at [at]. With [along] and [across] at 0 this is their start,
/// at 1 their end.
void weDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
