# List row

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for comparing several facts of each item.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cupertino.md).

## Read a message

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's text.
- `subtitle`: A supporting line under the title.
- `leading`: An icon at the start, 20 px.
- `trailing`: A control at the end (a switch, a checkbox).
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `selected`: Whether the row is latched down as the current choice.
- `showChevron`: Controls the directional indicator at the end of the row.
- `isDestructiveAction`: Applies the destructive treatment to the row.
- `enabled`: Whether it can be pressed.
- `semanticLabel`: The row's name for a screen reader, in place of its text.
- `style`: Its style, over ApplianceThemeData.listTileStyle.

API: [ApplianceListTile](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row and activate it. The entire row handles the action.
- **Screen readers.** Read the message title and its current status before and after activation.
- **Direction and type.** The title and status share a leading edge. Compare their positions in LTR and RTL at larger type.
