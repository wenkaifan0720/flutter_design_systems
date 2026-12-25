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

- `title`: Names the chart, as its heading and its table’s caption.
- `slices`: Each share’s name and amount.
- `summary`: What the chart shows, as text, above it.
- `valueHeader`: Names the table’s amount column.
- `shareHeader`: Names the table’s percentage column.

API: [CivicPieChart](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
