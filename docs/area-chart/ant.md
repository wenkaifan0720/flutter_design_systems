# Area chart in Ant Design

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/ant.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/ant.md) for separate amounts.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Track cumulative spending

Point at the chart to pick a point and read its value. The arrow keys move from point to point.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          const SizedBox(height: 8),
          AntAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              AntChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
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
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `series`: The data, each series in order along x.
- `categories`: The names of the x values, where these are categories: a point's x is then its category's place, from 0.
- `semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `height`: How high it is, without its legend.
- `onActivePointChanged`: Called with the picked point, or null when it is let go.

API: [AntAreaChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
