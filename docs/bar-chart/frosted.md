# Bar chart in Frosted Glass

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/frosted.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/frosted.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/frosted.md) for amounts in rows and columns.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Compare monthly orders

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedBarChart(
            labels: months,
            series: [FrostedChartSeries('Orders', orders)],
            label: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `labels`: The labels at the bottom, one for each group of bars.
- `series`: The series.
- `label`: The name of the chart for a screen reader.
- `height`: The height of the chart without its legend.
- `format`: How a value is written on the axis and read; null writes 1.2k.

API: [FrostedBarChart](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from bar to bar, Up and Down from one series to the other, and Home and End to the first and the last bar. In a chart with horizontal bars the arrow keys change places. Escape lets the bar go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
