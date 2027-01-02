# Area chart in Pixel

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/pixel_art.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/pixel_art.md) for separate amounts.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Track cumulative spending

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelAreaChart(
            height: 80,
            labels: const ['1', '2', '3', '4'],
            series: [PixelChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `labels`: The labels along the axis, one for each value.
- `series`: The series.
- `semanticLabel`: The name for a screen reader, such as "Hours per day".
- `height`: The height in art pixels, with the labels but without the names of the series.
- `valueFormat`: How values are written, such as with a unit; null writes only the number.
- `interaction`: Which touches and clicks pick a point.
- `onActivePointChanged`: Called with the picked point, or with null when none is picked any more.

API: [PixelAreaChart](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
