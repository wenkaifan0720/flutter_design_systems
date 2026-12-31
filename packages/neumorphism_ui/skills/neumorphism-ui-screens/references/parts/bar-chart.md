# Bar chart: `NeumorphicBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`NeumorphicLineChart`](line-chart.md) for many values over time.
- [`NeumorphicPieChart`](pie-chart.md) for the parts of a whole.
- [`NeumorphicHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`NeumorphicBarChart(…)`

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

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicBarChart(
            labels: months,
            series: [NeumorphicChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
