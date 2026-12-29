# Reorderable list in IBM Carbon

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/carbon.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/carbon.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/carbon.md) for rows that come and go by themselves.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Order the stops

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      child: CarbonReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        shrinkWrap: true,
        onReorder: move,
        itemBuilder: (context, stop) => CarbonListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Called with an item's old place and its new one.
- `itemBuilder`: Builds an item's row.
- `labelOf`: An item's name, for a screen reader.
- `shrinkWrap`: Whether the list sizes itself to its rows.
- `style`: Overrides, over `CarbonThemeData.reorderableListStyle`: the rows' text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), each row's padding (`RawStyle.padding`) and least size (`RawStyle.minimumSize`), the grip (`RawStyle.iconColor`, `RawStyle.iconSize`) and its cursor (`RawStyle.mouseCursor`), the lines between rows (`RawStyle.side`, else `RawStyle.sideColor`), and the row lifted in a drag (its fill `RawStyle.backgroundColor`, its outline `RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`, and `RawStyle.shadows`).

API: [CarbonReorderableList](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** Hold a row for a moment, then drag it.
- **Screen readers.** Give each row a name. It offers Move up, Move down, Move to start and Move to end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
