# Area chart: `Win95AreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`Win95LineChart`](line-chart.md) for a value that rises and falls.
- [`Win95BarChart`](bar-chart.md) for separate amounts.

## How it is made

`Win95AreaChart(…)`

- `required List<RawChartSeries> series`: The numbers.
- `required String semanticLabel`: What a screen reader calls the chart.
- `List<String>? categories`: The names along the bottom, if the x values of the points are their indexes.
- `Win95ChartXAxis xAxis = Win95ChartXAxis.linear`: What the x values are, without `categories`.
- `String Function(double)? formatX`: Writes the x values.
- `double? height`: The height of the chart without the names of its series.
- `Win95ChartValueFormat? valueFormat`: Writes the values, such as with a unit.
- `String? semanticSummary`: What a screen reader says about the numbers as a whole.
- `String? emptyLabel`: What stands in the chart when there are no numbers.
- `ValueChanged<Win95ChartPointRef?>? onActivePointChanged`: Called with the point under the pointer, or null.
- `VoidCallback? onShowTable`: Opens the numbers as a table.
- `FocusNode? focusNode`: The focus of the chart.
- `bool autofocus = false`: Whether the chart takes the focus when it appears.

Used with it: [`Win95Button`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          const SizedBox(height: 8),
          Win95AreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              Win95ChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    Win95ChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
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
