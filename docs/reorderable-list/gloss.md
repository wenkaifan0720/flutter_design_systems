# Reorderable list in Gloss

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/gloss.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/gloss.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/gloss.md) for rows that come and go by themselves.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Order the stops

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      child: GlossReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => GlossListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items.
- `onReorder`: Moves the item at `from` to `to`, counted after it is taken out.
- `itemBuilder`: A row's body.
- `labelOf`: An item's label, for a screen reader's moves.
- `shrinkWrap`: Whether it is as tall as its rows (inside another scroll).

API: [GlossReorderableList](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
