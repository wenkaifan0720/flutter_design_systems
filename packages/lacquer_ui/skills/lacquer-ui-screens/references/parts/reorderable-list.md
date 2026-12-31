# Reorderable list: `LacquerReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`LacquerDataTable`](data-table.md) for rows sorted by a value.
- [`LacquerBoard`](board.md) for cards in several columns.
- [`LacquerAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`LacquerReorderableList<T>(…)`

- `required List<T> items`: The items, in their order.
- `required void Function(int, int) onReorder`: Called when a row is moved, with its index `from` and the index `to` that it is now before.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content of a row, after its handle.
- `required String Function(T) labelOf`: The name of a row for a screen reader.
- `bool shrinkWrap = true`: Whether it sizes to its rows (inside another scroll).

Used with it: [`LacquerListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      child: LacquerReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => LacquerListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
