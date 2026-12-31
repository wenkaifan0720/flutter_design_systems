# List row: `GlossListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`GlossCard`](card.md) for an item with more content and actions of its own.
- [`GlossWell`](grouped-list.md) for rows that belong under one name.
- [`GlossTable`](table.md) for comparing several facts of each item.

## How it is made

`GlossListTile(…)`

- `required Widget title`: The row's name.
- `Widget? subtitle`: A second line.
- `Widget? leading`: An icon or a `GlossAvatar` at the start.
- `Widget? trailing`: Something at the end: a switch, a button or a `GlossTag`.
- `Widget? value`: A value at the row's end.
- `VoidCallback? onTap`: Called when pressed; null for a row that opens nothing.
- `bool selected = false`: Whether the row is the one shown beside its list.
- `bool? showChevron`: Whether an arrow shows at the end.
- `bool isDestructiveAction = false`: Whether the row destroys something, which makes its text red.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: What a screen reader reads in place of the row's text.
- `double leadingSize = 24`: The size of `leading`, 24 by default; larger for a picture.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
