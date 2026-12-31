# List row: `CarbonListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`CarbonCard`](card.md) for an item with more content and actions of its own.
- [`CarbonListGroup`](grouped-list.md) for rows that belong under one name.
- [`CarbonTable`](table.md) for comparing several facts of each item.

## How it is made

`CarbonListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: Something at the start, such as an icon or an avatar.
- `Widget? trailing`: Something at the end, such as a button.
- `String? value`: A short text at the end, such as "Daily"; below the title when there is little room.
- `VoidCallback? onTap`: Called when pressed; null for a row that isn't a button.
- `bool selected = false`: Whether it is the selected row.
- `bool enabled = true`: Whether it is enabled.
- `bool? showChevron`: Whether there is an arrow at the end; null shows one when it has `onTap` and no `trailing`.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    child: CarbonListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
