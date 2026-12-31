# List row: `NothingListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`NothingCard`](card.md) for an item with more content and actions of its own.
- [`NothingListGroup`](grouped-list.md) for rows that belong under one name.
- [`NothingTable`](table.md) for comparing several facts of each item.

## How it is made

`NothingListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: The second line.
- `Widget? leading`: What is before the title, such as an icon or a picture.
- `Widget? trailing`: What is at the end, such as a switch or a value.
- `VoidCallback? onTap`: Called when pressed; null: it can't be pressed.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool selected = false`: Whether it is the chosen one.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; null reads the text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`NothingListTile.toggle(…)`: A row with a switch. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`, `bool isMain = false`. Without `trailing`, `onLongPress`, `selected`, `enabled`.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: NothingListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
