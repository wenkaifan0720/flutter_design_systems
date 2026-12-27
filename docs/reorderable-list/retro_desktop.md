# Reorderable list in Retro Desktop

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/retro_desktop.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/retro_desktop.md) for rows that come and go by themselves.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Order the stops

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SizedBox(
        height: 200,
        child: RetroDesktopReorderableListView<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
          itemBuilder: (context, stop) => RetroDesktopListTile(
            title: Text(stop),
            subtitle: Text('Make first'),
            semanticLabel: '$stop, make first',
            onPressed: () => move(stops.indexOf(stop), 0),
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The rows' values, in order.
- `onReorder`: Reports the old index and the new index after removal.
- `labelOf`: A row's name for a screen reader.
- `itemBuilder`: Builds the content for each item.
- `keyOf`: Returns a stable identity for each item as its position changes.
- `shrinkWrap`: Whether the list takes only its rows' height.
- `gripLabel`: The grip's name for a screen reader.

API: [RetroDesktopReorderableListView](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
