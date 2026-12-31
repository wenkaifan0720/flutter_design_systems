# Reorderable list: `ComicReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`ComicDataTable`](data-table.md) for rows sorted by a value.
- [`ComicBoard`](board.md) for cards in several columns.
- [`ComicAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`ComicReorderableListView<T>(…)`

- `required List<T> items`: The items, in their order.
- `required void Function(int, int) onReorder`: Called with the old and the new index of an item.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds an item.
- `required String Function(T) labelOf`: The name of an item for a screen reader.
- `Object Function(T)? keyOf`: The key of an item, when the item itself can't be one.
- `bool shrinkWrap = false`: Whether it is as tall as its rows, for a page that scrolls.
- `ScrollController? controller`: The scroll controller, when it scrolls itself.
- `EdgeInsetsGeometry? padding`: The space around the rows.

Used with it: [`ComicListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      height: 240,
      child: ComicReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        shrinkWrap: true,
        itemBuilder: (context, stop) => ComicListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          semanticLabel: '$stop, make first',
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
