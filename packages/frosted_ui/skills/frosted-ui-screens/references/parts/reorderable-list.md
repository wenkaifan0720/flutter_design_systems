# Reorderable list: `FrostedReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`FrostedDataTable`](data-table.md) for rows sorted by a value.
- [`FrostedBoard`](board.md) for cards in several columns.
- [`FrostedAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`FrostedReorderableListView<T>(…)`

- `required List<T> items`: The items.
- `required void Function(int, int) onReorder`: Called to move an item from one index to another.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content of a row, without its handle.
- `required String Function(T) labelOf`: The name of an item for a screen reader.
- `Object Function(T)? keyOf`: What an item is recognised by; null uses the item itself.
- `bool shrinkWrap = false`: Whether the list is only as high as its rows.
- `ScrollController? controller`: The scroll controller.
- `EdgeInsetsGeometry? padding`: The space round the rows.

Used with it: [`FrostedListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    child: SizedBox(
      height: 200,
      child: FrostedReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        shrinkWrap: true,
        onReorder: move,
        itemBuilder: (context, stop) => FrostedListTile(
          title: Text(stop),
          meta: Text('Make first'),
          onPressed: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
