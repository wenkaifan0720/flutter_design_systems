# Animated rows: `GlassAnimatedRows`

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [`GlassReorderableSection`](reorderable-list.md) when people put the rows in order themselves.
- [`GlassFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.
- [`GlassListRow`](list-row.md) for a list that stays as it is.

## How it is made

`GlassAnimatedRows<T>(…)`

- `required List<T> items`: The items, in order.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds an item's row.
- `Object? Function(T)? keyOf`: What tells an item from the others and stays the same from list to list; the item itself when null.
- `double spacing = 0`: The room between two rows.
- `Color? background`: The colour behind each row, that of the card or the page they lie on, so that a row on its way covers those it passes; none when null.

Used with it: [`GlassButton`](button.md), [`GlassListRow`](list-row.md).

## Pack a bag

Add an item, sort the bag, then choose a row to take it out. Take one out and add it again before the row has gone: it turns round where it is.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        children: [
          GlassAnimatedRows(
            items: bag,
            // The page's colour, so that a row covers those it passes.
            background:
                MediaQuery.platformBrightnessOf(context) == Brightness.dark
                ? const Color(0xFF000000)
                : const Color(0xFFFFFFFF),
            itemBuilder: (context, item) => GlassListRow(
              title: Text(item),
              additionalInfo: const Text('Take out'),
              onTap: () => takeOut(item),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              GlassButton(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              GlassButton(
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
