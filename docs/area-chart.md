# Area chart

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for separate amounts.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/cupertino.md).

## Track cumulative spending

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              AntChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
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
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `series`: The series.
- `categories`: The categories below the chart.
- `semanticLabel`: The name for a screen reader.
- `valueFormat`: How values are written; as plain numbers when null.
- `height`: The height without the legend; when null, 300, or as much as the rows of a horizontal bar chart need.
- `onActivePointChanged`: Called with the picked point, and with null when none is picked.

API: [AntAreaChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
