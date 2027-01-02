# Bar chart in Civic

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/civic.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/civic.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/civic.md) for amounts in rows and columns.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Compare monthly orders

The table below the chart gives every value.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'First quarter'),
              CivicSegment(value: true, label: 'Second quarter'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicBarChart(
            height: 140,
            title: Text('Orders, ${alternate ? 'second' : 'first'} quarter'),
            labelHeader: 'Month',
            labels: alternate
                ? const ['Apr', 'May', 'Jun']
                : const ['Jan', 'Feb', 'Mar'],
            series: [
              CivicChartSeries(
                'Orders',
                alternate ? const [18, 10, 24] : const [12, 20, 16],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `title`: The title, also for a screen reader.
- `labels`: The labels below the chart, one for each value of a series.
- `series`: The series.
- `summary`: A sentence below the title about what the chart shows.
- `labelHeader`: The heading of the table's first column, such as "Month".
- `missingLabel`: The text for a missing value, such as "No data yet", also in the place of its bar; "Empty" in the app's language when null.

API: [CivicBarChart](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from bar to bar, Up and Down from one series to the other, and Home and End to the first and the last bar. In a chart with horizontal bars the arrow keys change places. Escape lets the bar go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
