# Animated rows in Ledger

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/ledger.md) when people put the rows in order themselves.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/ledger.md) for rows that keep coming at the end, such as a chat.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ledger.md) for a list that stays as it is.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Pack a bag

```dart
import 'package:ledger_ui/ledger_ui.dart';

class PackBag extends StatefulWidget {
  const PackBag({super.key});
  @override
  State<PackBag> createState() => _PackBagState();
}

class _PackBagState extends State<PackBag> {
  final spare = ['Umbrella', 'Camera', 'Socks'];
  List<String> bag = ['Passport', 'Charger', 'Book'];

  void add() =>
      setState(() => bag = [bag.first, spare.removeLast(), ...bag.skip(1)]);

  void takeOut(String item) => setState(() {
    spare.add(item);
    bag = [...bag]..remove(item);
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          LedgerAnimatedRows(
            items: bag,
            itemBuilder: (context, item) => LedgerRow(
              title: Text(item),
              subtitle: const Text('Take out'),
              onTap: () => takeOut(item),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              LedgerButton.filled(
                const Text('Add'),
                onPressed: spare.isEmpty || bag.isEmpty ? null : add,
              ),
              LedgerButton(
                const Text('Sort'),
                onPressed: () => setState(() => bag = [...bag]..sort()),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: PackBag()),
  ),
);
```

## Parameters

- `items`: The items, from the top.
- `keyOf`: What tells one item from the others; null takes the item itself.
- `itemBuilder`: Builds the row of an item.
- `spacing`: The space between two rows.

API: [LedgerAnimatedRows](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerAnimatedRows-class.html)

## Shared behaviour

- **Keyboard and focus.** When the row with the focus goes, the focus moves to the row after it, or before it at the end.
- **Screen readers.** The rows are read in their new order at once. A row on its way out is no longer read.
- **Motion.** With Reduce Motion the rows are in their new places at once.
- **Direction and type.** A row takes the height its text needs, at 200% as well. Every row is built, so keep it to some hundred; use a lazy list for thousands.
