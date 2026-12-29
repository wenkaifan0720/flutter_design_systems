# Bar chart in WeUI

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/weui.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/weui.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/weui.md) for amounts in rows and columns.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Compare monthly orders

Point at a column to pick it and read its value. The arrow keys move from column to column.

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

- `series`: The series: each a `WeChartSeries` with a label and its points.
- `categories`: The names along the x axis, one per point.
- `semanticLabel`: What the chart shows, for a screen reader.
- `valueFormat`: How a value is written on the axis and in the readout.
- `height`: The chart's height.
- `onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `horizontal`: Whether the categories run down and their amounts across: for long names, or many of them.
- `highlighted`: The column that stands out while none is picked, such as today.
- `emptyLabel`: What stands in the chart while there is no data.
- `limit`: What is over this value is red: a budget, a goal not to pass.
- `semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `interaction`: What touches and clicks do: `WeChartInteraction.tapOnly` leaves drags to a list that scrolls.
- `onShowTable`: Called when a screen reader asks for the data as a table.

API: [WeBarChart](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
