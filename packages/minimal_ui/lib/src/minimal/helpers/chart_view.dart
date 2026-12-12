/// What Minimal's charts share beside their plots: the readout card over a
/// picked value, and the disclosure that holds a chart's values as a table.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/disclosure.dart' show MinimalDisclosure;
import '../theme.dart';
import 'controls.dart';
import 'styled.dart';

/// The readout's card, over the plot's top beside the guide line: the
/// picked place's [label] and a row for each series' value at it.
class MinimalChartReadout extends StatelessWidget {
  /// A card for [rows] beside the guide at [x] in a plot [width] wide.
  const MinimalChartReadout({
    super.key,
    required this.label,
    required this.rows,
    required this.x,
    required this.width,
  });

  /// The picked place's name, over the rows.
  final String? label;

  /// Each series' name, its value's words and its colour.
  final List<(String, String, Color)> rows;

  /// The guide's x from the plot's left edge.
  final double x;

  /// The plot's width, which the card stays inside.
  final double width;

  static const double _width = 140;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    double measure(String text, TextStyle style) => TextPainter.computeWidth(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    );
    const dot = 6.0, gap = MinimalSpacing.s4 + 2;
    final label = this.label;
    final rowWidth = rows.fold<double>(
      0,
      (widest, row) => math.max(
        widest,
        dot +
            gap +
            measure(row.$1, t.caption) +
            MinimalSpacing.s4 +
            measure(row.$2, t.countFigure),
      ),
    );
    final contentWidth = math.max(
      rowWidth,
      label == null ? 0.0 : measure(label, t.caption.medium),
    );
    final desired = (contentWidth + 2 * (MinimalSpacing.s8 + t.hairline))
        .ceilToDouble();
    final cardWidth = math.min(width, math.max(_width, desired));
    final stackRows =
        rowWidth + 2 * (MinimalSpacing.s8 + t.hairline) > cardWidth;
    final gx = direction == TextDirection.rtl ? width - x : x;
    final left = gx + 8 + cardWidth <= width
        ? gx + 8
        : math.max(0.0, gx - 8 - cardWidth);
    return Positioned(
      left: left,
      top: 0,
      width: cardWidth,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: MinimalSpacing.s8,
              vertical: MinimalSpacing.s4 + 2,
            ),
            decoration: minimalFrame(
              t.shapes.small,
              fill: t.card,
              side: minimalLineSide(t.border, t.hairline),
              shadows: t.shadowSm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null)
                  Text(label, style: t.caption.medium.c(t.foreground)),
                for (final (name, value, colour) in rows)
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: ShapeDecoration(
                          color: colour,
                          shape: const CircleBorder(),
                        ),
                      ),
                      const SizedBox.square(dimension: MinimalSpacing.s4 + 2),
                      if (stackRows)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: t.caption.c(t.mutedForeground)),
                              Text(value, style: t.countFigure.c(t.foreground)),
                            ],
                          ),
                        )
                      else ...[
                        Expanded(
                          child: Text(
                            name,
                            style: t.caption.c(t.mutedForeground),
                          ),
                        ),
                        const SizedBox.square(dimension: MinimalSpacing.s4),
                        Text(value, style: t.countFigure.c(t.foreground)),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The disclosure under a chart that opens its values as a table: shown
/// when [toggle] asks for it or a screen reader's "Show data table" opened
/// it. The chart stays the column's first child either way, so opening the
/// table keeps the reading it was on.
class MinimalChartWithTable extends StatefulWidget {
  /// The chart [chart] builds, with [table] under it.
  const MinimalChartWithTable({
    super.key,
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
  });

  /// The chart, given what opens its table.
  final Widget Function(VoidCallback showTable) chart;

  /// The chart's values as a table.
  final Widget Function() table;

  /// Whether the disclosure shows before a screen reader asks for it.
  final bool toggle;

  /// The chart's height, which gives way in a shorter box.
  final double height;

  @override
  State<MinimalChartWithTable> createState() => _MinimalChartWithTableState();
}

class _MinimalChartWithTableState extends State<MinimalChartWithTable> {
  var _open = false;

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(() => setState(() => _open = true))),
        if (widget.toggle || _open)
          minimalChartTable(
            context,
            open: _open,
            onChanged: (open) => setState(() => _open = open),
            table: widget.table(),
          ),
      ],
    ),
  );
}

/// The disclosure that holds a chart's [table], titled "Show data table".
Widget minimalChartTable(
  BuildContext context, {
  required bool open,
  required ValueChanged<bool> onChanged,
  required Widget table,
}) => Padding(
  padding: const EdgeInsets.only(top: MinimalSpacing.s12),
  child: MinimalDisclosure(
    title: Text(RawWidgetsLocalizations.of(context).chartShowTableLabel),
    expanded: open,
    onExpansionChanged: onChanged,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: table,
    ),
  ),
);

/// A cell of a chart's table, as MinimalTable sets one: the heads in the
/// label's small type, names in the body's, figures in mono at the
/// column's end in the quiet text colour, every row on a hairline.
Widget minimalChartTableCell(
  BuildContext context,
  RawChartTableCellDetails cell,
) {
  final t = context.minimalTheme;
  final figures = cell.column > 0;
  final style = cell.isHeader
      ? t.label.copyWith(fontSize: 11).c(t.mutedForeground)
      : figures
      ? t.mono.c(t.mutedForeground)
      : t.bodySmall.c(t.foreground);
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: minimalLineSide(t.border, t.hairline)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: MinimalSpacing.s12,
        vertical: cell.isHeader ? MinimalSpacing.s4 + 2 : MinimalSpacing.s8,
      ),
      child: Text(
        cell.text,
        textAlign: figures ? TextAlign.end : TextAlign.start,
        style: style,
        // Names and figures on one line height, so a row's rules meet.
        strutStyle: cell.isHeader
            ? null
            : StrutStyle.fromTextStyle(t.bodySmall, forceStrutHeight: true),
      ),
    ),
  );
}
