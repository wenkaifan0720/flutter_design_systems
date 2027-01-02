# Pie or donut chart

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter.md) for one part of a whole.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/cupertino.md).

## Compare budget shares

With an `innerRadius` it is a ring.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;
  String get period => alternate ? 'Plan B' : 'Plan A';
  List<double> get amounts =>
      alternate ? const [40, 40, 20] : const [50, 30, 20];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 8),
          AntPieChart(
            size: 168,
            slices: [
              AntPieSlice(label: 'Supplies', value: amounts[0]),
              AntPieSlice(label: 'Travel', value: amounts[1]),
              AntPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The slices, in order.
- `semanticLabel`: The name for a screen reader.
- `innerRadius`: The radius of the hole in the middle, as a fraction of the whole radius from 0 to 1.
- `center`: What is in the hole, such as the total.
- `size`: The width and the height.
- `legend`: Whether the names of the slices are listed above it.
- `valueFormat`: How a value is written; as a plain number when null.
- `onActiveSliceChanged`: Called with the index of the picked slice, and with null when none is picked.

API: [AntPieChart](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
