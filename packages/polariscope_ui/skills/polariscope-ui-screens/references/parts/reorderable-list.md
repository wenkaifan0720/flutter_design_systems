# Reorderable list: `PolariscopeReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`PolariscopeDataTable`](data-table.md) for rows sorted by a value.
- [`PolariscopeBoard`](board.md) for cards in several columns.
- [`PolariscopeAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`PolariscopeReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to `to`.
- `required String Function(T) labelOf`: The name of an item, for its row and for a screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of a row; when null it shows the name of the item.
- `Object Function(T)? keyOf`: The key of an item, different for each; the item itself when null.
- `bool longPressToDrag = true`: Whether a long press on a row moves it.
- `bool shrinkWrap = true`: Whether it is as tall as its rows; when false, it fills its parent and scrolls.
- `ScrollController? controller`: The controller for scrolling; null creates one.

Used with it: [`PolariscopeButton`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
