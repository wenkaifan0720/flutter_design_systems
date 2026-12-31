# Line chart: `CarbonLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`CarbonBarChart`](bar-chart.md) for a few separate amounts.
- [`CarbonAreaChart`](area-chart.md) for an amount that adds up.
- [`CarbonSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`CarbonLineChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `CarbonChartXAxis xAxis = RawChartXAxis.linear`: What the x of the points is.
- `List<String>? categories`: The names of the categories, for `RawChartXAxis.band`.
- `String Function(double)? formatX`: The text of an x value; null writes it as `xAxis` says.
- `String Function(double)? formatY`: The text of a y value; null writes the plain number.
- `bool yIncludesZero = false`: Whether the y axis starts at zero; otherwise it fits the values.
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          CarbonLineChart(
            height: 160,
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
            series: [
              RawChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
