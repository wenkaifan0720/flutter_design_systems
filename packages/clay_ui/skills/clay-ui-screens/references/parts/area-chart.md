# Area chart: `ClayAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`ClayLineChart`](line-chart.md) for a value that rises and falls.
- [`ClayBarChart`](bar-chart.md) for separate amounts.

## How it is made

`ClayAreaChart(…)`

- `required List<RawChartSeries> series`: The series, drawn on the same scale.
- `required String semanticLabel`: The name for a screen reader.
- `ClayChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: The names of the categories, for `ClayChartXAxis.band`.
- `String Function(double)? formatX`: Writes an x value; null writes a number or a date in the user's language.
- `String Function(double)? formatY`: Writes a value; null writes the number in the user's language.
- `double height = 220`: The height of the chart without its labels.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

## Its pieces

`RawChartPointRef(series, index)`: A point in a chart, by its series and its place in it.

- `int series`: The place of the series in `RawChart.series`.
- `int index`: The place of the point in its series.

Used with it: [`ClayButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayAreaChart(
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
            series: [
              ClayChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, v) in totals.indexed)
                    ClayChartPoint(i.toDouble(), v),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
