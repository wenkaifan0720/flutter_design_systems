# Bar chart in Brutalism

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/brutal.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/brutal.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/brutal.md) for amounts in rows and columns.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Compare monthly orders

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          const SizedBox(height: 12),
          BrutalBarChart(
            labels: months,
            series: [BrutalSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `labels`: The labels below the plot, one for each value of a series.
- `series`: The series.
- `semanticLabel`: The name for a screen reader, which reads the values after it.
- `height`: The height of the plot.

API: [BrutalBarChart](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from bar to bar, Up and Down from one series to the other, and Home and End to the first and the last bar. In a chart with horizontal bars the arrow keys change places. Escape lets the bar go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
