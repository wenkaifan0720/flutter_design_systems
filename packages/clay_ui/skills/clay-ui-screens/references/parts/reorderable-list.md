# Reorderable list: `ClayReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`ClayDataTable`](data-table.md) for rows sorted by a value.
- [`ClayBoard`](board.md) for cards in several columns.
- [`ClayAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`ClayReorderableList<T>(…)`

- `required List<T> items`: The values of the rows.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to before the item at `to`.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content of a row.
- `required String Function(T) labelOf`: The name of a row for a screen reader.
- `bool shrinkWrap = true`: Whether the list is only as high as its rows.

Used with it: [`ClayListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      child: ClayReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => ClayListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
