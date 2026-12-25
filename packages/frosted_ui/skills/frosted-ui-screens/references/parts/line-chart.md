# Line chart: `FrostedLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`FrostedBarChart`](bar-chart.md) for a few separate amounts.
- [`FrostedAreaChart`](area-chart.md) for an amount that adds up.
- [`FrostedSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`FrostedLineChart(…)`

- `required String label`: Names the chart and period.
- `required List<FrostedChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const <String>[]`: A label for each position along the horizontal axis.
- `String Function(double)? format`: Formats numeric readings.
- `int? current`: The index of the point that is now; null marks none.
- `bool curved = true`: Whether the lines bend smoothly through their points (else straight).
- `double height = 200`: Sets the plot height.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the `labels` are: "Month"); none when null.

## Its pieces

`FrostedChartSeries(label, values, …)`

- `String label`: Its name.
- `List<double?> values`: Its values, first to last; null is a gap.
- `Color? color`: Its text colour; null for the chart's own.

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
