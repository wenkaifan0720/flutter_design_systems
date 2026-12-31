# List row: `StreamlineListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`StreamlineCard`](card.md) for an item with more content and actions of its own.
- [`StreamlineListGroup`](grouped-list.md) for rows that belong under one name.
- [`StreamlineTable`](table.md) for comparing several facts of each item.

## How it is made

`StreamlineListTile(…)`

- `required Widget title`: The main text of the row.
- `Widget? subtitle`: A line under the title.
- `Widget? leading`: A widget before the text, as a `StreamlineSocket`.
- `Widget? trailing`: A widget after the text, as a value or a switch.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that can't be.
- `bool selected = false`: Whether the row is the chosen one.
- `bool enabled = true`: Whether it can be used.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: StreamlineListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
