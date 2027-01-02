# Line chart in Windows 95

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/windows_95.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/windows_95.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/windows_95.md) for the direction alone, beside a figure.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Compare daily balances

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95LineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              Win95ChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    Win95ChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The numbers.
- `semanticLabel`: What a screen reader calls the chart.
- `categories`: The names along the bottom, if the x values of the points are their indexes.
- `xAxis`: What the x values are, without `categories`.
- `formatX`: Writes the x values.
- `yIncludesZero`: Whether the scale begins at 0.
- `height`: The height of the chart without the names of its series.
- `valueFormat`: Writes the values, such as with a unit.
- `semanticSummary`: What a screen reader says about the numbers as a whole.
- `emptyLabel`: What stands in the chart when there are no numbers.
- `onActivePointChanged`: Called with the point under the pointer, or null.
- `onShowTable`: Opens the numbers as a table.

API: [Win95LineChart](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95LineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
