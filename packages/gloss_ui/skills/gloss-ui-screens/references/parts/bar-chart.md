# Bar chart: `GlossBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`GlossLineChart`](line-chart.md) for many values over time.
- [`GlossPieChart`](pie-chart.md) for the parts of a whole.
- [`GlossHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`GlossBarChart(…)`

- `required List<String> labels`: The x labels.
- `required List<GlossSeries> series`: The series.
- `required String semanticLabel`: What the chart shows, for a screen reader, which also reads the values.
- `double height = 200`: Its height.
- `RawChartValueFormat? valueFormat`: How values are written on the axis and for a screen reader, with a unit if you like (`RawChartValueFormat(suffix: ' h')`).
- `bool showTableToggle = false`: Whether a "Show data table" button stands under the chart.
- `String? labelHeader`: The heading of the table's first column, such as "Month".

## Its pieces

`GlossSeries(label, values, …)`: One series of values in a chart.

- `String label`: The name, in the legend and for a screen reader.
- `List<double> values`: Its figures.
- `Color? color`: The colour; null takes the next of Gloss's five: jade, blue, amber, violet and rose.

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`GlossButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossBarChart(
            labels: months,
            series: [GlossSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
