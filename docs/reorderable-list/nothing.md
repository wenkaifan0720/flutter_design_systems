# Reorderable list in Nothing OS

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/nothing.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/nothing.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/nothing.md) for rows that come and go by themselves.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Order the stops

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NothingReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        // Lines up with the text of the rows.
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: NothingButton(
            onPressed: () => move(0, 1),
            child: const Text('Move first down'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Called with the old and the new position when an item is moved.
- `labelOf`: The text of an item. A screen reader reads it too.
- `itemBuilder`: Builds the content of a row. By default it shows the item's text.
- `keyOf`: A key that stays the same for an item. By default the item itself.
- `longPressToDrag`: Whether you can press and hold anywhere on a row to pick it up.
- `shrinkWrap`: Whether the list is only as tall as its rows. When false it fills the space and scrolls.
- `controller`: The scroll controller of the list.

API: [NothingReorderableList](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
