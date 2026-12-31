# List row: `RetroDesktopListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`RetroDesktopCard`](card.md) for an item with more content and actions of its own.
- [`RetroDesktopListSection`](grouped-list.md) for rows that belong under one name.
- [`RetroDesktopTable`](table.md) for comparing several facts of each item.

## How it is made

`RetroDesktopListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: The text below the title.
- `String? semanticLabel`: The name for a screen reader; null reads `title` and `subtitle`.
- `Widget? note`: A smaller text below that.
- `Widget? leading`: What is before the title, such as an icon or a small picture.
- `Widget? trailing`: What is at the end, such as a number or a `RetroDesktopFlag`.
- `Widget? figure`: A large number at the end.
- `Widget? action`: A button at the end.
- `VoidCallback? onPressed`: Called when the row is pressed; null makes it a row to read.
- `bool isFirst = false`: Whether it has no line above it.
- `bool selected = false`: Whether it is selected.
- `bool enabled = true`: Whether it can be pressed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopListTile(
        title: Text('Route change'),
        semanticLabel: read ? 'Route change, read' : 'Route change, unread',
        subtitle: Text(read ? 'Read' : 'Unread'),
        onPressed: () => setState(() => read = !read),
      ),
    ),
  );
}
```
