# Line chart: `ClayLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`ClayBarChart`](bar-chart.md) for a few separate amounts.
- [`ClayAreaChart`](area-chart.md) for an amount that adds up.
- [`ClaySparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`ClayLineChart(…)`

- `required List<RawChartSeries> series`: The series, drawn on the same scale.
- `required String semanticLabel`: The name for a screen reader.
- `ClayChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: The names of the categories, for `ClayChartXAxis.band`.
- `String Function(double)? formatX`: Writes an x value; null writes a number or a date in the user's language.
- `String Function(double)? formatY`: Writes a value; null writes the number in the user's language.
- `bool yIncludesZero = false`: Whether the y scale starts at zero.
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayLineChart(
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
            series: [
              ClayChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, v) in balances.indexed)
                    ClayChartPoint(i.toDouble(), v),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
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
