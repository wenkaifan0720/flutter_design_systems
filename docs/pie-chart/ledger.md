# Pie or donut chart in Ledger

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/ledger.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/ledger.md) for one part of a whole.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Compare budget shares

Read each category’s share in the chart summary.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerPieChart(
            shares: [
              LedgerShare('Supplies', amounts[0]),
              LedgerShare('Travel', amounts[1]),
              LedgerShare('Fees', amounts[2]),
            ],
            label: Text('$period budget by category'),
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `shares`: Names each category and its share of the total.
- `label`: Names the budget and plan.

API: [LedgerPieChart](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plan button and activate it. In a look with keyboard selection on the chart, use the arrows to inspect slices.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
