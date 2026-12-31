# Pie or donut chart: `LedgerPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`LedgerMonthBars`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`LedgerGauge`](meter.md) for one part of a whole.

## How it is made

`LedgerPieChart(…)`

- `required Widget label`: What the whole is.
- `required List<LedgerShare> shares`: The shares, the largest first.
- `String Function(double)? format`: Writes a value, such as an amount; null writes only the number.
- `Widget? totalLabel`: The text below the sum in the middle; null says "Total" in the app's language.
- `bool showTableToggle = false`: Whether there is a button below the chart that opens its values as a table.
- `String? labelHeader`: The heading of the first column of that table, such as "Category"; null shows none.

## Its pieces

`LedgerShare(label, value)`: A share of a `LedgerPieChart`.

- `String label`: Its name.
- `double value`: Its value.

Has to be true: `value >= 0`.

Used with it: [`LedgerButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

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
```
