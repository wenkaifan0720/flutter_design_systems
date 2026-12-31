# Bar chart: `KeycapBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`KeycapLineChart`](line-chart.md) for many values over time.
- [`KeycapDonutChart`](pie-chart.md) for the parts of a whole.
- [`KeycapHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`KeycapBarChart(…)`

- `required List<String> labels`: The labels of the horizontal axis, one for each value.
- `required List<KeycapChartSeries> series`: The series, drawn on the same scale.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 200`: The height, with the labels.
- `String Function(double)? valueText`: Writes a value with its unit; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `Widget? empty`: Shown if there are no values; null says "No results" in the user's language.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

## Its pieces

`KeycapChartSeries(label, values, …)`: A series of a chart: a name and its values.

- `String label`: Its name.
- `List<double> values`: The values, one for each label of the chart.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`KeycapButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapBarChart(
            height: 160,
            labels: months,
            series: [KeycapChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
