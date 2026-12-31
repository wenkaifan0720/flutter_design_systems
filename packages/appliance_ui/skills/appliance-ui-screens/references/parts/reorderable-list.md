# Reorderable list: `ApplianceReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`ApplianceDataTable`](data-table.md) for rows sorted by a value.
- [`ApplianceBoard`](board.md) for cards in several columns.
- [`ApplianceAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`ApplianceReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called with the index a row had and its new one.
- `required String Function(T) labelOf`: The name of an item for a screen reader.
- `String Function(T)? title`: The title of a row; `itemBuilder` comes before it.
- `String? Function(T)? subtitle`: A second line under the title; null for none.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of a row; null shows `title` and `subtitle`.
- `bool shrinkWrap = true`: Whether it is as high as its rows, as in another scroll view.

Has to be true: `title != null || itemBuilder != null`.

Used with it: [`ApplianceButton`](button.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          child: ApplianceReorderableList<String>(
            items: stops,
            labelOf: (stop) => stop,
            title: (stop) => stop,
            onReorder: move,
          ),
        ),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text('Move first down'),
          onPressed: () => move(0, 1),
        ),
      ],
    ),
  );
}
```
