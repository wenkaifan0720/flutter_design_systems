# Reorderable list: `NeumorphicReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`NeumorphicDataTable`](data-table.md) for rows sorted by a value.
- [`NeumorphicBoard`](board.md) for cards in several columns.
- [`NeumorphicAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`NeumorphicReorderableListView<T>(…)`

- `required List<T> items`: The values of the rows.
- `required void Function(int, int) onReorder`: Called when a row was moved.
- `required String Function(T) labelOf`: The name of a row for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: The content of a row.
- `bool shrinkWrap = true`: Whether it is only as high as its rows, and doesn't scroll.

Used with it: [`NeumorphicListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => NeumorphicListTile(
          title: Text('$stop, make first'),
          onPressed: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
