# Area chart: `SketchAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`SketchLineChart`](line-chart.md) for a value that rises and falls.
- [`SketchBarChart`](bar-chart.md) for separate amounts.

## How it is made

`SketchAreaChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `SketchChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: The names of whole x values, such as days or months.
- `String Function(double)? formatX`: Writes an x value; null writes the category, the date or the number in the user's language.
- `String Function(double)? formatY`: Writes a y value; null writes the number in the user's language.
- `double height = 220`: Its height.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<SketchChartPointRef?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          SketchAreaChart(
            height: 160,
            categories: const ['1', '2', '3', '4'],
            series: [
              RawChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
