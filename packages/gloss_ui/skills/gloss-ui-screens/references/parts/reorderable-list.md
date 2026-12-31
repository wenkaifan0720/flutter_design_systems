# Reorderable list: `GlossReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`GlossDataTable`](data-table.md) for rows sorted by a value.
- [`GlossBoard`](board.md) for cards in several columns.
- [`GlossAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`GlossReorderableList<T>(…)`

- `required List<T> items`: The items.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to `to`, counted after it is taken out.
- `required Widget Function(BuildContext, T) itemBuilder`: A row's body.
- `required String Function(T) labelOf`: An item's text, for a screen reader.
- `bool shrinkWrap = true`: Whether it is as tall as its rows, as inside another scroll view.

Used with it: [`GlossListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      child: GlossReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => GlossListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
