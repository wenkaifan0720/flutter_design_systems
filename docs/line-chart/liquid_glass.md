# Line chart in Liquid Glass

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/liquid_glass.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/liquid_glass.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/liquid_glass.md) for the direction alone, beside a figure.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Compare daily balances

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});

  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double?> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('$period · daily balance'),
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
              includesZero: false,
              categories: const ['1', '2', '3', '4'],
              series: [GlassChartSeries(label: 'Balance', values: balances)],
              semanticLabel: '$period daily balance',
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
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The values.
- `categories`: The categories along x, one value each; null: the series' x, numbers.
- `semanticLabel`: What the chart shows ("Sales by month"), said first by a screen reader.
- `includesZero`: Whether the value axis reaches 0.
- `showSymbols`: Whether each value is marked, each series with its own symbol.
- `showArea`: Whether the area under the line is filled, as AreaMark fills it.
- `valueFormat`: How the values are written; null: as the user's language writes numbers.
- `formatX`: How the numbers of x are written; null: as the user's language writes them, or the categories.
- `onSelected`: Called with the value picked (its place in its series), or null when the pick goes.
- `calloutBuilder`: What the callout over a picked value shows; null: a `GlassChartCallout` of its x and value.

API: [GlassLineChart](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
