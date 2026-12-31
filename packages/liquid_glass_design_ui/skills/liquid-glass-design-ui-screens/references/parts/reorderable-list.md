# Reorderable list: `GlassReorderableSection`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`GlassTable`](data-table.md) for rows sorted by a value.
- [`GlassBoard`](board.md) for cards in several columns.
- [`GlassAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`GlassReorderableSection<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Moves the item at `from` to `to`, counted after it left.
- `required Widget Function(BuildContext, T, Widget) itemBuilder`: Builds an item's row, with the `grabber` to put at its end.
- `required String Function(T) labelOf`: What a screen reader calls an item, when it is told where the item has gone.
- `Object Function(T)? keyOf`: Tells items apart as they move; the item itself when null.
- `Widget? header`: A short title above the card, as a `GlassListSection`'s.
- `Widget? footer`: Words under the card, as a `GlassListSection`'s.
- `String? grabberLabel`: What a screen reader calls each grabber; the word of the app's language when null.
- `EdgeInsetsGeometry? margin`: The room beside the card, as a `GlassListSection`'s.
- `Brightness? brightness`: Light or dark; null follows the platform.

Used with it: [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md).

## Order the stops

Move Park below Market, then move it back. Where a row says Make first, a press on it brings that stop to the top.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});

  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];

  void move(int from, int to) =>
      setState(() => stops.insert(to, stops.removeAt(from)));

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 240,
      child: GlassList(
        children: [
          GlassReorderableSection<String>(
            items: stops,
            labelOf: (stop) => stop,
            onReorder: move,
            itemBuilder: (context, stop, grabber) => GlassListRow(
              title: Text(stop),
              subtitle: const Text('Make first'),
              trailing: grabber,
              onTap: () => move(stops.indexOf(stop), 0),
            ),
          ),
        ],
      ),
    ),
  );
}
```
