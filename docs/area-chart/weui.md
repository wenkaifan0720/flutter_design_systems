# Area chart in WeUI

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/weui.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/weui.md) for separate amounts.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Track cumulative spending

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

- `series`: The series.
- `categories`: The categories below the chart.
- `semanticLabel`: The name for a screen reader.
- `valueFormat`: How values are written; as plain numbers when null.
- `height`: The height without the legend; when null, 200, or as much as the rows of a horizontal bar chart need.
- `onActivePointChanged`: Called with the picked point, and with null when none is picked.
- `highlighted`: The point that is highlighted while none is picked, such as the one of today.
- `emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `xAxis`: What the x values are, without `categories`.
- `formatX`: Writes a value of x; when null, a number or a date in the app's language.
- `semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `interaction`: Which gestures pick a point.
- `onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.

API: [WeAreaChart](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
