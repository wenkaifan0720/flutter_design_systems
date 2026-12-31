# Bar chart: `BrutalBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`BrutalLineChart`](line-chart.md) for many values over time.
- [`BrutalPieChart`](pie-chart.md) for the parts of a whole.
- [`BrutalHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`BrutalBarChart(…)`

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

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get orders =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];

  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · monthly orders'),
          const SizedBox(height: 12),
          BrutalBarChart(
            labels: months,
            series: [BrutalSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
