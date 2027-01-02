# Line chart in Pixel

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/pixel_art.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/pixel_art.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/pixel_art.md) for the direction alone, beside a figure.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Compare daily balances

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelLineChart(
            height: 80,
            labels: const ['1', '2', '3', '4'],
            series: [PixelChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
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
    home: Center(child: CompareBalances()),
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

API: [PixelLineChart](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
