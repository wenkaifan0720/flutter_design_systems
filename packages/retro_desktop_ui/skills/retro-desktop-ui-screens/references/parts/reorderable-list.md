# Reorderable list: `RetroDesktopReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`RetroDesktopDataTable`](data-table.md) for rows sorted by a value.
- [`RetroDesktopBoard`](board.md) for cards in several columns.
- [`RetroDesktopAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`RetroDesktopReorderableListView<T>(…)`

- `required List<T> items`: The values of the rows.
- `required void Function(int, int) onReorder`: Called when a row was moved.
- `required String Function(T) labelOf`: Returns the name of a row for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds a row; its handle is added at its end.
- `Object Function(T)? keyOf`: Returns what identifies a row; null takes the value.
- `bool shrinkWrap = true`: Whether it is only as high as its rows, and doesn't scroll.
- `String? gripLabel`: The name of the handles for a screen reader; null takes one in the app's language.
- `MouseCursor? mouseCursor`: The mouse pointer over a handle; null shows a hand.

Used with it: [`RetroDesktopListTile`](list-row.md), [`RetroDesktopSurface`](page.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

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
```
