# Area chart: `BrutalAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`BrutalLineChart`](line-chart.md) for a value that rises and falls.
- [`BrutalBarChart`](bar-chart.md) for separate amounts.

## How it is made

`BrutalAreaChart(…)`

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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [BrutalSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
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
