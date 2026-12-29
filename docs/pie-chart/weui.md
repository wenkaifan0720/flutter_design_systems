# Pie or donut chart in WeUI

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/weui.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/weui.md) for one part of a whole.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Compare budget shares

Point at a part to pick it. The other parts fade.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeDonutChart(
            size: 168,
            slices: [
              WePieSlice(label: 'Supplies', value: amounts[0]),
              WePieSlice(label: 'Travel', value: amounts[1]),
              WePieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The parts, the greatest first where their order is free.
- `semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `center`: What stands in the middle while no slice is picked: a total.
- `size`: How wide the ring is.
- `valueFormat`: How the amounts are written.
- `onActiveSliceChanged`: Called with the picked slice's place, or null when it is let go.
- `legend`: Whether the names of the slices stand beside the ring, or under it where there is no room.
- `highlighted`: The slice that stands out while none is picked.
- `semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `interaction`: Which touches and clicks pick a slice. A pointer over it and the arrow keys always do.
- `onShowTable`: Shows the data as a table: offered to a screen reader. Null, not offered.

API: [WeDonutChart](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeDonutChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
