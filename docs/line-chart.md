# Line chart

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline.md) for the direction alone, beside a figure.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cupertino.md).

## Compare daily balances

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          const SizedBox(height: 8),
          AntLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              AntChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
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
    home: Center(child: CompareBalances()),
  ),
);
```

## Parameters

- `series`: The series.
- `categories`: The categories below the chart.
- `semanticLabel`: The name for a screen reader.
- `valueFormat`: How values are written; as plain numbers when null.
- `yIncludesZero`: Whether the values start at 0.
- `height`: The height without the legend; when null, 300, or as much as the rows of a horizontal bar chart need.
- `onActivePointChanged`: Called with the picked point, and with null when none is picked.

API: [AntLineChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
