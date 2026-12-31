# List row: `ExpressiveListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`ExpressiveCard`](card.md) for an item with more content and actions of its own.
- [`ExpressiveListSection`](grouped-list.md) for rows that belong under one name.
- [`ExpressiveTable`](table.md) for comparing several facts of each item.

## How it is made

`ExpressiveListTile(…)`

- `required Widget title`: The title.
- `Widget? overline`: A small text above the title.
- `Widget? subtitle`: A text below the title.
- `Widget? leading`: Something at the start, such as an icon or an avatar.
- `Widget? trailing`: Something at the end, such as a short text, an icon or a switch.
- `VoidCallback? onTap`: Called when pressed; null for a row that can't be pressed.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool enabled = true`: Whether it can be used.
- `bool dragged = false`: Whether it is being dragged.
- `bool? expanded`: Whether what it opens is shown; null when it opens nothing.
- `String? semanticLabel`: The name for a screen reader, in place of the text in the row.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveListTile.selectable(…)`: A row that is one choice of several, as a radio button. Also takes `required bool selected`. Needs `onTap`. Without `expanded`.

`ExpressiveListTile.toggleable(…)`: A row that is on or off, as a checkbox. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `onTap`, `expanded`.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    child: ExpressiveListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';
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
                    builder: (context, row) => ExpressiveListTile.selectable(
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
