# Reorderable list in Civic

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/civic.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/civic.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/civic.md) for rows that come and go by themselves.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Order the stops

Enter or Space on a row’s grip opens a menu with Move up and Move down. Alt with an arrow key moves the row at once.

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

- `items`: The rows, in order.
- `onReorder`: Receives a row’s old and new positions.
- `labelOf`: Says each row.
- `itemBuilder`: Builds a row of its own where its text is not enough.
- `moveUpLabel`: The word for “Move up” in the menu that a row’s grip opens.
- `moveDownLabel`: The word for “Move down” in the same menu.

API: [CivicReorderableList](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
