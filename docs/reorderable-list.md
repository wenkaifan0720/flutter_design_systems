# Reorderable list

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows.md) for rows that come and go by themselves.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/cupertino.md).

## Order the stops

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `onReorder`: Called to move the item at `from` to `to`.
- `labelOf`: The label of an item, for its row and for a screen reader.
- `itemBuilder`: Builds the content of a row; the label when null.
- `keyOf`: The key of an item, different for each; the item itself when null.
- `longPressToDrag`: Whether a long press on a row moves it.
- `shrinkWrap`: Whether it is as tall as its rows; when false, it fills its parent and scrolls.
- `controller`: The controller for scrolling; null creates one.

API: [AntReorderableList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntReorderableList-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
