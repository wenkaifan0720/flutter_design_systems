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
- `semanticLabel`: The chart's name, for a screen reader.
- `xAxis`: How x reads.
- `categories`: The categories' names, with `RawChartXAxis.band`.
- `formatX`: An x value as text.
- `formatY`: A y value as text.
- `yIncludesZero`: Whether the y axis starts at 0.
- `height`: Its height.
- `semanticSummary`: What it shows, in a sentence, for a screen reader.
- `onActivePointChanged`: Called as a point is picked (null when none is).

API: [SketchLineChart](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
