# Line chart in Streamline

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/streamline.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/streamline.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/streamline.md) for the direction alone, beside a figure.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Compare daily balances

A needle stands at the picked value, as on a radio dial, and the markers it crosses light up. The arrow keys move it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          const SizedBox(height: 8),
          StreamlineLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              StreamlineChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    StreamlineChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The series: each a `StreamlineChartSeries` with a label and its points.
- `semanticLabel`: What the chart shows, for a screen reader.
- `xAxis`: How x runs: linear, by time, or in bands one per category.
- `categories`: The names along the x axis, one per point.
- `formatX`: How an x value is written on the axis and in the readout.
- `formatY`: How a value is written on the axis and in the readout.
- `yIncludesZero`: Whether the y axis always reaches zero.
- `height`: The chart's height.
- `semanticSummary`: A sentence a screen reader gives after the label.
- `onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `emptyLabel`: What shows when there are no points.

API: [StreamlineLineChart](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
