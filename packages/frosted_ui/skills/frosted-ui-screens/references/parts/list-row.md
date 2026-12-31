# List row: `FrostedListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`FrostedCard`](card.md) for an item with more content and actions of its own.
- [`FrostedListSection`](grouped-list.md) for rows that belong under one name.
- [`FrostedTable`](table.md) for comparing several facts of each item.

## How it is made

`FrostedListTile(…)`

- `required Widget title`: The title.
- `Widget? leading`: What is before the title, such as an avatar.
- `Widget? meta`: The text below the title.
- `Widget? trailing`: What is at the end, such as a value.
- `Widget? mid`: A column between the title and the end, as on a desktop.
- `Widget? action`: A control after the end of the row, such as a menu button, which is pressed and read by a screen reader on its own.
- `VoidCallback? onPressed`: Called when it is pressed; null for no action.
- `bool opensInPlace = false`: Whether `onPressed` opens something on the same page, as a dialog.
- `bool enabled = true`: Whether it can be used.
- `bool selected = false`: Whether it is the current row.
- `int titleLines = 2`: How many lines the title can have, before it is cut off.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    child: FrostedListTile(
      title: Text('Route change'),
      meta: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
```
