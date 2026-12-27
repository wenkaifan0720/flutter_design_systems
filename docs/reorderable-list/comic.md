# Reorderable list in Comic

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/comic.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/comic.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/comic.md) for rows that come and go by themselves.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Order the stops

```dart
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        shrinkWrap: true,
        itemBuilder: (context, stop) => ComicListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          semanticLabel: '$stop, make first',
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The rows, in their order.
- `onReorder`: Told the row moved from one index to another.
- `itemBuilder`: Draws a row's content.
- `labelOf`: What a screen reader calls a row.
- `keyOf`: A row's identity, when the item itself is not.
- `shrinkWrap`: Whether the list is only as tall as its rows.
- `controller`: The scroll position.
- `padding`: Space around the rows.

API: [ComicReorderableListView](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
