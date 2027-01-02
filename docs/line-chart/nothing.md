# Line chart in Nothing OS

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/nothing.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/nothing.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/nothing.md) for the direction alone, beside a figure.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Compare daily balances

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              NothingChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    NothingChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The series, each with its points in the order of x.
- `categories`: The names of the categories.
- `semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `valueFormat`: How the values are written.
- `height`: The height, without the names of the series below; null is 200, or what the rows of a `NothingBarChart` need.
- `onActivePointChanged`: Called with the chosen point, or null when none is chosen any more.
- `xAxis`: What is along the x axis if there are no `categories`.
- `formatX`: Writes an x value; null writes numbers or dates in the app's language.
- `yIncludesZero`: Whether the scale starts at 0.

API: [NothingLineChart](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
