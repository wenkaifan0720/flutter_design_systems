# Animated rows: `AntAnimatedRows`

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [`AntReorderableList`](reorderable-list.md) when people put the rows in order themselves.
- [`AntFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.
- [`AntListItem`](list-row.md) for a list that stays as it is.

## How it is made

`AntAnimatedRows<T>(…)`

- `required List<T> items`: The items, in order.
- `required RawAnimatedRowBuilder<T> itemBuilder`: Builds a row.
- `Object? Function(T)? keyOf`: The key of an item, the same in every list; the item itself when null.
- `double spacing = 0`: The space between two rows.

Used with it: [`AntButton`](button.md), [`AntList`](grouped-list.md), [`AntListItem`](list-row.md).

## Pack a bag

Add an item, sort the bag, then choose a row to take it out. Take one out and add it again before the row has gone: it turns round where it is.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntList(
            bordered: true,
            children: [
              AntAnimatedRows(
                items: bag,
                itemBuilder: (context, item) => AntListItem(
                  title: Text(item),
                  extra: const Text('Take out'),
                  arrow: false,
                  onPressed: () => takeOut(item),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              AntButton(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              AntButton(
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
```
