# List row

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for comparing several facts of each item.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cupertino.md).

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

## Read beside the list

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core/ui_core.dart';

class ReadBeside extends StatefulWidget {
  const ReadBeside({super.key});
  @override
  State<ReadBeside> createState() => _ReadBesideState();
}

class _ReadBesideState extends State<ReadBeside> {
  static const messages = {
    'Ada': 'The route has changed.',
    'Ben': 'Lunch at one?',
    'Mia': 'The photos are ready.',
  };
  String sender = 'Ada';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: RawListSelection<String>(
            values: [...messages.keys],
            selected: {sender},
            onChanged: (chosen) => setState(() => sender = chosen.single),
            labelOf: (name) => name,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final name in messages.keys)
                  RawListSelectionItem<String>(
                    value: name,
                    builder: (context, row) => AntListItem(
                      title: Text(name),
                      isSelected: row.selected,
                      onPressed: row.press,
                      focusNode: row.focusNode,
                      arrow: false,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(child: Text(messages[sender]!)),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadBeside()),
  ),
);
```

## Parameters

- `title`: The title.
- `description`: A second line below the title.
- `leading`: What is before the text, such as an icon, a picture or a checkbox.
- `extra`: What is at the end, such as a short text, a switch or a button.
- `arrow`: Whether it has an arrow at the end, for a row that opens a page.
- `onPressed`: Called when pressed; null for a row that only shows something.
- `onLongPress`: Called on a long press.
- `isSelected`: Whether it is the item shown beside the list.
- `enabled`: Whether it can be used.
- `focusNode`: The focus node of a row that can be pressed; null creates one.

API: [AntListItem](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntListItem-class.html)

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
