# Line chart: `BrutalLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`BrutalBarChart`](bar-chart.md) for a few separate amounts.
- [`BrutalAreaChart`](area-chart.md) for an amount that adds up.
- [`BrutalSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`BrutalLineChart(…)`

- `required List<String> labels`: The labels below the plot, one for each value of a series.
- `required List<BrutalSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader, which reads the values after it.
- `double height = 220`: The height of the plot.
- `RawChartValueFormat valueFormat = const RawChartValueFormat()`: How values are written, for example with a unit: `RawChartValueFormat(suffix: ' h')`.
- `bool showTableToggle = false`: Whether a button below the chart shows the values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null for none.

## Its pieces

`BrutalSeries(label, values, …)`: A series of values in a chart.

- `String label`: The name in the legend.
- `List<double> values`: The values, one for each label of the chart.
- `Color? color`: The colour; null uses the next of blue, pink, that of the most important card, violet and the accent colour.

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`BrutalButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [BrutalSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
