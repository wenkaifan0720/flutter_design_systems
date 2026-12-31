# Line chart: `FrostedLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`FrostedBarChart`](bar-chart.md) for a few separate amounts.
- [`FrostedAreaChart`](area-chart.md) for an amount that adds up.
- [`FrostedSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`FrostedLineChart(…)`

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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [FrostedChartSeries('Balance', balances)],
            label: '$period daily balance',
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
