# List row: `KeycapListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`KeycapCard`](card.md) for an item with more content and actions of its own.
- [`KeycapListGroup`](grouped-list.md) for rows that belong under one name.
- [`KeycapTable`](table.md) for comparing several facts of each item.

## How it is made

`KeycapListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: An icon or a small picture at the start.
- `Widget? trailing`: A widget at the end, such as a switch or a checkbox.
- `Widget? trailingText`: A value as text at the end.
- `Widget? value`: The chosen value, such as "Daily", on a small button at the end.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that isn't a button.
- `bool selected = false`: Whether it is the selected row, such as the one whose details are beside the list.
- `bool? showChevron`: Whether an arrow at the end shows that the row opens something; null shows it when there is an `onTap`.
- `bool isDestructiveAction = false`: Whether the row destroys something.
- `bool enabled = true`: Whether it can be used.
- `int? maxTitleLines`: The largest number of lines of the `title`; null is one, or two in a large text size.
- `int maxSubtitleLines = 1`: The largest number of lines of the `subtitle`.
- `String? semanticLabel`: The name for a screen reader; null reads the texts of the row.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: KeycapListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
