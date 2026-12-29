# Line chart in IBM Carbon

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/carbon.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/carbon.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/carbon.md) for the direction alone, beside a figure.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Compare daily balances

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          const SizedBox(height: 12),
          CarbonLineChart(
            height: 160,
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
            series: [
              RawChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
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
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The series.
- `semanticLabel`: The chart's name, for a screen reader.
- `xAxis`: How x reads.
- `categories`: The categories' names, with `RawChartXAxis.band`.
- `formatX`: An x value as text.
- `formatY`: A y value as text.
- `yIncludesZero`: Whether the y axis starts at 0.
- `height`: Its height.
- `semanticSummary`: What it shows, in a sentence, for a screen reader.
- `onActivePointChanged`: Called as a point is picked (null when none is).
- `style`: Overrides, over `CarbonThemeData.chartStyle`: the background behind it (`RawStyle.backgroundColor`), the axis line (`RawStyle.side`, else `RawStyle.sideColor`), the text on the axes and in the legend (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the first series' colour (`RawStyle.iconColor`; the others the theme's tones), the overlay behind a bar chart's picked category (`RawStyle.overlayColor`, hovered), the padding round the plot (`RawStyle.padding`), its size and the spring a pick moves on (`RawStyle.motion`).

API: [CarbonLineChart](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
