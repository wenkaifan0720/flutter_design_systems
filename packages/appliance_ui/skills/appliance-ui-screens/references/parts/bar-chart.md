# Bar chart: `ApplianceBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ApplianceLineChart`](line-chart.md) for many values over time.
- [`ApplianceDonutChart`](pie-chart.md) for the parts of a whole.
- [`ApplianceHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ApplianceBarChart(…)`

- `required List<String> labels`: The labels of the groups, along the bottom.
- `required List<ApplianceChartSeries> series`: The series, each a bar in every group.
- `required String semanticLabel`: The name for a screen reader, as what the chart shows.
- `double height = 200`: The height.
- `String Function(double)? valueText`: Writes a value, as "£42"; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `String? emptyLabel`: The text of a chart without values; null says "Empty" in the user's language.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, as "Month"; null has none.

## Its pieces

`ApplianceChartSeries(label, values, …)`: A series of values in a chart, with a name.

- `String label`: The name, below the chart and beside a picked value.
- `List<double> values`: A value for each label of the chart.
- `Color? color`: The colour; null uses the theme's, by the place in the list.

Used with it: [`ApplianceButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceBarChart(
            labels: months,
            series: [ApplianceChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
