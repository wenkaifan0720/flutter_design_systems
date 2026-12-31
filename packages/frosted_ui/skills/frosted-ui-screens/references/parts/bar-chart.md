# Bar chart: `FrostedBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`FrostedLineChart`](line-chart.md) for many values over time.
- [`FrostedPieChart`](pie-chart.md) for the parts of a whole.
- [`FrostedHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`FrostedBarChart(…)`

- `required String label`: The name of the chart for a screen reader.
- `required List<FrostedChartSeries> series`: The series.
- `List<String> labels = const <String>[]`: The labels at the bottom, one for each group of bars.
- `String Function(double)? format`: How a value is written on the axis and read; null writes 1.2k.
- `int? current`: The index of the current group, whose bars keep their full colour; null for all.
- `double height = 200`: The height of the chart without its legend.
- `bool showTableToggle = false`: Whether there is a button below the chart that shows its values as a table.
- `String? labelHeader`: The header of the table's first column, as "Month"; null for none.

## Its pieces

`FrostedChartSeries(label, values, …)`: A series for a `FrostedLineChart`, a `FrostedAreaChart` or a `FrostedBarChart`.

- `String label`: Its name.
- `List<double?> values`: Its values.
- `Color? color`: Its colour; null uses one of the chart's.

Used with it: [`FrostedButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedBarChart(
            labels: months,
            series: [FrostedChartSeries('Orders', orders)],
            label: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
