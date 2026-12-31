# Bar chart: `CarbonBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`CarbonLineChart`](line-chart.md) for many values over time.
- [`CarbonPieChart`](pie-chart.md) for the parts of a whole.
- [`CarbonHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`CarbonBarChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required List<String> categories`: The names of the categories.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(double)? formatY`: The text of a value; null writes the plain number.
- `double height = 220`: The height of the chart with its labels, but without the legend.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `ValueChanged<CarbonChartPointRef?>? onActivePointChanged`: Called with the point that is picked, or with null when none is.
- `bool showTableToggle = false`: Whether a button under the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`RawChartPointRef(series, index)`: A point in a chart, by its series and its place in it.

- `int series`: The place of the series in `RawChart.series`.
- `int index`: The place of the point in its series.

`RawChartSeries(…)`: A line, an area or a set of bars in a chart: a name and its points.

- `required String label`: The name, for a legend and a screen reader.
- `required List<RawChartPoint> points`: The points, in order of their x values.

Used with it: [`CarbonButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonBarChart(
            height: 160,
            categories: months,
            series: [
              RawChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
