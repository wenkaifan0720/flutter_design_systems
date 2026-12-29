# Reorderable list in Claymorphism

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/clay.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/clay.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/clay.md) for rows that come and go by themselves.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Order the stops

```dart
import 'package:clay_ui/clay_ui.dart';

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
      child: ClayReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => ClayListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The rows, in order.
- `onReorder`: A row moved: its index `from`, and the index it now sits before, `to`.
- `itemBuilder`: A row's content, after its grip.
- `labelOf`: What a screen reader calls a row.
- `shrinkWrap`: Whether it sizes to its rows (inside another scroll).

API: [ClayReorderableList](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** Hold a row for a moment, then drag it.
- **Screen readers.** Give each row a name. It offers Move up, Move down, Move to start and Move to end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
