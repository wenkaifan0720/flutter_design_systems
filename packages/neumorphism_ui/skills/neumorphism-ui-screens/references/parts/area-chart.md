# Area chart: `NeumorphicAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`NeumorphicLineChart`](line-chart.md) for a value that rises and falls.
- [`NeumorphicBarChart`](bar-chart.md) for separate amounts.

## How it is made

`NeumorphicAreaChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<NeumorphicChartSeries> series`: The series, drawn on the same scale.
- `List<String> labels = const []`: The labels of the horizontal axis, one for each value.
- `NeumorphicChartBand? band`: A range of values to mark behind the series, such as a target; null marks none.
- `String? summary`: A sentence on what the data shows, for a screen reader; null makes one from the values.
- `double height = 180`: The height of the chart without its labels.
- `String Function(double)? format`: Writes a value with its unit; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

Has to be true: `height > 0`.

## Its pieces

`NeumorphicChartBand(low, high, …)`: A range of values to mark behind the series of a chart, such as a target.

- `double low`: The smallest value of the range.
- `double high`: The largest value of the range.
- `String? label`: The name of the range; null for none.

Has to be true: `low <= high`.

`NeumorphicChartSeries(label, values)`: A series of a chart: a name and its values.

- `String label`: Its name.
- `List<double?> values`: The values, in order.

Used with it: [`NeumorphicButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [NeumorphicChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
