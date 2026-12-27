# Area chart in Art Deco

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/lacquer.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/lacquer.md) for separate amounts.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Track cumulative spending

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          LacquerAreaChart(
            height: 160,
            categories: const ['1', '2', '3', '4'],
            series: [
              RawChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `series`: Series to plot.
- `semanticLabel`: Screen-reader summary label.
- `xAxis`: The labels along the horizontal axis.
- `categories`: Optional category labels along the x-axis.
- `formatX`: Writes a point’s horizontal value for its readout.
- `formatY`: Writes a point’s value for its readout and the axis.
- `height`: Chart canvas height in logical pixels.
- `semanticSummary`: What a screen reader hears of the whole chart; null, a summary from the data.
- `onActivePointChanged`: Called with the point a pointer, a finger or the arrow keys pick; null when none.

API: [LacquerAreaChart](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
