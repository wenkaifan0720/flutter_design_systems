# Area chart: `FrostedAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`FrostedLineChart`](line-chart.md) for a value that rises and falls.
- [`FrostedBarChart`](bar-chart.md) for separate amounts.

## How it is made

`FrostedAreaChart(…)`

- `required String label`: Names the chart and period.
- `required List<FrostedChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const <String>[]`: A label for each position along the horizontal axis.
- `String Function(double)? format`: Formats numeric readings.
- `int? current`: The index of the point that is now; null marks none.
- `bool curved = true`: Whether the edges bend smoothly through their points.
- `double height = 200`: Sets the plot height.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the `labels` are: "Month"); none when null.

## Its pieces

`FrostedChartSeries(label, values, …)`

- `String label`: Its name.
- `List<double?> values`: Its values, first to last; null is a gap.
- `Color? color`: Its text colour; null for the chart's own.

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
