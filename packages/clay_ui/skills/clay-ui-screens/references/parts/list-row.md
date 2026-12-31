# List row: `ClayListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`ClayCard`](card.md) for an item with more content and actions of its own.
- [`ClayGroup`](grouped-list.md) for rows that belong under one name.
- [`ClayTable`](table.md) for comparing several facts of each item.

## How it is made

`ClayListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: An icon, an avatar or a small picture at the start.
- `double leadingSize = 36`: The width of `leading`: 36 by default, or more for a picture.
- `Widget? trailing`: A widget at the end, such as a switch or a button.
- `String? trailingText`: A value as text at the end.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that isn't a button.
- `bool selected = false`: Whether it is the selected row, such as the one whose details are beside the list.
- `bool? checked`: Whether the row is a checkbox that is checked; null for an ordinary row.
- `bool? toggled`: Whether the row is a switch that is on; null for an ordinary row.
- `bool? showChevron`: Whether an arrow at the end shows that the row opens something.
- `bool isDestructiveAction = false`: Whether the row destroys something.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; null reads the texts of the row.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:clay_ui/clay_ui.dart';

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
    child: ClayListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
