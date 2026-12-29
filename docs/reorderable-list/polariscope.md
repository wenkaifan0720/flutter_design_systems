# Reorderable list in Polariscope

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/polariscope.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/polariscope.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/polariscope.md) for rows that come and go by themselves.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Order the stops

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The rows' items, in order.
- `onReorder`: Called to move the item at `from` to `to`.
- `labelOf`: An item's words, for its row and for the screen reader.
- `itemBuilder`: A row's content; its `labelOf` in body text when null.
- `keyOf`: An item's lasting key; the item itself when null.
- `longPressToDrag`: Whether a long press anywhere on a row picks it up.
- `shrinkWrap`: Whether the list is as tall as its rows (true) or fills and scrolls.
- `controller`: Its scroll position.

API: [PolariscopeReorderableList](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** Hold a row for a moment, then drag it.
- **Screen readers.** Give each row a name. It offers Move up, Move down, Move to start and Move to end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
