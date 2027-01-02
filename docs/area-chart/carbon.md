# Area chart in IBM Carbon

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/carbon.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/carbon.md) for separate amounts.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Track cumulative spending

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonAreaChart(
            height: 160,
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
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
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `series`: The series.
- `semanticLabel`: The name for a screen reader.
- `xAxis`: What the x of the points is.
- `categories`: The names of the categories, for `RawChartXAxis.band`.
- `formatX`: The text of an x value; null writes it as `xAxis` says.
- `formatY`: The text of a y value; null writes the plain number.
- `height`: The height of the chart with its labels, but without the legend.
- `semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `onActivePointChanged`: Called with the point that is picked, or with null when none is.
- `style`: Its style, over `CarbonThemeData.chartStyle`: `side` and `sideColor` are the line of the x axis, `foregroundColor` and `textStyle` the texts, `iconColor` the first series, `padding` the room around the lines.

API: [CarbonAreaChart](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
