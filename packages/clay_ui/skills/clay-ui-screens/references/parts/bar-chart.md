# Bar chart: `ClayBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ClayLineChart`](line-chart.md) for many values over time.
- [`ClayPieChart`](pie-chart.md) for the parts of a whole.
- [`ClayHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ClayBarChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required List<String> categories`: The names of the categories, in order.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(double)? formatY`: Writes a value; null writes the number in the user's language.
- `double height = 220`: The height of the chart without its labels.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the picked bar, or with null when none is picked any more.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

## Its pieces

`RawChartPointRef(series, index)`: A point in a chart, by its series and its place in it.

- `int series`: The place of the series in `RawChart.series`.
- `int index`: The place of the point in its series.

Used with it: [`ClayButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayBarChart(
            categories: months,
            series: [
              ClayChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, v) in orders.indexed)
                    ClayChartPoint(i.toDouble(), v),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
