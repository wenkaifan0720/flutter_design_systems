# Line chart: `AntLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`AntBarChart`](bar-chart.md) for a few separate amounts.
- [`AntAreaChart`](area-chart.md) for an amount that adds up.
- [`AntSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`AntLineChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `List<String>? categories`: The categories below the chart.
- `AntChartXAxis xAxis = AntChartXAxis.linear`: What the x values are, without `categories`.
- `String Function(double)? formatX`: Writes a value of x; when null, a number or a date in the app's language.
- `bool yIncludesZero = false`: Whether the values start at 0.
- `double? height`: The height without the legend; when null, 300, or as much as the rows of a horizontal bar chart need.
- `AntChartValueFormat? valueFormat`: How values are written; as plain numbers when null.
- `AntChartPointRef? highlighted`: A point that stands out while none is picked, such as the one of today.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `AntChartInteraction interaction = AntChartInteraction.tapAndDrag`: Which gestures pick a point.
- `String? emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `ValueChanged<AntChartPointRef?>? onActivePointChanged`: Called with the picked point, and with null when none is picked.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`AntButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              AntChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
