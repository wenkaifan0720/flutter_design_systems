# Bar chart in Ant Design

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/ant.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/ant.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/ant.md) for amounts in rows and columns.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Compare monthly orders

Point at a column to pick it and read its value. The arrow keys move from column to column.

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

void main() => runApp(
  const AntApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `series`: The data, each series in order along x.
- `categories`: The names of the x values, where these are categories: a point's x is then its category's place, from 0.
- `semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `horizontal`: Whether the categories run down and their amounts across: for long names, or many of them.
- `showValues`: Whether each amount stands over its column, or after its row. They are left out where one is wider than its column has room for.
- `valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `height`: How high it is, without its legend.
- `onActivePointChanged`: Called with the picked point, or null when it is let go.

API: [AntBarChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
