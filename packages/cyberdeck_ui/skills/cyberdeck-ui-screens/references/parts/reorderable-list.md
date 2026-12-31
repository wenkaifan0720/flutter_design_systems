# Reorderable list: `CyberdeckReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`CyberdeckDataTable`](data-table.md) for rows sorted by a value.
- [`CyberdeckBoard`](board.md) for cards in several columns.
- [`CyberdeckAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`CyberdeckReorderableList<T>(…)`

- `required List<T> items`: The items in their order.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to `to`.
- `required String Function(T) labelOf`: The text of an item, for its row and for a screen reader.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds what is in a row beside the handle; null shows the `labelOf` text.
- `bool shrinkWrap = true`: Whether the list is as high as its rows, and doesn't scroll by itself.

Used with it: [`CyberdeckButton`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        SizedBox(
          height: 150,
          child: CyberdeckReorderableList<String>(
            items: stops,
            labelOf: (stop) => stop,
            onReorder: move,
          ),
        ),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
