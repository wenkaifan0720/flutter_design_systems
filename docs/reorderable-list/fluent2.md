# Reorderable list in Fluent

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/fluent2.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/fluent2.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/fluent2.md) for rows that come and go by themselves.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Order the stops

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Fluent2ReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        shrinkWrap: true,
        itemBuilder: (context, stop) => Fluent2ListItem(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Called when a row was moved: take the item out at `from` and insert it at `to` in your list.
- `labelOf`: Returns the name of a row, for a screen reader.
- `itemBuilder`: Builds the content of a row.
- `shrinkWrap`: Whether the list is only as tall as its rows.

API: [Fluent2ReorderableListView](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2ReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
