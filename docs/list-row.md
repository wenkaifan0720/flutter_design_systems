# List row

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for comparing several facts of each item.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cupertino.md).

## Read a message

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});
  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: AntListItem(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: Its first line.
- `description`: Its second line, quiet.
- `leading`: What stands before the words: an icon, a picture, a check box.
- `extra`: What stands at its end: quiet words, a switch, buttons.
- `arrow`: Whether an arrow at its end says that it leads on; on a phone, a row that can be pressed has one when null.
- `onPressed`: Called on a press; null for a row that is not pressed.
- `onLongPress`: Called on a long press.
- `isSelected`: Whether it is the one that shows beside the list.
- `enabled`: Whether it can be used.

API: [AntListItem](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntListItem-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row and activate it. The entire row handles the action.
- **Screen readers.** Read the message title and its current status before and after activation.
- **Direction and type.** The title and status share a leading edge. Compare their positions in LTR and RTL at larger type.
