# Area chart in Liquid Glass

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/liquid_glass.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/liquid_glass.md) for separate amounts.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Track cumulative spending

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});

  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double?> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('$period · cumulative spending'),
          ),
          // Room for the callout over a picked value, 10 above the plot.
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 10),
            child: Opacity(
              opacity: 0,
              child: GlassChartCallout(title: '', value: ''),
            ),
          ),
          SizedBox(
            height: 160,
            child: GlassLineChart(
              showArea: true,
              categories: const ['1', '2', '3', '4'],
              series: [GlassChartSeries(label: 'Spent', values: totals)],
              semanticLabel: '$period cumulative spending',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `showArea`: Whether the area under the line is filled, as AreaMark fills it.
- `series`: The values.
- `categories`: The categories along x, one value each; null: the series' x, numbers.
- `semanticLabel`: What the chart shows ("Sales by month"), said first by a screen reader.
- `showSymbols`: Whether each value is marked, each series with its own symbol.
- `includesZero`: Whether the value axis reaches 0.
- `valueFormat`: How the values are written; null: as the user's language writes numbers.
- `onSelected`: Called with the value picked (its place in its series), or null when the pick goes.
- `calloutBuilder`: What the callout over a picked value shows; null: a `GlassChartCallout` of its x and value.
- `GlassChartSeries`: A run of values a chart draws: its name, for the legend and a screen reader, and its values in order.

API: [GlassLineChart](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
