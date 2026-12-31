# Reorderable list: `CivicReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`CivicTable`](data-table.md) for rows sorted by a value.
- [`CivicBoard`](board.md) for cards in several columns.
- [`CivicAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`CivicReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called when a row was moved, with its old index and its new one in the list without the row.
- `required String Function(T) labelOf`: The text of an item, for its row and for a screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of a row; the text when null.
- `Object Function(T)? keyOf`: The key of an item; the item itself when null.
- `String? moveUpLabel`: The label of the menu for moving a row up; "Move up" in the app's language when null.
- `String? moveDownLabel`: The label of the menu for moving a row down; "Move down" in the app's language when null.

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:civic_ui/civic_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Pier', 'Market', 'Park'];

  @override
  Widget build(BuildContext context) => CivicReorderableList<String>(
    items: stops,
    labelOf: (stop) => stop,
    onReorder: (from, to) =>
        setState(() => stops.insert(to, stops.removeAt(from))),
  );
}
```
