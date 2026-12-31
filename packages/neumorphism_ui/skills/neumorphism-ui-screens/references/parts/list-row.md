# List row: `NeumorphicListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`NeumorphicCard`](card.md) for an item with more content and actions of its own.
- [`NeumorphicListSection`](grouped-list.md) for rows that belong under one name.
- [`NeumorphicTable`](table.md) for comparing several facts of each item.

## How it is made

`NeumorphicListTile(…)`

- `FocusNode? focusNode`: The focus node of a row that can be pressed; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required Widget title`: The title, usually a `Text`.
- `Widget? subtitle`: A second line below the title.
- `Widget? note`: A third line below the title.
- `String? semanticLabel`: The name for a screen reader; null reads the texts of the row.
- `Widget? leading`: An icon or a small picture at the start.
- `Widget? trailing`: A short text or a `NeumorphicStatus` at the end of the line.
- `Widget? action`: A button or another control at the end, such as a `NeumorphicIconButton`.
- `VoidCallback? onPressed`: Called when the row is pressed; null makes it a row to read.
- `bool selected = false`: Whether it is the selected row, such as the one whose details are beside the list.
- `bool isFirst = false`: Whether it has no line above it.
- `bool dense = false`: Whether its text is smaller, for a list in a sidebar or in a small card.
- `bool top = false`: Whether `leading` and `action` are at the top of the row.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
    child: NeumorphicListTile(
      title: Text(read ? 'Route change, read' : 'Route change, unread'),
      subtitle: Text('Service notice'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
```
