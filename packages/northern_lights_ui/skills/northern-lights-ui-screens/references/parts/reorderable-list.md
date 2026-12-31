# Reorderable list: `AuroraReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`AuroraDataTable`](data-table.md) for rows sorted by a value.
- [`AuroraBoard`](board.md) for cards in several columns.
- [`AuroraAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`AuroraReorderableList<T>(…)`

- `required List<T> items`: The items in their order.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to `to`, which counts without that item.
- `required String Function(T) labelOf`: The text of an item, for its row and for a screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds what is in a row; null shows the `labelOf` text.
- `Object Function(T)? keyOf`: What identifies an item; null takes the item itself.
- `bool longPressToDrag = true`: Whether a long press on a row picks it up.
- `bool shrinkWrap = true`: Whether the list is as high as its rows, and doesn't scroll by itself.
- `ScrollController? controller`: The scroll controller.

Used with it: [`AuroraButton`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        // Lines up with the text of the rows.
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: AuroraButton(
            onPressed: () => move(0, 1),
            child: const Text('Move first down'),
          ),
        ),
      ],
    ),
  );
}
```
