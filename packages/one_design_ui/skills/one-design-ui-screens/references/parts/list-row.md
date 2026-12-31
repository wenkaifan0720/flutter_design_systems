# List row: `OneListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`OneCard`](card.md) for an item with more content and actions of its own.
- [`OneListGroup`](grouped-list.md) for rows that belong under one name.
- [`OneTable`](table.md) for comparing several facts of each item.

## How it is made

`OneListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: The second line.
- `Widget? value`: What is chosen for this setting, in the accent colour, in place of `subtitle`.
- `Widget? leading`: What is before the title, such as an icon or a picture.
- `Widget? trailing`: What is at the end, such as a switch or a value.
- `VoidCallback? onTap`: Called when pressed; null: it can't be pressed.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool split = false`: Whether there is a short line before `trailing`, for a row that opens something while the control at its end is pressed by itself.
- `bool selected = false`: Whether it is the chosen one.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; null reads the text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
    child: OneListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

```dart
import 'package:one_design_ui/one_design_ui.dart';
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
                    builder: (context, row) => OneListTile(
                      title: Text(name),
                      selected: row.selected,
                      onTap: row.press,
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
```
