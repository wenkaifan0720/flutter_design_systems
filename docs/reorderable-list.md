# Reorderable list

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table.md) for rows sorted by a value.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for rows in a fixed order.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows.md) for rows that come and go by themselves.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/cupertino.md).

## Order the stops

Drag the grip to reorder a row, or activate Move first down with the keyboard.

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

void main() => runApp(
  const ApplianceApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Moves the item at the first index to the second.
- `labelOf`: An item's name for a screen reader.
- `title`: A row's label.
- `subtitle`: A row's second line.
- `shrinkWrap`: Whether it is as tall as its rows (inside another scroll view).

API: [ApplianceReorderableList](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a stop and activate Make first to move it to the start. Where the look handles Alt with Up or Down, those keys move the focused stop one position. The look’s note gives any other controls.
- **Screen readers.** Read the order of the stops after moving one. Check the move actions the look exposes on each item.
- **Direction and type.** The route still runs from top to bottom in RTL. Larger type should leave room for each stop and its handle.
