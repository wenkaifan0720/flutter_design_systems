# List row: `FrostedListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`FrostedCard`](card.md) for an item with more content and actions of its own.
- [`FrostedListSection`](grouped-list.md) for rows that belong under one name.
- [`FrostedTable`](table.md) for comparing several facts of each item.

## How it is made

`FrostedListTile(…)`

- `required Widget title`: The main heading or row label.
- `Widget? leading`: What stands before the text (a mark, an avatar).
- `Widget? meta`: Shows secondary information beside the title.
- `Widget? trailing`: What stands at the row's end (a value, a chevron).
- `Widget? mid`: A column between the text and the end (the desktop's account).
- `Widget? action`: A control after the row's end (a row's menu button): it stands on the chosen row's plate, but is its own target and its own node, apart from the row's press and the text reads with it.
- `VoidCallback? onPressed`: Runs when the reader activates the component.
- `bool opensInPlace = false`: Whether `onPressed` opens something on this page (a dialog, a sheet, a viewer) rather than going somewhere: a screen reader then hears the row as a button, not a link.
- `bool enabled = true`: Whether the row answers: false paints it disabled, at the same size.
- `bool selected = false`: Marks the row as selected.
- `int titleLines = 2`: How many lines the title may take before it ellipsizes.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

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
