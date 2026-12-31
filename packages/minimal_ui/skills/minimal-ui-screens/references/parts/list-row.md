# List row: `MinimalListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`MinimalCard`](card.md) for an item with more content and actions of its own.
- [`MinimalListSection`](grouped-list.md) for rows that belong under one name.
- [`MinimalTable`](table.md) for comparing several facts of each item.

## How it is made

`MinimalListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A second line.
- `Widget? below`: Widgets below the title and `subtitle`, such as an id and tags.
- `Widget? icon`: An icon at the start.
- `Color? iconColor`: The icon's colour; null uses the style's `iconColor`, or grey.
- `Widget? leading`: Something at the start in place of `icon`, such as a `MinimalIconTile` or a `MinimalAvatar`.
- `double? leadingWidth`: The least width of `icon` or `leading`.
- `Widget? trailing`: Something before `meta`, such as a tag, a switch or a menu button.
- `Widget? meta`: A value at the end in grey Geist Mono, such as `12d` or `09:30`.
- `double? metaWidth`: The width of `meta`, so that what stands before it lines up from row to row; null uses its own.
- `String? metaLabel`: What a screen reader reads for `meta`, such as `12-day streak` for `12d`.
- `VoidCallback? onTap`: Called when pressed; null for a row that can't be pressed.
- `bool chevron = false`: Whether it has an arrow at the end, for a row that opens a page.
- `bool destructive = false`: Whether it does something destructive: the title and the icon are red.
- `bool? selected`: Whether it is the selected row; null when rows can't be selected.
- `bool muted = false`: Whether the title is grey, for something that is done or archived.
- `bool dense = false`: Whether it is lower than usual, for a long list.
- `bool enabled = true`: Whether it can be used.
- `EdgeInsetsGeometry? padding`: The side padding; null uses the style's, or that of the list or the card it is in.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `icon == null || leading == null`.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalListTile(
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
import 'package:minimal_ui/minimal_ui.dart';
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
                    builder: (context, row) => MinimalListTile(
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
