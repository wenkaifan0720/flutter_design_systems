# Line chart in Sketch

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/sketch.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/sketch.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/sketch.md) for the direction alone, beside a figure.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Compare daily balances

```dart
import 'package:sketch_ui/sketch_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          SketchLineChart(
            height: 160,
            categories: const ['1', '2', '3', '4'],
            series: [
              RawChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The series.
- `semanticLabel`: The name for a screen reader.
- `xAxis`: What the x values are.
- `categories`: The names of whole x values, such as days or months.
- `formatX`: Writes an x value; null writes the category, the date or the number in the user's language.
- `formatY`: Writes a y value; null writes the number in the user's language.
- `yIncludesZero`: Whether the y scale starts at zero.
- `height`: Its height.
- `semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `onActivePointChanged`: Called with the picked point, or with null when none is picked any more.

API: [SketchLineChart](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
