# List row: `SketchListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`SketchCard`](card.md) for an item with more content and actions of its own.
- [`SketchListGroup`](grouped-list.md) for rows that belong under one name.
- [`SketchTable`](table.md) for comparing several facts of each item.

## How it is made

`SketchListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: An icon or a small picture at the start.
- `Widget? trailing`: A widget at the end.
- `String? value`: A short text at the end, such as "Daily".
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that isn't a button.
- `bool selected = false`: Whether it is the selected row, such as the one whose details are beside the list.
- `bool enabled = true`: Whether it can be used.
- `bool? showChevron`: Whether an arrow at the end shows that the row opens something.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
    child: SketchListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
