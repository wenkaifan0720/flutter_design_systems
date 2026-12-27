# Reorderable list in Liquid Glass

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/liquid_glass.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/liquid_glass.md) for rows that come and go by themselves.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Order the stops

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

void main() => runApp(
  const GlassApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Moves the item at `from` to `to`, counted after it left.
- `itemBuilder`: Builds an item's row, with the `grabber` to put at its end.
- `labelOf`: What a screen reader calls an item, when it is told where the item has gone.
- `keyOf`: Tells items apart as they move; the item itself when null.
- `header`: A short title above the card, as a `GlassListSection`'s.
- `footer`: Words under the card, as a `GlassListSection`'s.
- `grabberLabel`: What a screen reader calls each grabber.

API: [GlassReorderableSection](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassReorderableSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
