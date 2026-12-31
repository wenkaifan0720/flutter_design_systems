# Reorderable list in Retro Desktop

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/retro_desktop.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/retro_desktop.md) for cards in several columns.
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

- `items`: The values of the rows.
- `onReorder`: Called when a row was moved.
- `labelOf`: Returns the name of a row for a screen reader.
- `itemBuilder`: Builds a row; its handle is added at its end.
- `keyOf`: Returns what identifies a row; null takes the value.
- `shrinkWrap`: Whether it is only as high as its rows, and doesn't scroll.
- `gripLabel`: The name of the handles for a screen reader; null takes one in the app's language.

API: [RetroDesktopReorderableListView](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
