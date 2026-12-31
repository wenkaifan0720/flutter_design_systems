# Reorderable list in HyperOS

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hyper.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/hyper.md) for cards in several columns.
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

- `items`: The items in their order.
- `onReorder`: Called to move the item at `from` to `to`, which counts without that item.
- `labelOf`: The text of an item, for its row and for a screen reader.
- `itemBuilder`: Builds what is in a row; null shows the `labelOf` text.
- `keyOf`: What identifies an item; null takes the item itself.
- `longPressToDrag`: Whether a long press on a row picks it up.
- `shrinkWrap`: Whether the list is as high as its rows, and doesn't scroll by itself.
- `controller`: The scroll controller.
- `style`: Its style, over `HyperThemeData.reorderableListStyle`: the background of the row that is moved, the text, the colour of the handle, the space inside and the smallest height of a row, and the mouse cursor.

API: [HyperReorderableList](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
