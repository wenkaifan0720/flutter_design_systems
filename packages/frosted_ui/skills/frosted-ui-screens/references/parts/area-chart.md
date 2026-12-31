# Area chart: `FrostedAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`FrostedLineChart`](line-chart.md) for a value that rises and falls.
- [`FrostedBarChart`](bar-chart.md) for separate amounts.

## How it is made

`FrostedAreaChart(…)`

- `required String label`: The name of the chart for a screen reader.
- `required List<FrostedChartSeries> series`: The series.
- `List<String> labels = const <String>[]`: The labels at the bottom, one for each point.
- `String Function(double)? format`: How a value is written on the axis and read; null writes 1.2k.
- `int? current`: The index of the current point; null for none.
- `bool curved = true`: Whether the lines are curved; false makes them straight.
- `double height = 200`: The height of the chart without its legend.
- `bool showTableToggle = false`: Whether there is a button below the chart that shows its values as a table.
- `String? labelHeader`: The header of the table's first column, as "Month"; null for none.

## Its pieces

`FrostedChartSeries(label, values, …)`: A series for a `FrostedLineChart`, a `FrostedAreaChart` or a `FrostedBarChart`.

- `String label`: Its name.
- `List<double?> values`: Its values.
- `Color? color`: Its colour; null uses one of the chart's.

Used with it: [`FrostedButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [FrostedChartSeries('Spent', totals)],
            label: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
