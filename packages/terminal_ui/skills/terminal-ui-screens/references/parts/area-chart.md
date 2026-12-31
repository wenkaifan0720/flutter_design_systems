# Area chart: `TermAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`TermLineChart`](line-chart.md) for a value that rises and falls.
- [`TermBarChart`](bar-chart.md) for separate amounts.

## How it is made

`TermAreaChart(…)`

- `required List<TermSeries> series`: The lines.
- `int lines = 8`: Its height, in lines of the grid.
- `double? min`: The value at the bottom; null takes 0.
- `double? max`: The value at the top; null takes the greatest one.
- `(String, String)? xLabels`: The labels below the start and the end.
- `String? semanticLabel`: What it shows, as the name for a screen reader; null reads the names of the lines.
- `bool showTableToggle = false`: Whether there is a button below the chart that opens its values as a table.
- `String? labelHeader`: The heading of the first column of that table; null shows none.

## Its pieces

`TermSeries(…)`: A line of a `TermLineChart` or a `TermAreaChart`.

- `required String label`: Its name in the legend.
- `required List<double> values`: Its values, the oldest first.
- `Color? color`: Its colour; null takes the next one of the palette.

Used with it: [`TermButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermAreaChart(
            series: [TermSeries(label: 'Spent', values: totals)],
            xLabels: ('Day 1', 'Day 4'),
            lines: 6,
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
