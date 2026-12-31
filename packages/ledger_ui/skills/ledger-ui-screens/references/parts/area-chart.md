# Area chart: `LedgerCumulativeChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`LedgerMonthLine`](line-chart.md) for a value that rises and falls.
- [`LedgerMonthBars`](bar-chart.md) for separate amounts.

## How it is made

`LedgerCumulativeChart(…)`

- `required List<double> cumulative`: What was spent by the end of each day, up to today.
- `required double budget`: The budget of the month.
- `required int days`: How many days the month has.
- `required double high`: The value at the top of the chart.
- `required List<LedgerGridLine> grid`: The dotted lines across, with their values.
- `required Widget budgetLabel`: The text at the line of the budget.
- `LedgerChartNote? note`: A note at one of the days.
- `required DateTime month`: The month it shows; the day is not used.
- `double? height`: The height; null follows the width.
- `String? semanticLabel`: The name for a screen reader.
- `bool showTableToggle = false`: Whether there is a button below the chart that opens its values as a table.
- `String? labelHeader`: The heading of the first column of that table, such as "Month"; null shows none.

Has to be true: `days >= 1`; `height == null || height > 0`.

## Its pieces

`LedgerChartNote(index, text, …)`: A note above a point of a chart.

- `int index`: The point it belongs to.
- `String text`: The text on a phone.
- `required double lift`: How far above the point it is on a phone.
- `double? deskLift`: How far above the point it is from 1024 wide.
- `String? deskText`: The text from 1024 wide.

`LedgerGridLine(value, label)`: A line across a chart with its value.

- `double value`: The value at which the line is.
- `String label`: The text at the end of the line.

Used with it: [`LedgerButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          LedgerCumulativeChart(
            cumulative: totals,
            budget: 120,
            budgetLabel: Text('Budget 120'),
            days: alternate ? 28 : 31,
            high: 150,
            grid: const [LedgerGridLine(60, '60'), LedgerGridLine(120, '120')],
            month: DateTime(2025, alternate ? 2 : 1),
            semanticLabel:
                '$period cumulative spending: ${totals.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
