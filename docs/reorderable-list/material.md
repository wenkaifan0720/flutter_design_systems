# Reorderable list in Material (Flutter)

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/material.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/material.md) for rows that come and go by themselves.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Order the stops

```dart
import 'package:material_ui/material_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];

  void move(int from, int to) {
    setState(() => stops.insert(to, stops.removeAt(from)));
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 200,
      child: ReorderableListView(
        onReorderItem: move,
        children: [
          for (final (index, stop) in stops.indexed)
            ListTile(
              key: ValueKey(stop),
              title: Text(stop),
              subtitle: const Text('Make first'),
              onTap: () => move(index, 0),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: OrderStops())),
  ),
);
```

## Parameters

- `children`: The rows, each with its own key.
- `onReorderItem`: Called with the old and new index of a moved row.
- `buildDefaultDragHandles`: Whether each row gets a drag handle, or a long press on a phone.
- `header`: A widget above the rows that does not move.
- `proxyDecorator`: Decorates the row while it is being dragged.

API: [ReorderableListView](https://pub.dev/documentation/material_ui/latest/material_ui/ReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
