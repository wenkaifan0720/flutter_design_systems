# Reorderable list: `Win95ReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`Win95Table`](data-table.md) for rows sorted by a value.
- [`Win95Board`](board.md) for cards in several columns.
- [`Win95AnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`Win95ReorderableListView<T>(…)`

- `required List<T> items`: What the rows are about, in order.
- `required void Function(int, int) onReorder`: Called with the old and the new place of a row that was moved.
- `required String Function(T) labelOf`: The name of an item, for its row and for a screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of a row, if it is more than its name.
- `Object Function(T)? keyOf`: What tells an item from the others, if it isn't the item itself.
- `bool dragWithMouse = false`: Whether a mouse can also drag a row by its content.
- `bool shrinkWrap = true`: Whether the list is as high as its rows.
- `ScrollController? controller`: The scroll position, if the list is not as high as its rows.

Used with it: [`Win95Button`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95ReorderableListView<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        Win95Button(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
