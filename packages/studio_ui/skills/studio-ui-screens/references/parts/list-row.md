# List row: `StudioListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`StudioPanel`](card.md) for an item with more content and actions of its own.
- [`StudioListGroup`](grouped-list.md) for rows that belong under one name.
- [`StudioTable`](table.md) for comparing several facts of each item.

## How it is made

`StudioListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A text below the title.
- `Widget? leading`: An icon or a picture at the start.
- `Widget? trailing`: A widget at the end, up to two thirds of the row wide.
- `Widget? trailingText`: A value at the end, in a lighter colour.
- `VoidCallback? onTap`: Called when the row is pressed.
- `bool selected = false`: Whether it is the selected row, as the one whose details show beside the list.
- `bool? showChevron`: Whether an arrow at the end shows that the row opens something.
- `bool isDestructiveAction = false`: Whether a press destroys something; the title is then in the danger colour.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; null uses the title.
- `FocusNode? focusNode`: The focus node; null creates one.

`StudioListTile.toggle(…)`: A row with a switch, on when `value` is true. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `trailing`, `trailingText`, `onTap`, `selected`, `showChevron`, `isDestructiveAction`.

`StudioListTile.check(…)`: A row with a checkbox at its end, checked when `value` is true. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `trailing`, `trailingText`, `onTap`, `selected`, `showChevron`, `isDestructiveAction`.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:studio_ui/studio_ui.dart';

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
    child: StudioListTile(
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
import 'package:studio_ui/studio_ui.dart';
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
                    builder: (context, row) => StudioListTile(
                      title: Text(name),
                      selected: row.selected,
                      onTap: row.press,
                      focusNode: row.focusNode,
                      showChevron: false,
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
