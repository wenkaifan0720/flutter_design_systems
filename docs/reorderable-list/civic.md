# Reorderable list in Civic

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/civic.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/civic.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/civic.md) for rows that come and go by themselves.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Order the stops

Enter or Space on the grip of a row opens a menu with Move up and Move down.

```dart
import 'package:civic_ui/civic_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Pier', 'Market', 'Park'];

  @override
  Widget build(BuildContext context) => CivicReorderableList<String>(
    items: stops,
    labelOf: (stop) => stop,
    onReorder: (from, to) =>
        setState(() => stops.insert(to, stops.removeAt(from))),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Called when a row was moved, with its old index and its new one in the list without the row.
- `labelOf`: The text of an item, for its row and for a screen reader.
- `itemBuilder`: Builds the content of a row; the text when null.
- `moveUpLabel`: The label of the menu for moving a row up; "Move up" in the app's language when null.
- `moveDownLabel`: The label of the menu for moving a row down; "Move down" in the app's language when null.

API: [CivicReorderableList](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
