# Table in Ledger

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/ledger.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/ledger.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ledger.md) for items with one or two facts.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Compare costs

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerRegister(
            columns: LedgerRegisterColumns.noCategoryOneAccount,
            heads: const ['Time', 'Item', 'Cost'],
            children: [
              for (final item in const [('Paper', 4.0), ('Ink', 7.0)])
                LedgerTransactionRow(
                  title: Text(item.$1),
                  category: Text('Supplies'),
                  when: Text('2 pm'),
                  account: Text('Desk'),
                  amount: item.$2 * (doubleOrder ? 2 : 1),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `children`: Its day groups and month rules, or its rows (showDay).
- `columns`: Which of the desktop's columns show.
- `heads`: The desktop's column heads, in order.
- `searchResults`: Uses the register’s search-result column layout.
- `showDay`: Whether each row carries its day, the first column widened (no day groups).

API: [LedgerRegister](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerRegister-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
