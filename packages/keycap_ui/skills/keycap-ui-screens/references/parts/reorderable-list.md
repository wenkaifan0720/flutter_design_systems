# Reorderable list: `KeycapReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`KeycapDataTable`](data-table.md) for rows sorted by a value.
- [`KeycapBoard`](board.md) for cards in several columns.
- [`KeycapAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`KeycapReorderableList<T>(…)`

- `required List<T> items`: The rows, in order.
- `required String Function(T) title`: Returns the text of a row.
- `required void Function(int, int) onReorder`: Called with the old and the new index of a row that was moved.
- `String? Function(T)? subtitle`: Returns a second text below the first one; null shows none.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of a row in place of `title` and `subtitle`.

Used with it: [`KeycapButton`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 150,
          child: KeycapReorderableList<String>(
            items: stops,
            title: (stop) => stop,
            onReorder: move,
          ),
        ),
        const SizedBox(height: 12),
        KeycapButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
