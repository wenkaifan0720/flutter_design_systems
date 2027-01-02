# Animated rows in Mac OS 9

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/mac_os_9.md) when people put the rows in order themselves.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/mac_os_9.md) for rows that keep coming at the end, such as a chat.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/mac_os_9.md) for a list that stays as it is.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Pack a bag

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9AnimatedRows(
            items: bag,
            itemBuilder: (context, item) => MacOs9ListTile(
              title: Text(item),
              trailing: const Text('Take out'),
              onPressed: () => takeOut(item),
            ),
          ),
          // Lines up with the text of the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                MacOs9Button(
                  onPressed: spare.isEmpty ? null : add,
                  child: const Text('Add'),
                ),
                MacOs9Button(
                  onPressed: () => setState(() => bag = [...bag]..sort()),
                  child: const Text('Sort'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: PackBag()),
  ),
);
```

## Parameters

- `items`: What the rows are about, in order.
- `itemBuilder`: Builds a row.
- `keyOf`: What tells an item from the others, if it isn't the item itself.
- `spacing`: The room between two rows.

API: [MacOs9AnimatedRows](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9AnimatedRows-class.html)

## Shared behaviour

- **Keyboard and focus.** When the row with the focus goes, the focus moves to the row after it, or before it at the end.
- **Screen readers.** The rows are read in their new order at once. A row on its way out is no longer read.
- **Motion.** With Reduce Motion the rows are in their new places at once.
- **Direction and type.** A row takes the height its text needs, at 200% as well. Every row is built, so keep it to some hundred; use a lazy list for thousands.
