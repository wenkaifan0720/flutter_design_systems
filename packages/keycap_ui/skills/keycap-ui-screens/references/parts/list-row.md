# List row: `KeycapListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`KeycapCard`](card.md) for an item with more content and actions of its own.
- [`KeycapListGroup`](grouped-list.md) for rows that belong under one name.
- [`KeycapTable`](table.md) for comparing several facts of each item.

## How it is made

`KeycapListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: An icon or a small picture at the start.
- `Widget? trailing`: A widget at the end, such as a switch or a checkbox.
- `Widget? trailingText`: A value as text at the end.
- `Widget? value`: The chosen value, such as "Daily", on a small button at the end.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that isn't a button.
- `bool selected = false`: Whether it is the selected row, such as the one whose details are beside the list.
- `bool? showChevron`: Whether an arrow at the end shows that the row opens something; null shows it when there is an `onTap`.
- `bool isDestructiveAction = false`: Whether the row destroys something.
- `bool enabled = true`: Whether it can be used.
- `int? maxTitleLines`: The largest number of lines of the `title`; null is one, or two in a large text size.
- `int maxSubtitleLines = 1`: The largest number of lines of the `subtitle`.
- `String? semanticLabel`: The name for a screen reader; null reads the texts of the row.
- `FocusNode? focusNode`: The focus node; null creates one.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: KeycapListTile(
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
import 'package:keycap_ui/keycap_ui.dart';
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
                    builder: (context, row) => KeycapListTile(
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
