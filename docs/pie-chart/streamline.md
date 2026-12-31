# Pie or donut chart in Streamline

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/streamline.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/streamline.md) for one part of a whole.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Compare budget shares

Picking a slice lights the lamp behind it and prints its share in the middle. The arrow keys move the pick.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          const SizedBox(height: 8),
          StreamlineDonutChart(
            size: 168,
            slices: [
              StreamlinePieSlice(label: 'Supplies', value: amounts[0]),
              StreamlinePieSlice(label: 'Travel', value: amounts[1]),
              StreamlinePieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The slices, the first from twelve o'clock.
- `semanticLabel`: The name for a screen reader.
- `center`: What stands in the middle while no slice is picked, as a total.
- `size`: The width and height of the chart.
- `formatValue`: Writes a value.
- `semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `onActiveSliceChanged`: Called with the index of the picked slice, or with null when none is picked any more.

API: [StreamlineDonutChart](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
