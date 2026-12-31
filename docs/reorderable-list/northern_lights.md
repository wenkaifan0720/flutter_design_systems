# Reorderable list in Northern Lights

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/northern_lights.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/northern_lights.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/northern_lights.md) for rows that come and go by themselves.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Order the stops

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        // Lines up with the text of the rows.
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: AuroraButton(
            onPressed: () => move(0, 1),
            child: const Text('Move first down'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items in their order.
- `onReorder`: Called to move the item at `from` to `to`, which counts without that item.
- `labelOf`: The text of an item, for its row and for a screen reader.
- `itemBuilder`: Builds what is in a row; null shows the `labelOf` text.
- `keyOf`: What identifies an item; null takes the item itself.
- `longPressToDrag`: Whether a long press on a row picks it up.
- `shrinkWrap`: Whether the list is as high as its rows, and doesn't scroll by itself.
- `controller`: The scroll controller.

API: [AuroraReorderableList](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
