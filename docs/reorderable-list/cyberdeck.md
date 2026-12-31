# Reorderable list in Cyberpunk

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/cyberdeck.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/cyberdeck.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/cyberdeck.md) for rows that come and go by themselves.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Order the stops

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        SizedBox(
          height: 150,
          child: CyberdeckReorderableList<String>(
            items: stops,
            labelOf: (stop) => stop,
            onReorder: move,
          ),
        ),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items in their order.
- `onReorder`: Called to move the item at `from` to `to`.
- `labelOf`: The text of an item, for its row and for a screen reader.
- `shrinkWrap`: Whether the list is as high as its rows, and doesn't scroll by itself.

API: [CyberdeckReorderableList](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
