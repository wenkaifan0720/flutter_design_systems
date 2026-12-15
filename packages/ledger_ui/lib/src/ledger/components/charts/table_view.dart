import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../disclosure/disclosure.dart';

/// Opens the data table of the chart around it: what a chart's "Show data
/// table" (a screen reader's action) calls. Plumbing of the charts.
class LedgerChartShowTable extends InheritedWidget {
  /// Gives [show] to the charts in [child].
  const LedgerChartShowTable({
    required this.show,
    required super.child,
    super.key,
  });

  /// Opens the table.
  final VoidCallback show;

  /// The nearest chart's table opener, if any.
  static VoidCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerChartShowTable>()?.show;

  @override
  bool updateShouldNotify(LedgerChartShowTable oldWidget) =>
      oldWidget.show != show;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<VoidCallback>.has('show', show));
  }
}

/// A chart and, under it, its data table folded in Ledger's disclosure: the
/// line stands when [toggle] is on or once a screen reader asked for the
/// table, which opens it. The chart keeps its place, and what it has
/// picked, either way. Plumbing of the charts.
class LedgerChartWithTable extends StatefulWidget {
  /// [chart] over its [table].
  const LedgerChartWithTable({
    required this.chart,
    required this.table,
    this.toggle = false,
    super.key,
  });

  /// The chart.
  final Widget chart;

  /// Builds the table, as it opens.
  final Widget Function() table;

  /// Whether the disclosure stands for anyone, not only on a screen
  /// reader's ask.
  final bool toggle;

  @override
  State<LedgerChartWithTable> createState() => _LedgerChartWithTableState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<Widget Function()>.has('table', table))
      ..add(FlagProperty('toggle', value: toggle, ifTrue: 'toggle'));
  }
}

class _LedgerChartWithTableState extends State<LedgerChartWithTable> {
  bool _open = false;
  int _asked = 0;

  void _show() => setState(() {
    _open = true;
    _asked++;
  });

  @override
  Widget build(BuildContext context) {
    return RawChartBounds(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerChartShowTable(show: _show, child: widget.chart),
          if (widget.toggle || _asked > 0)
            Padding(
              padding: const EdgeInsets.only(top: LedgerSpacing.s12),
              child: LedgerDisclosure(
                // A screen reader's ask opens it afresh.
                key: ValueKey<int>(_asked),
                title: Text(
                  RawWidgetsLocalizations.of(context).chartShowTableLabel,
                ),
                initiallyOpen: _open,
                onChanged: (open) => _open = open,
                child: widget.table(),
              ),
            ),
        ],
      ),
    );
  }
}

/// A cell of a chart's data table as Ledger's data table sets one: the
/// head in the small capitals over the heavy rule, the names in the body
/// type, the figures in the figures' face at the end, a hairline under
/// each row. Plumbing of the charts.
Widget ledgerChartTableCell(
  BuildContext context,
  RawChartTableCellDetails cell,
) {
  final t = context.ledgerTheme;
  final figure = cell.column > 0;
  final style = cell.isHeader
      ? t.tag.colored(t.textSecondary)
      : figure
      ? t.figureSmall.colored(t.textPrimary)
      : t.body.colored(t.textPrimary);
  return Container(
    padding: EdgeInsetsDirectional.only(
      top: LedgerSpacing.s8,
      bottom: LedgerSpacing.s8,
      start: figure ? LedgerSpacing.s16 : 0,
    ),
    alignment: figure
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    decoration: BoxDecoration(
      border: Border(
        bottom: cell.isHeader
            ? BorderSide(color: t.headRule, width: 1.5)
            : BorderSide(color: t.hairline),
      ),
    ),
    child: Text(
      cell.isHeader
          ? upperCaseFor(cell.text, Localizations.maybeLocaleOf(context))
          : cell.text,
      semanticsLabel: cell.text,
      style: style,
      // One line height across a row's faces, so its rule runs straight.
      strutStyle: cell.isHeader
          ? null
          : StrutStyle.fromTextStyle(t.body, forceStrutHeight: true),
    ),
  );
}
