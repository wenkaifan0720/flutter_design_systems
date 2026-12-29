# Pie or donut chart in Adobe Spectrum

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/spectrum.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/spectrum.md) for one part of a whole.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Compare budget shares

Point at a part to pick it. The other parts fade.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumDonutChart(
            size: 168,
            slices: [
              SpectrumPieSlice(label: 'Supplies', value: amounts[0]),
              SpectrumPieSlice(label: 'Travel', value: amounts[1]),
              SpectrumPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The parts. Each `SpectrumPieSlice` has a label and a value.
- `semanticLabel`: What the chart shows, for a screen reader.
- `center`: The content in the middle of the ring.
- `size`: The diameter of the ring.
- `valueFormat`: How the value of the picked part is written.
- `onActiveSliceChanged`: Called with the picked part.

API: [SpectrumDonutChart](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
