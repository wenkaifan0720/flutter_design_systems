# Pie or donut chart in Backlit

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/backlit.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/backlit.md) for one part of a whole.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Compare budget shares

The parts are filled with light. While one is picked the others step back.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitDonutChart(
            size: 168,
            slices: [
              BacklitPieSlice(label: 'Supplies', value: amounts[0]),
              BacklitPieSlice(label: 'Travel', value: amounts[1]),
              BacklitPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The parts: each a `BacklitPieSlice` with a label and a value.
- `semanticLabel`: What the chart shows, for a screen reader.
- `center`: What stands in the hole.
- `size`: The ring's diameter.
- `valueFormat`: How a value is written in the readout.
- `onActiveSliceChanged`: Receives the picked slice.
- `legend`: Whether the names stand beside the ring, or under it where there is no room.
- `highlighted`: The part that stands out while none is picked.

API: [BacklitDonutChart](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
