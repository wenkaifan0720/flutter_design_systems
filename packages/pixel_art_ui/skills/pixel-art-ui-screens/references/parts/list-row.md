# List row: `PixelListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`PixelCard`](card.md) for an item with more content and actions of its own.
- [`PixelListGroup`](grouped-list.md) for rows that belong under one name.
- [`PixelTable`](table.md) for comparing several facts of each item.

## How it is made

`PixelListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A second line.
- `Widget? leading`: Something before the title, such as an icon or an avatar.
- `Widget? trailing`: Something at the end, such as an icon, a text or a switch.
- `VoidCallback? onTap`: Called when pressed; null for a row that can't be pressed.
- `bool selected = false`: Whether it is the selected row.
- `bool enabled = true`: Whether it can be used.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: PixelListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
