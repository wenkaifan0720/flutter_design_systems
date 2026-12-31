# List row: `ComicListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`ComicCard`](card.md) for an item with more content and actions of its own.
- [`ComicListSection`](grouped-list.md) for rows that belong under one name.
- [`ComicTable`](table.md) for comparing several facts of each item.

## How it is made

`ComicListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A second line.
- `Widget? note`: A quieter text below the subtitle.
- `Widget? leading`: Something before the title, such as an icon or an avatar.
- `Widget? trailing`: Something at the end, such as a number, a `ComicTag` or a small control.
- `Widget? action`: A button at the end, such as a `ComicButton` with one or two words.
- `VoidCallback? onTap`: Called when pressed; null for a row that opens nothing.
- `bool? isFirst`: Whether it is the first of a list and has no line above it.
- `String? semanticLabel`: The name for a screen reader, in place of the title, the subtitle and the text at the end.
- `bool selected = false`: Whether the row is the one shown beside its list.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: ComicListTile(
      title: Text('Route change'),
      semanticLabel: read ? 'Route change, read' : 'Route change, unread',
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
