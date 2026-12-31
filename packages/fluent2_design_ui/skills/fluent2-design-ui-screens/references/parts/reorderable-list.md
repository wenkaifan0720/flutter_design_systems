# Reorderable list: `Fluent2ReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`Fluent2DataGrid`](data-table.md) for rows sorted by a value.
- [`Fluent2Board`](board.md) for cards in several columns.
- [`Fluent2AnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`Fluent2ReorderableListView<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called when a row was moved: take the item out at `from` and insert it at `to` in your list.
- `required String Function(T) labelOf`: Returns the name of a row, for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content of a row.
- `bool shrinkWrap = false`: Whether the list is only as tall as its rows.

Used with it: [`Fluent2ListItem`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Fluent2ReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        shrinkWrap: true,
        itemBuilder: (context, stop) => Fluent2ListItem(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
