# Reorderable list in HyperOS

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hyper.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hyper.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/hyper.md) for rows that come and go by themselves.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Order the stops

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperListGroup(
          children: [
            HyperReorderableList<String>(
              items: stops,
              labelOf: (stop) => stop,
              onReorder: move,
            ),
          ],
        ),
        const SizedBox(height: 12),
        HyperButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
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
- `style`: The background of the row you hold, the colour of the handle, and the padding and least height of a row.

API: [HyperReorderableList](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
