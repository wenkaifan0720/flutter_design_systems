# Area chart: `MinimalAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) for a value that rises and falls.
- [`MinimalBarChart`](bar-chart.md) for separate amounts.

## How it is made

`MinimalAreaChart(…)`

- `required List<MinimalChartSeries> series`: The series.
- `List<String>? labels`: A short label for each value.
- `RawChartRangeController? range`: Which part is in view, for a chart that people can zoom in; null always shows everything.
- `double? height`: The height of the chart without its labels; null uses the style's size, or 180.
- `bool loading = false`: Whether the data is still loading: it shows a placeholder.
- `String? emptyLabel`: Shown when there are no values; "No data" when null.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? format`: The text of a value; null writes it short, such as `1.2k`.
- `bool showTableToggle = false`: Whether a button under the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`MinimalChartSeries(name, values, …)`: A named series of values for a `MinimalLineChart` or a `MinimalAreaChart`.

- `String name`: Its name in the legend.
- `List<double> values`: Its values, one for each label.
- `Color? color`: Its colour; null uses the next of `minimalChartPalette`.

`RawChartRangeController(value)`: Which part of the x axis is in view, for `RawChart.range`.

- `RawChartRange? value`: The current value stored in this notifier.

Used with it: [`MinimalButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [MinimalChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
