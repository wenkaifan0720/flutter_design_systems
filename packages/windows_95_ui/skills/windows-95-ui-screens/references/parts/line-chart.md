# Line chart: `Win95LineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`Win95BarChart`](bar-chart.md) for a few separate amounts.
- [`Win95AreaChart`](area-chart.md) for an amount that adds up.
- [`Win95Sparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`Win95LineChart(…)`

- `required List<RawChartSeries> series`: The numbers.
- `required String semanticLabel`: What a screen reader calls the chart.
- `List<String>? categories`: The names along the bottom, if the x values of the points are their indexes.
- `Win95ChartXAxis xAxis = Win95ChartXAxis.linear`: What the x values are, without `categories`.
- `String Function(double)? formatX`: Writes the x values.
- `bool? yIncludesZero`: Whether the scale begins at 0.
- `double? height`: The height of the chart without the names of its series.
- `Win95ChartValueFormat? valueFormat`: Writes the values, such as with a unit.
- `String? semanticSummary`: What a screen reader says about the numbers as a whole.
- `String? emptyLabel`: What stands in the chart when there are no numbers.
- `ValueChanged<Win95ChartPointRef?>? onActivePointChanged`: Called with the point under the pointer, or null.
- `VoidCallback? onShowTable`: Opens the numbers as a table.
- `FocusNode? focusNode`: The focus of the chart.
- `bool autofocus = false`: Whether the chart takes the focus when it appears.

Used with it: [`Win95Button`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          const SizedBox(height: 8),
          Win95LineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              Win95ChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    Win95ChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
