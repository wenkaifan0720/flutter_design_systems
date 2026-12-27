# Reorderable list in Hologram

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hologram.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/hologram.md) for rows that come and go by themselves.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Order the stops

Tab to an item's handle; Alt+Up and Alt+Down move the item.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
          shrinkWrap: true,
        ),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Called when an item moves from `from` to `to` (indices before the move).
- `labelOf`: An item's words, and what a screen reader hears of it.
- `itemBuilder`: An item's content; null for its words.
- `keyOf`: An item's identity across moves; null for the item itself.
- `longPressToDrag`: Whether a long press anywhere on an item lifts it.
- `shrinkWrap`: Whether the list is as tall as its items, in a scroll view of the app's.
- `controller`: Its scroll controller.
- `padding`: Room round the items.
- `style`: Overrides, over `HologramThemeData.reorderableListStyle`, for each state: the items' light (`sideColor`), the words (`foregroundColor`, `textStyle`) and the corners (`borderRadius`).

API: [HologramReorderableList](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
