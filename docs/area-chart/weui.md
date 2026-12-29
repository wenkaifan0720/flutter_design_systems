# Area chart in WeUI

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/weui.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/weui.md) for separate amounts.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Track cumulative spending

Point at the chart to pick a point and read its value. The arrow keys move from point to point.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              WeChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    WeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `series`: The series: each a `WeChartSeries` with a label and its points.
- `categories`: The names along the x axis, one per point.
- `semanticLabel`: What the chart shows, for a screen reader.
- `valueFormat`: How a value is written on the axis and in the readout.
- `height`: The chart's height.
- `onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `highlighted`: The point with a mark while none is picked, such as today.
- `emptyLabel`: What stands in the chart while there is no data.
- `xAxis`: What the x values are where there are no `categories`.
- `formatX`: Writes an x value; null, the reader's numbers or dates.
- `semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `interaction`: What touches and clicks do: `WeChartInteraction.tapOnly` leaves drags to a list that scrolls.
- `onShowTable`: Called when a screen reader asks for the data as a table.

API: [WeAreaChart](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
