# Bar chart: `SketchBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`SketchLineChart`](line-chart.md) for many values over time.
- [`SketchPieChart`](pie-chart.md) for the parts of a whole.
- [`SketchHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`SketchBarChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required List<String> categories`: The names of the categories, in order.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(double)? formatY`: Writes a value; null writes the number in the user's language.
- `double height = 220`: Its height.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<SketchChartPointRef?>? onActivePointChanged`: Called with the picked bar, or with null when none is picked any more.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

## Its pieces

`RawChartPointRef(series, index)`: A point in a chart, by its series and its place in it.

- `int series`: The place of the series in `RawChart.series`.
- `int index`: The place of the point in its series.

`RawChartSeries(…)`: A line, an area or a set of bars in a chart: a name and its points.

- `required String label`: The name, for a legend and a screen reader.
- `required List<RawChartPoint> points`: The points, in order of their x values.

Used with it: [`SketchButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchBarChart(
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
          SketchButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
