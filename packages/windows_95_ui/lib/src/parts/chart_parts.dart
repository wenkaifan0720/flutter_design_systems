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

// The dark ones of a screen with sixteen colours, in an order in which
// neighbours differ for everybody.
const List<Color> _light = [
  Color(0xFF000080),
  Color(0xFF008080),
  Color(0xFF800000),
  Color(0xFF808000),
  Color(0xFF800080),
  Color(0xFF008000),
];
const List<Color> _dark = [
  Color(0xFF5088F0),
  Color(0xFF20A8A0),
  Color(0xFFC84848),
  Color(0xFFB0A030),
  Color(0xFFB868D8),
  Color(0xFF48A848),
];

/// The colour of the series at [index] in a chart.
Color win95SeriesColor(Win95Colors c, int index) =>
    (c.isDark ? _dark : _light)[index % _light.length];

/// Whether the series at [index] is hatched, as the colours have run out.
bool win95IsHatched(int index) => index ~/ _light.length % 2 == 1;

/// Fills a row of pixels for the series at [index].
void win95SeriesRow(
  Win95Canvas canvas,
  Win95Colors c,
  int index,
  int x,
  int y,
  int width, {
  bool isLit = false,
}) {
  final color = win95SeriesColor(c, index);
  canvas.rect(
    x,
    y,
    width,
    1,
    isLit ? Color.lerp(color, const Color(0xFFFFFFFF), .35)! : color,
  );
  if (!win95IsHatched(index)) return;
  for (var at = x + (4 - (x + y) % 4) % 4; at < x + width; at += 4) {
    canvas.rect(at, y, 1, 1, c.field);
  }
}

/// The square of a series in a legend.
class Win95Swatch extends StatelessWidget {
  const Win95Swatch(this.index, {super.key, this.color}) : _isLined = null;

  /// The mark of the points of a series, on a piece of its line.
  const Win95Swatch.mark(this.index, {super.key, required bool this._isLined})
    : color = null;

  final int index;
  final Color? color;

  // Null for the square.
  final bool? _isLined;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final times = win95TimesOf(context, Win95Theme.of(context).textTheme.body);
    if (_isLined case final isLined?) {
      final width = (isLined ? 17 : 11) * times;
      return Win95Paint(
        size: (width, 11 * times),
        painter: (canvas) {
          if (isLined) {
            canvas.rect(
              0,
              5 * times,
              width,
              math.max(2, times),
              win95SeriesColor(c, index),
            );
          }
          win95Mark(
            canvas,
            c,
            index,
            width ~/ 2,
            canvas.height ~/ 2,
            times: times,
          );
        },
      );
    }
    return Win95Paint(
      size: (11 * times, 11 * times),
      painter: (canvas) {
        final size = canvas.width;
        canvas.rect(0, 0, size, size, c.fieldText);
        for (var y = 1; y < size - 1; y++) {
          if (color case final color?) {
            canvas.rect(1, y, size - 2, 1, color);
          } else {
            win95SeriesRow(canvas, c, index, 1, y, size - 2);
          }
        }
      },
    );
  }
}

/// The names of the series below a chart.
class Win95Legend extends StatelessWidget {
  const Win95Legend(this.labels, {super.key, required this.isLined});

  final List<String> labels;

  /// Whether a line joins the points.
  final bool isLined;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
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
                Win95Swatch.mark(i, isLined: isLined),
                Flexible(
                  child: win95Label(
                    context,
                    Text(label),
                    style: theme.textTheme.caption,
                    color: theme.colors.text,
                    maxLines: null,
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
class Win95Readout extends StatelessWidget {
  const Win95Readout({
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
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = theme.textTheme.caption;
    final bold = words.copyWith(fontWeight: FontWeight.w700);
    Widget label(String text, TextStyle style) =>
        win95Label(context, Text(text), style: style, color: c.onTooltip);
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Beside(anchor, gap, grid),
            child: Win95Paint(
              painter: (canvas) {
                final w = canvas.width, h = canvas.height;
                canvas
                  ..rect(0, 0, w, h, c.tooltip)
                  ..outline(0, 0, w, h, c.onTooltip);
              },
              child: win95Padding(
                context,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?) label(title, bold),
                    for (final (index, name, value) in rows)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: grid.size(5),
                        children: [
                          if (index != null) Win95Swatch(index),
                          if (name != null) Flexible(child: label(name, words)),
                          label(value, title == null ? bold : words),
                        ],
                      ),
                  ],
                ),
                start: 4,
                top: 2,
                end: 4,
                bottom: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

double _snap(Win95Grid grid, double at) => grid.size(grid.round(at));

class _Beside extends SingleChildLayoutDelegate {
  const _Beside(this.anchor, this.gap, this.grid);

  final Rect anchor;
  final double gap;
  final Win95Grid grid;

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

/// Draws a dotted line across a chart, at the height of a label.
void win95GridLine(Win95Canvas canvas, Win95Colors c, int x, int y, int width) {
  for (var at = x; at < x + width; at += 2) {
    canvas.rect(at, y, 1, 1, c.isDark ? c.light : c.shadow);
  }
}

/// The scales of a chart in pixels: lines across it, and its labels.
class Win95Scales extends StatelessWidget {
  const Win95Scales({super.key, required this.details, required this.style});

  final RawChartDetails details;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final grid = Win95Grid.of(context);
    final plot = details.plotArea;
    final rtl = details.textDirection == TextDirection.rtl;
    final line = grid.size(win95LineOf(context, style));
    final ink = style.copyWith(color: c.fieldText);
    final widths = [
      for (final tick in details.xTicks)
        grid.size(win95WidthOf(context, tick.label, ink)),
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
          child: Win95Paint(
            painter: (canvas) {
              final from = grid.round(
                rtl ? details.size.width - plot.right : plot.left,
              );
              final width = grid.round(plot.width);
              final top = grid.round(plot.top), foot = grid.round(plot.bottom);
              for (final tick in details.yTicks) {
                final y = grid.round(tick.position);
                if (y != foot) win95GridLine(canvas, c, from + 2, y, width - 2);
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
            child: win95Label(
              context,
              Text(details.yTicks[i].label, softWrap: false),
              style: style,
              color: c.fieldText,
              alignment: AlignmentDirectional.centerEnd,
            ),
          ),
        for (var i = 0; i < starts.length; i += step)
          Positioned(
            left: _snap(grid, starts[i]),
            top: _snap(grid, plot.bottom) + grid.size(5),
            child: win95Label(
              context,
              Text(details.xTicks[i].label, softWrap: false),
              style: style,
              color: c.fieldText,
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
final List<Map<String, Win95Bitmap>> _pictures = [
  for (final rows in _marks) Win95Bitmap.layers(rows),
];

/// The mark of a point of the series at [index]: a shape of its own for each.
void win95Mark(
  Win95Canvas canvas,
  Win95Colors c,
  int index,
  int x,
  int y, {
  int times = 1,
}) {
  final half = 7 * times ~/ 2;
  for (final MapEntry(key: letter, value: shape)
      in _pictures[index % _pictures.length].entries) {
    canvas.bitmap(
      shape,
      x - half,
      y - half,
      letter == 'I' ? c.fieldText : win95SeriesColor(c, index),
      times: times,
    );
  }
}

/// Draws the line of a series, two pixels thick.
void win95SeriesLine(
  Win95Canvas canvas,
  Win95Colors c,
  int index,
  List<(int, int)> points,
) {
  for (var i = 1; i < points.length; i++) {
    win95Line(
      canvas,
      points[i - 1],
      points[i],
      win95SeriesColor(c, index),
      thick: 2,
    );
  }
}
