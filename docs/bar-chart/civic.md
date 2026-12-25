# Bar chart in Civic

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/civic.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/civic.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/civic.md) for amounts in rows and columns.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Compare monthly orders

Tab reaches the chart; the arrow keys step from bar to bar, each read with its month and value.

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

- `title`: Names the chart, as its heading and its table’s caption.
- `labels`: The bar names along the foot, in order.
- `series`: Each set of bars’ name and its values; a null value is said as missing.
- `summary`: What the chart shows, as text, above it.
- `labelHeader`: Names the table’s first column.
- `missingLabel`: Says a missing value in the table and over its place.

API: [CivicBarChart](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
