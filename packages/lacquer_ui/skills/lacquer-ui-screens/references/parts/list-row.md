# List row: `LacquerListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`LacquerCard`](card.md) for an item with more content and actions of its own.
- [`LacquerListGroup`](grouped-list.md) for rows that belong under one name.
- [`LacquerTable`](table.md) for comparing several facts of each item.

## How it is made

`LacquerListTile(…)`

- `required Widget title`: The label.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: Something before the title, such as an icon or an avatar.
- `Widget? trailing`: Something at the end, such as a menu button.
- `Widget? value`: A text at the end, such as the current value of a setting.
- `Widget? below`: A widget below the title and the subtitle, such as a tag.
- `VoidCallback? onTap`: Called when pressed; null for a row that can't be pressed.
- `bool selected = false`: Whether it is selected.
- `String? semanticLabel`: What a screen reader reads in place of the text.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
    child: LacquerListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
