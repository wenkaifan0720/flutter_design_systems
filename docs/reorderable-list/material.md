# Reorderable list in Material (Flutter)

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material.md) for rows in a fixed order.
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

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
