# Bar chart: `AntBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`AntLineChart`](line-chart.md) for many values over time.
- [`AntPieChart`](pie-chart.md) for the parts of a whole.
- [`AntHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`AntBarChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `required List<String> categories`: The categories below the chart.
- `bool horizontal = false`: Whether the bars are horizontal.
- `bool showValues = false`: Whether each value is written above its bar, or after a horizontal one.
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

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          const SizedBox(height: 8),
          AntBarChart(
            height: 180,
            categories: months,
            series: [
              AntChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
