// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sparkline.dart';

// After the accent: orange, purple, green, blue and red, in an order in which
// neighbours differ for everybody.
const List<Color> _light = [
  Color(0xFFCC6600),
  Color(0xFF993399),
  Color(0xFF339933),
  Color(0xFF0099CC),
  Color(0xFFCC3333),
];
const List<Color> _dark = [
  Color(0xFFCC7722),
  Color(0xFFAA55BB),
  Color(0xFF33BB77),
  Color(0xFF3399DD),
  Color(0xFFCC5555),
];

/// The colour of the series at [index] in a chart.
Color macOs9SeriesColor(MacOs9Colors c, int index) =>
    switch (index % (_light.length + 1)) {
      0 => c.accent.dark,
      final i => (c.isDark ? _dark : _light)[i - 1],
    };

/// Whether the series at [index] is hatched, as the colours have run out.
bool macOs9IsHatched(int index) => index ~/ (_light.length + 1) % 2 == 1;

/// Fills a row of pixels for the series at [index].
void macOs9SeriesRow(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int index,
  int x,
  int y,
  int width, {
  bool isLit = false,
}) {
  final color = macOs9SeriesColor(c, index);
  canvas.rect(
    x,
    y,
    width,
    1,
    isLit && y.isEven ? Color.lerp(color, c.shades[0], .4)! : color,
  );
  if (!macOs9IsHatched(index)) return;
  for (var at = x + (4 - (x + y) % 4) % 4; at < x + width; at += 4) {
    canvas.rect(at, y, 1, 1, c.list);
  }
}

/// The square of a series in a legend.
class MacOs9Swatch extends StatelessWidget {
  const MacOs9Swatch(this.index, {super.key, this.color});

  final int index;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final times = macOs9TimesOf(
      context,
      MacOs9Theme.of(context).textTheme.body,
    );
    return MacOs9Paint(
      size: (11 * times, 11 * times),
      painter: (canvas) {
        final size = canvas.width;
        canvas.rect(0, 0, size, size, c.fieldText);
        for (var y = 1; y < size - 1; y++) {
          if (color case final color?) {
            canvas.rect(1, y, size - 2, 1, color);
          } else {
            macOs9SeriesRow(canvas, c, index, 1, y, size - 2);
          }
        }
      },
    );
  }
}

/// The names of the series below a chart.
class MacOs9Legend extends StatelessWidget {
  const MacOs9Legend(this.labels, {super.key});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    return ExcludeSemantics(
      child: RawWrap(
        spacing: grid.size(14),
        runSpacing: grid.size(4),
        children: [
          for (final (i, label) in labels.indexed)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: grid.size(5),
              children: [
                MacOs9Swatch(i),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.caption.copyWith(
                      color: theme.colors.text,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// What a chart says about the place under the pointer, in a small box near it.
class MacOs9Readout extends StatelessWidget {
  const MacOs9Readout({
    super.key,
    required this.anchor,
    this.gap = 8,
    this.title,
    required this.rows,
  });

  final Rect anchor;
  final double gap;
  final String? title;

  /// The index of a series, its name and its value. The first two can be null.
  final List<(int?, String?, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final words = theme.textTheme.caption.copyWith(color: c.fieldText);
    final bold = words.copyWith(fontWeight: FontWeight.w700);
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Beside(anchor, gap, grid),
            child: MacOs9Paint(
              painter: (canvas) {
                final w = canvas.width, h = canvas.height;
                canvas
                  ..rect(2, 2, w - 2, h - 2, const Color(0x55000000))
                  ..rect(0, 0, w - 2, h - 2, c.isDark ? c.shades[14] : c.text)
                  ..rect(
                    1,
                    1,
                    w - 4,
                    h - 4,
                    c.isDark ? c.shades[9] : const Color(0xFFFFFFCC),
                  );
              },
              child: macOs9Padding(
                context,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?) Text(title, style: bold),
                    for (final (index, name, value) in rows)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: grid.size(5),
                        children: [
                          if (index != null) MacOs9Swatch(index),
                          if (name != null)
                            Flexible(child: Text(name, style: words)),
                          Text(value, style: title == null ? bold : words),
                        ],
                      ),
                  ],
                ),
                start: 6,
                top: 3,
                end: 8,
                bottom: 5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

double _snap(MacOs9Grid grid, double at) => grid.size(grid.round(at));

class _Beside extends SingleChildLayoutDelegate {
  const _Beside(this.anchor, this.gap, this.grid);

  final Rect anchor;
  final double gap;
  final MacOs9Grid grid;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final right = anchor.right + gap, left = anchor.left - gap - child.width;
    final beside = right + child.width <= size.width || left < 0 ? right : left;
    return Offset(
      _snap(grid, beside.clamp(0, math.max(0, size.width - child.width))),
      _snap(
        grid,
        (anchor.top - child.height - gap / 2).clamp(
          0,
          math.max(0, size.height - child.height),
        ),
      ),
    );
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.anchor != anchor || old.gap != gap || old.grid != grid;
}

/// The scales of a chart in pixels: lines across it, and its labels.
class MacOs9Scales extends StatelessWidget {
  const MacOs9Scales({super.key, required this.details, required this.style});

  final RawChartDetails details;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final plot = details.plotArea;
    final rtl = details.textDirection == TextDirection.rtl;
    final line = grid.size(macOs9LineOf(context, style));
    final ink = style.copyWith(color: c.fieldText);
    final widths = [
      for (final tick in details.xTicks)
        grid.size(macOs9WidthOf(context, tick.label, ink)),
    ];
    final starts = [
      for (final (i, tick) in details.xTicks.indexed)
        math.max<double>(
          grid.size(4),
          math.min(
            tick.position - widths[i] / 2,
            details.size.width - widths[i] - grid.size(4),
          ),
        ),
    ];
    final step = RawScaleTick.labelStep([
      for (final (i, start) in starts.indexed) (start, start + widths[i]),
    ], gap: grid.size(6));
    final rows = [
      for (final tick in details.yTicks)
        (tick.position - line / 2, tick.position + line / 2),
    ];
    final rowStep = RawScaleTick.labelStep(rows);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: MacOs9Paint(
            painter: (canvas) {
              final from = grid.round(
                rtl ? details.size.width - plot.right : plot.left,
              );
              final width = grid.round(plot.width);
              final top = grid.round(plot.top), foot = grid.round(plot.bottom);
              for (final tick in details.yTicks) {
                final y = grid.round(tick.position);
                if (y != foot) {
                  canvas.rect(from, y, width, 1, c.shades[c.isDark ? 11 : 12]);
                }
                canvas.rect(from - 3, y, 3, 1, c.fieldText);
              }
              canvas
                ..rect(from, top, 1, foot - top, c.fieldText)
                ..rect(from, foot, width, 1, c.fieldText);
              for (var i = 0; i < starts.length; i += step) {
                final at = details.xTicks[i].position;
                canvas.rect(
                  grid.round(rtl ? details.size.width - at : at),
                  foot + 1,
                  1,
                  3,
                  c.fieldText,
                );
              }
            },
            child: const SizedBox.expand(),
          ),
        ),
        for (var i = 0; i < rows.length; i += rowStep)
          Positioned(
            top: _snap(grid, rows[i].$1),
            left: rtl ? plot.right + grid.size(6) : 0,
            right: rtl ? 0 : details.size.width - plot.left + grid.size(6),
            child: Text(
              details.yTicks[i].label,
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.end,
              style: ink,
            ),
          ),
        for (var i = 0; i < starts.length; i += step)
          Positioned(
            left: _snap(grid, starts[i]),
            top: _snap(grid, plot.bottom) + grid.size(5),
            child: Text(
              details.xTicks[i].label,
              maxLines: 1,
              softWrap: false,
              style: ink,
            ),
          ),
      ],
    );
  }
}

const List<List<String>> _marks = [
  ['IIIIIII', 'IfffffI', 'IfffffI', 'IfffffI', 'IfffffI', 'IfffffI', 'IIIIIII'],
  ['...I...', '..IfI..', '.IfffI.', 'IfffffI', '.IfffI.', '..IfI..', '...I...'],
  ['..III..', '.IfffI.', 'IfffffI', 'IfffffI', 'IfffffI', '.IfffI.', '..III..'],
  ['IIIIIII', 'IfffffI', '.IfffI.', '.IfffI.', '..IfI..', '..IfI..', '...I...'],
  ['...I...', '..IfI..', '..IfI..', '.IfffI.', '.IfffI.', 'IfffffI', 'IIIIIII'],
  ['II...II', 'IfI.IfI', '.IfIfI.', '..IfI..', '.IfIfI.', 'IfI.IfI', 'II...II'],
];
final List<MacOs9Picture> _pictures = [
  for (final rows in _marks) MacOs9Picture(rows),
];

/// The mark of a point of the series at [index]: a shape of its own for each.
void macOs9Mark(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int index,
  int x,
  int y, {
  bool isLarge = false,
}) => canvas.picture(
  _pictures[index % _pictures.length],
  x - (isLarge ? 7 : 3),
  y - (isLarge ? 7 : 3),
  c.copyWith(
    text: c.fieldText,
    shades: [...c.shades.take(15), macOs9SeriesColor(c, index)],
  ),
  times: isLarge ? 2 : 1,
);

/// Draws the line of a series, two pixels thick.
void macOs9SeriesLine(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int index,
  List<(int, int)> points,
) {
  for (var i = 1; i < points.length; i++) {
    macOs9Line(
      canvas,
      points[i - 1],
      points[i],
      macOs9SeriesColor(c, index),
      thick: 2,
    );
  }
}
