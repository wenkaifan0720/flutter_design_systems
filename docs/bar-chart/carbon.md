# Bar chart in IBM Carbon

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/carbon.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/carbon.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/carbon.md) for amounts in rows and columns.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Compare monthly orders

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonBarChart(
            height: 160,
            categories: months,
            series: [
              RawChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `series`: The series; a point's x is its category's index.
- `categories`: The categories' names.
- `semanticLabel`: The chart's name, for a screen reader.
- `formatY`: A value as text.
- `height`: Its height.
- `semanticSummary`: What it shows, in a sentence, for a screen reader.
- `onActivePointChanged`: Called as a category is picked (null when none is).
- `style`: Overrides, over `CarbonThemeData.chartStyle`: the background behind it (`RawStyle.backgroundColor`), the axis line (`RawStyle.side`, else `RawStyle.sideColor`), the text on the axes and in the legend (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the first series' colour (`RawStyle.iconColor`; the others the theme's tones), the overlay behind a bar chart's picked category (`RawStyle.overlayColor`, hovered), the padding round the plot (`RawStyle.padding`), its size and the spring a pick moves on (`RawStyle.motion`).

API: [CarbonBarChart](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
