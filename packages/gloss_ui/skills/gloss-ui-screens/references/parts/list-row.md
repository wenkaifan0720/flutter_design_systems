# List row: `GlossListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`GlossCard`](card.md) for an item with more content and actions of its own.
- [`GlossWell`](grouped-list.md) for rows that belong under one name.
- [`GlossTable`](table.md) for comparing several facts of each item.

## How it is made

`GlossListTile(…)`

- `required Widget title`: The row's name.
- `Widget? subtitle`: A second line.
- `Widget? leading`: An icon or a `GlossAvatar` at the start.
- `Widget? trailing`: Something at the end: a switch, a button or a `GlossTag`.
- `Widget? value`: A value at the row's end.
- `VoidCallback? onTap`: Called when pressed; null for a row that opens nothing.
- `bool selected = false`: Whether the row is the one shown beside its list.
- `bool? showChevron`: Whether an arrow shows at the end.
- `bool isDestructiveAction = false`: Whether the row destroys something, which makes its text red.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: What a screen reader reads in place of the row's text.
- `double leadingSize = 24`: The size of `leading`, 24 by default; larger for a picture.
- `FocusNode? focusNode`: The focus node; null creates one.

Has to be true: `leadingSize > 0`.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossListTile(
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
import 'package:gloss_ui/gloss_ui.dart';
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
                    builder: (context, row) => GlossListTile(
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
