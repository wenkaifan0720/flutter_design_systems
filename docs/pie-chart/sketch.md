# Pie or donut chart in Sketch

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/sketch.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/sketch.md) for one part of a whole.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Compare budget shares

```dart
import 'package:sketch_ui/sketch_ui.dart';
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
          SketchPieChart(
            size: 170,
            slices: [
              RawPieSlice(label: 'Supplies', value: amounts[0]),
              RawPieSlice(label: 'Travel', value: amounts[1]),
              RawPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The slices.
- `semanticLabel`: The name for a screen reader.
- `formatValue`: Writes a value; null writes the number in the user's language.
- `centerLabel`: The text in the hole while no slice is picked, such as the total; null shows none.
- `centerCaption`: A smaller text under `centerLabel`.
- `size`: The width and height.
- `holeRadius`: The size of the hole, from 0 for none to just under 1.
- `semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `onActiveSliceChanged`: Called with the index of the slice that is picked, or with null when none is.

API: [SketchPieChart](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
