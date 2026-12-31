# Reorderable list in Hologram

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hologram.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/hologram.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/hologram.md) for rows that come and go by themselves.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Order the stops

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
- `onReorder`: Called when an item was moved, with its old and its new index, both counted before the move.
- `labelOf`: The text of an item, also for a screen reader.
- `itemBuilder`: Builds the content of an item; null shows its text.
- `keyOf`: What identifies an item while it moves; null uses the item itself.
- `longPressToDrag`: Whether holding an item and dragging moves it too.
- `shrinkWrap`: Whether the list is as high as its items, to use it inside another scroll view.
- `controller`: The scroll controller; null creates one.
- `padding`: The space round the items.
- `style`: Its style, over `HologramThemeData.reorderableListStyle`.

API: [HologramReorderableList](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
