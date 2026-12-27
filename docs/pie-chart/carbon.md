# Pie or donut chart in IBM Carbon

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/carbon.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/carbon.md) for one part of a whole.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Compare budget shares

```dart
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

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
          CarbonPieChart(
            size: 170,
            slices: [
              RawPieSlice(label: 'Supplies', value: amounts[0]),
              RawPieSlice(label: 'Travel', value: amounts[1]),
              RawPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The slices.
- `semanticLabel`: The chart's name, for a screen reader.
- `formatValue`: A value as text.
- `centerLabel`: Text in the middle while nothing is picked (a total; a `Text` takes the figure text style).
- `centerCaption`: Smaller text under `centerLabel`.
- `size`: Its side.
- `holeRadius`: The hole's share of the radius; 0 is a full pie.
- `semanticSummary`: What it shows, in a sentence, for a screen reader.
- `onActiveSliceChanged`: Called as a slice is picked (null when none is).
- `style`: Overrides, over `CarbonThemeData.chartStyle`: the background under each slice and in its seams (`RawStyle.backgroundColor`), the first slice's colour (`RawStyle.iconColor`; the others the theme's tones), the text in the middle and in the legend (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the padding round the pie (`RawStyle.padding`), its size and the spring a pick moves on (`RawStyle.motion`).

API: [CarbonPieChart](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
