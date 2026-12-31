import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import 'common.dart';
import 'scroll_area.dart';

// What the charts share. Not exported.

/// The colour of the series numbered [index]: the accent colour for the first,
/// and others after it.
Color hyperSeriesColor(HyperPart part, int index) => RawPalette.seriesColor(
  [
    part.look.backgroundColor ?? part.accent,
    ...part.colors.isDark ? _onDark : _onLight,
  ],
  index,
  on: [hyperChartGround(part)],
  ratio: 3,
);

const _onLight = [
  Color(0xFFF08A00),
  Color(0xFF12A594),
  Color(0xFF8B62E8),
  Color(0xFFDB4C7E),
];
const _onDark = [
  Color(0xFFFFA733),
  Color(0xFF2FC7B4),
  Color(0xFFA98BF5),
  Color(0xFFEF7BA3),
];

/// The colour behind a chart.
Color hyperChartGround(HyperPart part) => part.ground == HyperGroundKind.page
    ? part.colors.page
    : part.ground.cardColor(part.colors);

/// The text style of the labels around a chart.
TextStyle hyperChartLabels(HyperPart part) => part.text(
  part.theme.textTheme.secondary.copyWith(
    fontSize: 11,
    height: 14 / 11,
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(part.isStrong ? part.colors.inkMuted : part.colors.inkFaint),
);

/// A bar or a cell of a chart that is chosen, which fades in above the others.
class HyperPickedPiece extends StatelessWidget {
  /// One at [rect].
  const HyperPickedPiece({
    super.key,
    required this.rect,
    required this.part,
    required this.face,
  });

  /// Where it is in the chart.
  final Rect rect;

  /// The chart's style and states.
  final HyperPart part;

  /// How it looks when it is open.
  final HyperFace face;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: rect,
    child: HyperFadeIn(
      child: HyperSurface(
        face: face,
        feel: part.feel,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// Fades in [child] when it appears. A pointer goes through it.
class HyperFadeIn extends StatelessWidget {
  /// Fades [child] in.
  const HyperFadeIn({super.key, required this.child});

  /// What appears.
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: child,
    ),
  );
}

/// A line of a [HyperReadout].
@immutable
class HyperReadoutRow {
  /// The [value] of [label], with [mark] before it.
  const HyperReadoutRow({this.mark, this.label, required this.value});

  /// The mark of the series.
  final Widget? mark;

  /// The name of the series.
  final String? label;

  /// The value as text.
  final String value;
}

/// The line around a chart that has the keyboard focus.
class HyperPlotFocus extends StatelessWidget {
  /// A line around [plot] while [part] has the focus.
  const HyperPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final HyperPart part;

  /// Where the values are drawn in the chart.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(5),
    child: IgnorePointer(
      child: HyperFocusFrame(
        part: part,
        radius: 14,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The small panel with the values of the chosen point. A pointer goes through
/// it.
class HyperReadout extends StatelessWidget {
  /// The [rows] below [title], above [anchor], or beside it if there is no
  /// space above.
  const HyperReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final HyperPart part;

  /// Where the point is that it belongs to.
  final Rect anchor;

  /// The distance from [anchor].
  final double gap;

  /// Where the point is along x, as text.
  final String title;

  /// The values.
  final List<HyperReadoutRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final text = part.theme.textTheme.secondary;
    final quiet = text.copyWith(color: c.inkMuted);
    final value = text.copyWith(
      color: c.ink,
      fontVariations: const [FontVariation.weight(560)],
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Over(anchor, gap, part.direction),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: HyperSurface(
                face: HyperFace(
                  fill: c.menu,
                  material: HyperMaterial.glass,
                  radius: 14 * part.feel.corners!,
                  smooth: HyperFace.soft,
                  lift: HyperLift.low,
                ),
                feel: part.feel,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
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
                              const SizedBox(width: 7),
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

/// The names of the series below a chart.
class HyperChartLegend extends StatelessWidget {
  /// The names in [entries].
  const HyperChartLegend({
    super.key,
    required this.part,
    required this.entries,
  });

  /// The chart.
  final HyperPart part;

  /// The mark and the name of each series.
  final List<(Widget, String)> entries;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 18,
      runSpacing: 6,
      children: [
        for (final (mark, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  style: part.text(
                    part.theme.textTheme.secondary.copyWith(fontSize: 13),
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

/// The mark of a column, a slice or a cell: a dot in its colour.
class HyperSwatch extends StatelessWidget {
  /// A dot of [color].
  const HyperSwatch(this.color, {super.key});

  /// Its colour.
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// Paints [words] in [style] at [at]. [along] and [across] say which point of
/// the text is there, from 0 for its start to 1 for its end.
void hyperDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
