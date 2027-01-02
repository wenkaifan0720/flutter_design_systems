# Line chart in Claymorphism

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/clay.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/clay.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/clay.md) for the direction alone, beside a figure.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Compare daily balances

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayLineChart(
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
            series: [
              ClayChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, v) in balances.indexed)
                    ClayChartPoint(i.toDouble(), v),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `categories`: The names of the categories, for `ClayChartXAxis.band`.
- `series`: The series, drawn on the same scale.
- `semanticLabel`: The name for a screen reader.
- `height`: The height of the chart without its labels.

API: [ClayLineChart](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
