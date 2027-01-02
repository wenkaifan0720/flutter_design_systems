# Bar chart in WeUI

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/weui.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/weui.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/weui.md) for amounts in rows and columns.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Compare monthly orders

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeBarChart(
            height: 180,
            categories: months,
            series: [
              WeChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    WeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `series`: The series.
- `categories`: The categories below the chart.
- `semanticLabel`: The name for a screen reader.
- `valueFormat`: How values are written; as plain numbers when null.
- `height`: The height without the legend; when null, 200, or as much as the rows of a horizontal bar chart need.
- `onActivePointChanged`: Called with the picked point, and with null when none is picked.
- `horizontal`: Whether the bars are horizontal.
- `highlighted`: The point that is highlighted while none is picked, such as the one of today.
- `emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `limit`: A limit, such as a budget.
- `semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `interaction`: Which gestures pick a point.
- `onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.

API: [WeBarChart](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from bar to bar, Up and Down from one series to the other, and Home and End to the first and the last bar. In a chart with horizontal bars the arrow keys change places. Escape lets the bar go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
