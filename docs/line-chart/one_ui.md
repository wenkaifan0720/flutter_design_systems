# Line chart in One UI

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/one_ui.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/one_ui.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/one_ui.md) for the direction alone, beside a figure.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Compare daily balances

Point at the chart to pick a point: its value shows beside it. The arrow keys move from point to point.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              OneChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    OneChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          OneButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The data. Each `OneChartSeries` has a label and its points.
- `categories`: The labels along the horizontal axis, one for each point.
- `semanticLabel`: What the chart shows, for a screen reader.
- `valueFormat`: How values are written on the axis and next to the picked point.
- `height`: The height of the chart.
- `onActivePointChanged`: Called with the picked point as the pointer or the arrow keys move.

API: [OneLineChart](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
