# Pie or donut chart in HyperOS

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hyper.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hyper.md) for one part of a whole.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Compare budget shares

Point at a part to read it. The other parts step back.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperDonutChart(
            size: 168,
            slices: [
              HyperPieSlice(label: 'Supplies', value: amounts[0]),
              HyperPieSlice(label: 'Travel', value: amounts[1]),
              HyperPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The parts. Each `HyperPieSlice` has a label and a value.
- `semanticLabel`: What the chart shows, for a screen reader.
- `center`: The content in the middle of the ring.
- `size`: The diameter of the ring.
- `valueFormat`: How the value of the picked part is written.
- `onActiveSliceChanged`: Called with the picked part.
- `style`: The feel for this chart: `accent` is the colour of the first slice.

API: [HyperDonutChart](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
