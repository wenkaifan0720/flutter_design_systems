# Line chart: `MinimalLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`MinimalBarChart`](bar-chart.md) for a few separate amounts.
- [`MinimalAreaChart`](area-chart.md) for an amount that adds up.
- [`MinimalSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`MinimalLineChart(…)`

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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [MinimalChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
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
