# List row in Mac OS 9

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/mac_os_9.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/mac_os_9.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/mac_os_9.md) for comparing several facts of each item.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Read a message

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9ListTile(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: ReadMessage()),
  ),
);
```

## Read beside the list

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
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
                    builder: (context, row) => MacOs9ListTile(
                      title: Text(name),
                      isSelected: row.selected,
                      onPressed: row.press,
                      focusNode: row.focusNode,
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
  const MacOs9App(
    home: Center(child: ReadBeside()),
  ),
);
```

## Parameters

- `title`: The title.
- `description`: A second line below the title.
- `leading`: Something before the title, such as an icon or a picture of a person.
- `trailing`: Something at the end, such as a text or a button.
- `onPressed`: Called when pressed; null for a row that only shows something.
- `onLongPress`: Called on a long press.
- `isSelected`: Whether it is selected.
- `onSelectedChanged`: Called with the new value of the checkbox; null shows no checkbox.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; the texts when null.

API: [MacOs9ListTile](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9ListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
