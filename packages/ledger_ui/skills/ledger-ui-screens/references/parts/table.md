# Table: `LedgerRegister`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`LedgerDataTable`](data-table.md) for rows people sort.
- [`LedgerFacts`](description-list.md) for the facts of one item.
- [`LedgerRow`](list-row.md) for items with one or two facts.

## How it is made

`LedgerRegister(…)`

- `required List<Widget> children`: The days, or the rows if `showDay` is true.
- `LedgerRegisterColumns columns = LedgerRegisterColumns.full`: The columns on a desktop.
- `List<String>? heads`: The headings of the columns on a desktop; null shows none.
- `bool searchResults = false`: Whether it shows what a search found; its columns are narrower then.
- `bool showDay = false`: Whether each row says its day, for a list without `LedgerDayGroup`s.

## Its pieces

`LedgerRegisterColumns`: `full`, `oneAccount`, `noCategory`, `noCategoryOneAccount`

`LedgerTransactionRow(…)`: A payment in a row of a `LedgerRegister`.

- `required Widget title`: The shop or the person.
- `required Widget category`: The category.
- `required Widget when`: When it was.
- `required Widget account`: The account; it is only shown on a desktop.
- `required num amount`: The amount, negative for money that was spent.
- `String? initials`: The letters at its start; null takes those of the `title`.
- `Widget? glyph`: An icon in place of the letters, for money moved between one's own accounts.
- `bool pending = false`: Whether it isn't booked yet: it has a tag.
- `Widget? pendingLabel`: The text of that tag; null takes `LedgerLocalizations.pending`.
- `VoidCallback? onTap`: Called when pressed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`LedgerButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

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
```
