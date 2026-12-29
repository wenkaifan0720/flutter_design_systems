# Line chart in Ant Design

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/ant.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/ant.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/ant.md) for the direction alone, beside a figure.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Compare daily balances

Point at the chart to pick a point and read its value. The arrow keys move from point to point.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              AntChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The data, each series in order along x.
- `categories`: The names of the x values, where these are categories: a point's x is then its category's place, from 0.
- `semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `yIncludesZero`: Whether the scale of the values begins at 0.
- `height`: How high it is, without its legend.
- `onActivePointChanged`: Called with the picked point, or null when it is let go.

API: [AntLineChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
