# Reorderable list: `StreamlineReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`StreamlineDataTable`](data-table.md) for rows sorted by a value.
- [`StreamlineBoard`](board.md) for cards in several columns.
- [`StreamlineAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`StreamlineReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to `to`.
- `required String Function(T) labelOf`: The name of an item, for its row and for a screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of a row; null shows its name.
- `Object Function(T)? keyOf`: A key for each item; null uses the item itself.
- `bool longPressToDrag = true`: Whether a long press anywhere on a row lifts it.
- `bool shrinkWrap = true`: Whether the list is only as high as its rows.
- `ScrollController? controller`: The scroll controller.

Used with it: [`StreamlineButton`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        StreamlineButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
