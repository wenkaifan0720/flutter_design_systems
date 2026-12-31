# Reorderable list: `HologramReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`HologramDataTable`](data-table.md) for rows sorted by a value.
- [`HologramBoard`](board.md) for cards in several columns.
- [`HologramAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`HologramReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called when an item was moved, with its old and its new index, both counted before the move.
- `required String Function(T) labelOf`: The text of an item, also for a screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of an item; null shows its text.
- `Object Function(T)? keyOf`: What identifies an item while it moves; null uses the item itself.
- `bool longPressToDrag = true`: Whether holding an item and dragging moves it too.
- `bool shrinkWrap = false`: Whether the list is as high as its items, to use it inside another scroll view.
- `ScrollController? controller`: The scroll controller; null creates one.
- `EdgeInsetsGeometry? padding`: The space round the items.

Used with it: [`HologramButton`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});

  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];

  void move(int from, int to) {
    setState(() {
      final stop = stops.removeAt(from);
      stops.insert(to, stop);
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HologramReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
          shrinkWrap: true,
        ),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
