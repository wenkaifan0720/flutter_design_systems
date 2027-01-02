# Animated rows

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list.md) when people put the rows in order themselves.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end.md) for rows that keep coming at the end, such as a chat.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for a list that stays as it is.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/cupertino.md).

## Pack a bag

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class PackBag extends StatefulWidget {
  const PackBag({super.key});
  @override
  State<PackBag> createState() => _PackBagState();
}

class _PackBagState extends State<PackBag> {
  final spare = ['Umbrella', 'Camera', 'Socks'];
  List<String> bag = ['Passport', 'Charger', 'Book'];

  void add() => setState(
    () => bag = [...bag.take(1), spare.removeLast(), ...bag.skip(1)],
  );

  void takeOut(String item) => setState(() {
    spare.add(item);
    bag = [...bag]..remove(item);
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          AntList(
            bordered: true,
            children: [
              AntAnimatedRows(
                items: bag,
                itemBuilder: (context, item) => AntListItem(
                  title: Text(item),
                  extra: const Text('Take out'),
                  arrow: false,
                  onPressed: () => takeOut(item),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              AntButton(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              AntButton(
                onPressed: () => setState(() => bag = [...bag]..sort()),
                child: const Text('Sort'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: PackBag()),
  ),
);
```

## Parameters

- `items`: The items, in order.
- `itemBuilder`: Builds a row.
- `keyOf`: The key of an item, the same in every list; the item itself when null.
- `spacing`: The space between two rows.

API: [AntAnimatedRows](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAnimatedRows-class.html)

## Shared behaviour

- **Keyboard and focus.** When the row with the focus goes, the focus moves to the row after it, or before it at the end.
- **Screen readers.** The rows are read in their new order at once. A row on its way out is no longer read.
- **Motion.** With Reduce Motion the rows are in their new places at once.
- **Direction and type.** A row takes the height its text needs, at 200% as well. Every row is built, so keep it to some hundred; use a lazy list for thousands.
