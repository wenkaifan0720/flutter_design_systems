# Reorderable list in Minimal

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/minimal.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/minimal.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/minimal.md) for rows that come and go by themselves.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Order the stops

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: SizedBox(
      height: 200,
      child: MinimalReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => MinimalListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in their order.
- `onReorder`: Called with the old and the new index of an item.
- `labelOf`: The name of an item for a screen reader.
- `itemBuilder`: Builds a row, after its grip.
- `keyOf`: What tells the items apart, such as an id; null uses the item itself.
- `dragWithMouse`: Whether a mouse drags a row from anywhere on it, and not only by its grip.
- `feedbackBuilder`: Builds what goes along as a row is dragged, at most as large as the row.
- `shrinkWrap`: Whether it is as tall as its rows, for a page that scrolls.
- `controller`: The scroll controller, when it scrolls itself.

API: [MinimalReorderableListView](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
