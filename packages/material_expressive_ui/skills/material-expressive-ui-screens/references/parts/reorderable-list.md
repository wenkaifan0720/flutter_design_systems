# Reorderable list: `ExpressiveReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`ExpressiveDataTable`](data-table.md) for rows sorted by a value.
- [`ExpressiveBoard`](board.md) for cards in several columns.
- [`ExpressiveAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`ExpressiveReorderableListView(…)`

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the row with this index.
- `required void Function(int, int) onReorder`: Called with the old and the new index of the moved row.
- `bool segmented = true`: Whether the rows have a small space between them and round outer corners.
- `Color? containerColor`: The background of the rows; the theme's when null.

## Its pieces

`ExpressiveReorderHandle(…)`: The handle to drag a row of an `ExpressiveReorderableListView`.

- `required int index`: The index of the row.
- `String? semanticLabel`: The name for a screen reader; "Reorder" when null.

Used with it: [`ExpressiveListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    child: SingleChildScrollView(
      child: ExpressiveReorderableListView(
        itemCount: stops.length,
        onReorder: move,
        itemBuilder: (context, i) => ExpressiveListTile(
          key: ValueKey(stops[i]),
          title: Text(stops[i]),
          subtitle: const Text('Make first'),
          onTap: () => move(i, 0),
          trailing: ExpressiveReorderHandle(index: i),
        ),
      ),
    ),
  );
}
```
