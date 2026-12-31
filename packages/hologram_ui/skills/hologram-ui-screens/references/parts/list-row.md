# List row: `HologramListRow`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`HologramCard`](card.md) for an item with more content and actions of its own.
- [`HologramListGroup`](grouped-list.md) for rows that belong under one name.
- [`HologramTable`](table.md) for comparing several facts of each item.

## How it is made

`HologramListRow(…)`

- `required Widget title`: The first line.
- `Widget? subtitle`: The second line.
- `Widget? leading`: An icon or a picture at the start.
- `Widget? trailing`: A value or a control at the end.
- `VoidCallback? onTap`: Called on a tap; null for a row that can't be tapped.
- `bool selected = false`: Whether it is the selected row.
- `bool enabled = true`: Whether it can be tapped.
- `EdgeInsetsGeometry? padding`: The space round the content; null uses 12 at the sides and 10 above and below.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    child: HologramListRow(
      leading: Icon(read ? LucideIcons.mailOpen : LucideIcons.mail),
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
