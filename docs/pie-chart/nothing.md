# Pie or donut chart in Nothing OS

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/nothing.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/nothing.md) for one part of a whole.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Compare budget shares

Point at a part to read its name and its share in the middle. The other parts turn faint.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingDonutChart(
            size: 168,
            slices: [
              NothingPieSlice(label: 'Supplies', value: amounts[0]),
              NothingPieSlice(label: 'Travel', value: amounts[1]),
              NothingPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The parts. Each `NothingPieSlice` has a label and a value.
- `semanticLabel`: What the chart shows, for a screen reader.
- `center`: The content in the middle of the ring.
- `size`: The diameter of the ring.
- `valueFormat`: How the value of the picked part is written.
- `onActiveSliceChanged`: Called with the picked part.
- `legend`: Whether the names of the parts stand beside the ring, or under it on a narrow screen.
- `highlighted`: The part that stands out while no other is picked.
- `interaction`: Which presses pick a part. A pointer over a part and the arrow keys always do.
- `semanticSummary`: What a screen reader reads for the whole chart.
- `onShowTable`: Called when a screen reader asks for the data as a table.

API: [NothingDonutChart](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
