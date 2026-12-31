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

- `children`: The days, or the rows if `showDay` is true.
- `columns`: The columns on a desktop.
- `heads`: The headings of the columns on a desktop; null shows none.
- `searchResults`: Whether it shows what a search found; its columns are narrower then.
- `showDay`: Whether each row says its day, for a list without `LedgerDayGroup`s.

API: [LedgerRegister](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerRegister-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column stands at the reading start. With larger text its words wrap, or the table scrolls sideways.
