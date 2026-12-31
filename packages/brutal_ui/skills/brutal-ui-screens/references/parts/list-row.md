# List row: `BrutalListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`BrutalBlock`](card.md) for an item with more content and actions of its own.
- [`BrutalListGroup`](grouped-list.md) for rows that belong under one name.
- [`BrutalTable`](table.md) for comparing several facts of each item.

## How it is made

`BrutalListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A second line below the `title`.
- `Widget? leading`: An icon, an avatar or a small picture at the start, in a square of `leadingSize`.
- `double leadingSize = 24`: The size of the square for `leading`: 24 for an icon, 40 or more for a picture.
- `Widget? trailing`: A component at the end, such as a switch or a tag.
- `String? trailingText`: A text at the end, in the colour of secondary text.
- `VoidCallback? onTap`: Called on a tap; null for a row that can't be tapped.
- `bool selected = false`: Whether the row is selected.
- `bool? showChevron`: Whether there is an arrow at the end; null shows one with `onTap` and without `trailing`.
- `bool isDestructiveAction = false`: Whether the row destroys something.
- `bool enabled = true`: Whether the row is enabled.
- `String? semanticLabel`: The name for a screen reader; null uses the texts.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
    child: BrutalListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
