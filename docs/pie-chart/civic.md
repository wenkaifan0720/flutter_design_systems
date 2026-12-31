# Pie or donut chart in Civic

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/civic.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/civic.md) for one part of a whole.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Compare budget shares

Tab reaches the chart; the arrow keys step from share to share, each read with its amount and percentage.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'Plan A'),
              CivicSegment(value: true, label: 'Plan B'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicPieChart(
            size: 120,
            title: Text('Budget, ${alternate ? 'Plan B' : 'Plan A'}'),
            slices: [
              CivicPieSlice('Supplies', alternate ? 40 : 50),
              CivicPieSlice('Travel', alternate ? 40 : 30),
              const CivicPieSlice('Fees', 20),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `title`: The title, also for a screen reader.
- `slices`: The slices, in order from the top.
- `summary`: A sentence below the title about what the chart shows.
- `valueHeader`: The heading of the table's column with the values.
- `shareHeader`: The heading of the table's column with the percentages.

API: [CivicPieChart](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
