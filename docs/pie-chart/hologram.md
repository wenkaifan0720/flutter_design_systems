# Pie or donut chart in Hologram

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hologram.md) for one part of a whole.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Compare budget shares

With the chart focused, the arrow keys step from share to share, Home and End go to the first and last; Escape lets go.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 12),
          HologramDonutChart(
            size: 170,
            centerLabel: 'total',
            valueFormat: const HologramChartValueFormat(prefix: r'$'),
            slices: [
              HologramChartSlice('Supplies', amounts[0]),
              HologramChartSlice('Travel', amounts[1]),
              HologramChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The shares, each a `HologramChartSlice`.
- `semanticLabel`: What it shows, said first by a screen reader.
- `size`: The ring's width and height at the reader's usual text size; larger text grows it, as it grows the words in its middle.
- `thickness`: The ring's thickness.
- `centerLabel`: The words under the total in its middle ("Hours").
- `valueFormat`: How its values are written, with their unit.
- `semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `interaction`: What touches and clicks do.
- `emptyLabel`: What its middle says with nothing to show.
- `legend`: Whether the shares are listed: beside the ring where the room holds them, under it where it does not.
- `onActiveSliceChanged`: Called when the picked share changes.
- `focusNode`: Its focus, to move it from outside.
- `autofocus`: Whether it takes the focus when it first shows.
- `style`: Overrides, over `HologramThemeData.donutChartStyle`: its words (`foregroundColor`, `textStyle`).

API: [HologramDonutChart](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
