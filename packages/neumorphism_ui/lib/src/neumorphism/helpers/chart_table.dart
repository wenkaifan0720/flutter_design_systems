// A chart's values as a table on request, as every chart of the look offers them.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../holds.dart' show NeumorphicDisclosure;
import '../rows.dart' show NeumorphicRuled;
import '../theme.dart';
import 'part_layout.dart' show NeumorphicColumn, NeumorphicFill, NeumorphicGrow;

/// A chart and, on request, its values as a table under it: a screen reader's "Show data table" opens it, and with
/// [toggle] a disclosure under the chart opens and closes it for anyone. Once open, the disclosure stays to close it.
class NeumorphicChartWithTable extends StatefulWidget {
  /// A chart with its table under it on request.
  const NeumorphicChartWithTable({
    super.key,
    required this.chart,
    required this.table,
    required this.toggle,
    this.grow = false,
  });

  /// The chart, given what opens the table (its `onShowTable`).
  final Widget Function(VoidCallback showTable) chart;

  /// The table, built while it is open.
  final Widget Function() table;

  /// Whether a disclosure under the chart opens the table for anyone.
  final bool toggle;

  /// Whether the chart takes the slack of a stretched column, as a
  /// `NeumorphicGrow` child does (a chart that stands at the well's foot).
  final bool grow;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<Widget Function(VoidCallback)>.has('chart', chart),
      )
      ..add(ObjectFlagProperty<Widget Function()>.has('table', table))
      ..add(FlagProperty('toggle', value: toggle, ifTrue: 'toggle'))
      ..add(FlagProperty('grow', value: grow, ifTrue: 'grow'));
  }

  @override
  State<NeumorphicChartWithTable> createState() =>
      _NeumorphicChartWithTableState();
}

class _NeumorphicChartWithTableState extends State<NeumorphicChartWithTable> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    // The chart stays the column's first child, open or closed, so a screen
    // reader's "Show data table" keeps its place on it. A row with no width
    // to give gets the fill's lone width: a chart has none of its own.
    return NeumorphicFill(
      maxWidth: double.infinity,
      child: RawChartBounds(
        minWidth: 120,
        child: NeumorphicColumn(
          gap: 8,
          children: [
            if (widget.grow)
              NeumorphicGrow(
                child: widget.chart(() => setState(() => _open = true)),
              )
            else
              widget.chart(() => setState(() => _open = true)),
            if (widget.toggle || _open)
              NeumorphicDisclosure(
                title: Text(
                  RawWidgetsLocalizations.of(context).chartShowTableLabel,
                ),
                expanded: _open,
                onExpansionChanged: (open) => setState(() => _open = open),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: widget.table(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A cell of a chart's table, as `NeumorphicTable` sets one: the headings in the caption's type, the rows parted by
/// the look's crease, figures at the end in tabular widths.
Widget neumorphicChartTableCell(
  BuildContext context,
  RawChartTableCellDetails cell,
) {
  final t = NeumorphicTheme.of(context);
  final numeric = cell.column > 0;
  final text = Padding(
    padding: cell.isHeader
        ? const EdgeInsets.fromLTRB(12, 0, 12, 10)
        : const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    child: Text(
      cell.text,
      textAlign: numeric ? TextAlign.end : TextAlign.start,
      style: cell.isHeader
          ? t.textTheme.caption
          : numeric
          ? t.textTheme.body.tabular
          : t.textTheme.body,
    ),
  );
  return cell.isHeader
      ? text
      : NeumorphicRuled(rule: cell.row > 1, child: text);
}
