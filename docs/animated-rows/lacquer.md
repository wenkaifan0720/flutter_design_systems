# Animated rows in Art Deco

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/lacquer.md) when people put the rows in order themselves.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/lacquer.md) for rows that keep coming at the end, such as a chat.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/lacquer.md) for a list that stays as it is.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Pack a bag

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class PackBag extends StatefulWidget {
  const PackBag({super.key});
  @override
  State<PackBag> createState() => _PackBagState();
}

class _PackBagState extends State<PackBag> {
  final spare = ['Umbrella', 'Camera', 'Socks'];
  List<String> bag = ['Passport', 'Charger', 'Book'];

  void add() => setState(
    () => bag = [...bag.take(1), spare.removeLast(), ...bag.skip(1)],
  );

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
          LacquerAnimatedRows(
            items: bag,
            itemBuilder: (context, item) => LacquerListTile(
              title: Text(item),
              subtitle: const Text('Take out'),
              onTap: () => takeOut(item),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              LacquerButton.primary(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              LacquerButton(
                onPressed: () => setState(() => bag = [...bag]..sort()),
                child: const Text('Sort'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: PackBag()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `keyOf`: The key of an item, the same in every list; the item itself when null.
- `itemBuilder`: Builds the row of an item.
- `spacing`: The space between two rows.

API: [LacquerAnimatedRows](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerAnimatedRows-class.html)

## Shared behaviour

- **Keyboard and focus.** When the row with the focus goes, the focus moves to the row after it, or before it at the end.
- **Screen readers.** The rows are read in their new order at once. A row on its way out is no longer read.
- **Motion.** With Reduce Motion the rows are in their new places at once.
- **Direction and type.** A row takes the height its text needs, at 200% as well. Every row is built, so keep it to some hundred; use a lazy list for thousands.
