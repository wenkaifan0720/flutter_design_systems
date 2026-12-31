# List row: `FrostedListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`FrostedCard`](card.md) for an item with more content and actions of its own.
- [`FrostedListSection`](grouped-list.md) for rows that belong under one name.
- [`FrostedTable`](table.md) for comparing several facts of each item.

## How it is made

`FrostedListTile(…)`

- `required Widget title`: The title.
- `Widget? leading`: What is before the title, such as an avatar.
- `Widget? meta`: The text below the title.
- `Widget? trailing`: What is at the end, such as a value.
- `Widget? mid`: A column between the title and the end, as on a desktop.
- `Widget? action`: A control after the end of the row, such as a menu button, which is pressed and read by a screen reader on its own.
- `VoidCallback? onPressed`: Called when it is pressed; null for no action.
- `bool opensInPlace = false`: Whether `onPressed` opens something on the same page, as a dialog.
- `bool enabled = true`: Whether it can be used.
- `bool selected = false`: Whether it is the current row.
- `int titleLines = 2`: How many lines the title can have, before it is cut off.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    child: FrostedListTile(
      title: Text('Route change'),
      meta: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
```

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

```dart
import 'package:frosted_ui/frosted_ui.dart';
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
                    builder: (context, row) => FrostedListTile(
                      title: Text(name),
                      selected: row.selected,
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
```
