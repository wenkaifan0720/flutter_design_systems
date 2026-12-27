# Reorderable list in Material Expressive

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material_expressive.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/material_expressive.md) for rows that come and go by themselves.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Order the stops

The Material Expressive handle starts a pointer drag. With the keyboard, focus the row you want first and activate it.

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

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `itemCount`: How many items.
- `itemBuilder`: Builds the content for each item.
- `onReorder`: Reports the old index and the new index after removal.
- `segmented`: Whether the items are segments.
- `containerColor`: The items' container colour at rest.

API: [ExpressiveReorderableListView](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
