# Bar chart: `FrostedBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`FrostedLineChart`](line-chart.md) for many values over time.
- [`FrostedPieChart`](pie-chart.md) for the parts of a whole.
- [`FrostedHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`FrostedBarChart(…)`

- `required String label`: Names the chart and period.
- `required List<FrostedChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const <String>[]`: A label for each position along the horizontal axis.
- `String Function(double)? format`: Formats numeric readings.
- `int? current`: The slot that is now, standing in full light; null lights them all.
- `double height = 200`: Sets the plot height.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the `labels` are: "Month"); none when null.

## Its pieces

`FrostedChartSeries(label, values, …)`

- `String label`: Its name.
- `List<double?> values`: Its values, first to last; null is a gap.
- `Color? color`: Its text colour; null for the chart's own.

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
