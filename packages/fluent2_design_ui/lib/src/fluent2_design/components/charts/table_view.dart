import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../accordion/accordion.dart'
    show Fluent2Accordion, Fluent2AccordionItem;

/// A chart and, on request, its readings as a table under it: a screen
/// reader's "Show data table" opens it, and with [toggle] a disclosure
/// under the chart opens and closes it for anyone. Once open, the disclosure
/// stays to close it.
///
/// Plumbing of the charts; pages never place one.
class Fluent2ChartTableFrame extends StatefulWidget {
  /// [chart], and [table] under it once asked for (always offered with
  /// [toggle]).
  const Fluent2ChartTableFrame({
    super.key,
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
    this.minHeight = 96,
  });

  /// The chart, handed what opens the table (for its screen-reader action).
  final Widget Function(VoidCallback showTable) chart;

  /// The table, built once open.
  final Widget Function() table;

  /// Whether the disclosure shows before the table is asked for.
  final bool toggle;

  /// The plot's height, which gives way in a short box down to [minHeight];
  /// 0, the default, for a chart that keeps its size (a pie).
  final double height;

  /// The least the plot shrinks to before the chart is cut.
  final double minHeight;

  @override
  State<Fluent2ChartTableFrame> createState() => _Fluent2ChartTableFrameState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<Object>.has('chart', chart))
      ..add(ObjectFlagProperty<Object>.has('table', table))
      ..add(FlagProperty('toggle', value: toggle, ifTrue: 'toggle'))
      ..add(DoubleProperty('height', height, defaultValue: 0.0))
      ..add(DoubleProperty('minHeight', minHeight, defaultValue: 96.0));
  }
}

class _Fluent2ChartTableFrameState extends State<Fluent2ChartTableFrame> {
  var _open = false;

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    minPlotHeight: widget.minHeight,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(() => setState(() => _open = true))),
        if (widget.toggle || _open) ...[
          const SizedBox(height: Fluent2Spacing.s),
          Fluent2Accordion(
            expanded: {if (_open) 0},
            onExpansionChanged: (_, open) => setState(() => _open = open),
            items: [
              Fluent2AccordionItem(
                value: 0,
                title: RawWidgetsLocalizations.of(context).chartShowTableLabel,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: widget.table(),
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

/// A cell of a chart's table as Fluent's table sets its cells: headings in
/// caption1Strong, rows on neutralStroke2, figures at the end in tabular
/// widths.
Widget fluent2ChartTableCell(
  BuildContext context,
  RawChartTableCellDetails cell,
) {
  final t = context.fluent2Theme;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.colors.neutralStroke2)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacing.s,
        vertical: t.spacing.sNudge,
      ),
      child: Text(
        cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: cell.isHeader
            ? t.caption1Strong.c(t.textPrimary)
            : numeric
            ? t.body1.figuresIn(t).c(t.textPrimary)
            : t.body1.c(t.textPrimary),
      ),
    ),
  );
}
