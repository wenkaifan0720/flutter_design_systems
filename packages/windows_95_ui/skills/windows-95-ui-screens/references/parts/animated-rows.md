# Animated rows: `Win95AnimatedRows`

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [`Win95ReorderableListView`](reorderable-list.md) when people put the rows in order themselves.
- [`Win95FollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.
- [`Win95ListTile`](list-row.md) for a list that stays as it is.

## How it is made

`Win95AnimatedRows<T>(…)`

- `required List<T> items`: What the rows are about, in order.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds a row.
- `Object? Function(T)? keyOf`: What tells an item from the others, if it isn't the item itself.
- `double spacing = 0`: The room between two rows.

Used with it: [`Win95Button`](button.md), [`Win95ListTile`](list-row.md).

## Pack a bag

Add an item, sort the bag, then choose a row to take it out. Take one out and add it again before the row has gone: it turns round where it is.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95AnimatedRows(
            items: bag,
            itemBuilder: (context, item) => Win95ListTile(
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
                Win95Button(
                  onPressed: spare.isEmpty ? null : add,
                  child: const Text('Add'),
                ),
                Win95Button(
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
```
