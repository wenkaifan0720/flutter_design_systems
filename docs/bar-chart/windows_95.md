# Bar chart in Windows 95

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/windows_95.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/windows_95.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/windows_95.md) for amounts in rows and columns.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Compare monthly orders

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95BarChart(
            height: 180,
            categories: months,
            values: orders,
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `values`: The values, 0 or more; null for none, such as a day to come.
- `categories`: The names below the columns, one for each value.
- `semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `highlighted`: The index of a column in another colour, such as today's.
- `valueFormat`: How the values above the columns are written.
- `height`: The height; null is 170, or 130 with a mouse.
- `semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `onActiveChanged`: Called with the index of the column under the mouse, a finger or the arrow keys; null when there is none.
- `onShowTable`: Shows the values as a table.

API: [Win95BarChart](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95BarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from bar to bar, Up and Down from one series to the other, and Home and End to the first and the last bar. In a chart with horizontal bars the arrow keys change places. Escape lets the bar go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
