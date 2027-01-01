# Reorderable list: `MinimalReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`MinimalDataTable`](data-table.md) for rows sorted by a value.
- [`MinimalBoard`](board.md) for cards in several columns.
- [`MinimalAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`MinimalReorderableListView<T>(…)`

- `required List<T> items`: The items, in their order.
- `required void Function(int, int) onReorder`: Called with the old and the new index of an item.
- `required String Function(T) labelOf`: The name of an item for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds a row, after its grip.
- `Object Function(T)? keyOf`: What tells the items apart, such as an id; null uses the item itself.
- `Widget? Function(BuildContext, RawDrag<T>)? feedbackBuilder`: Builds what goes along as a row is dragged, at most as large as the row.
- `bool dragWithMouse = false`: Whether a mouse drags a row from anywhere on it, and not only by its grip.
- `bool shrinkWrap = true`: Whether it is as tall as its rows, for a page that scrolls.
- `ScrollController? controller`: The scroll controller, when it scrolls itself.

## Its pieces

`RawDrag<T>(…)`: What is dragged, as a `RawDragTarget` and `RawDragPlaces` hear of it.

- `required T taken`: The thing that was taken.
- `required List<T> items`: The things that are dragged: `taken`, or all in `RawDragArea.selected` if it is one of them, in their order there.
- `RawDragEdge? edge`: The edge that is dragged; null if the thing itself is.
- `Offset grab = Offset.zero`: From the top start corner of `taken` to where the pointer holds it, or from its bottom end corner if its end is dragged.

Used with it: [`MinimalListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => MinimalListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
