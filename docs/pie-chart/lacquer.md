# Pie or donut chart in Art Deco

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/lacquer.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/lacquer.md) for one part of a whole.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Compare budget shares

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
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
          LacquerPieChart(
            size: 170,
            slices: [
              RawPieSlice(label: 'Supplies', value: amounts[0]),
              RawPieSlice(label: 'Travel', value: amounts[1]),
              RawPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The slices.
- `semanticLabel`: The name for a screen reader.
- `formatValue`: Writes a value; when null, a number in the app's language.
- `centerLabel`: The text in the middle, such as the total.
- `centerCaption`: A smaller text below `centerLabel`.
- `size`: The width and height.
- `holeRadius`: The size of the hole, from 0 for none to just under 1.
- `semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `onActiveSliceChanged`: Called with the index of the picked slice, or with null when none is picked any more.

API: [LacquerPieChart](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
