# Line chart: `NeumorphicLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`NeumorphicBarChart`](bar-chart.md) for a few separate amounts.
- [`NeumorphicAreaChart`](area-chart.md) for an amount that adds up.
- [`NeumorphicSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`NeumorphicLineChart(…)`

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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          NeumorphicLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [NeumorphicChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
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
