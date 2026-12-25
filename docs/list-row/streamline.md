# List row in Streamline

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/streamline.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/streamline.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/streamline.md) for comparing several facts of each item.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read a message

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: StreamlineListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's first line.
- `subtitle`: A second line, softer.
- `leading`: A glyph or avatar before the words.
- `trailing`: A value, glyph or control at the end.
- `onTap`: Makes the row a target; null: a plain row.
- `selected`: Whether the row is the chosen one.
- `enabled`: Whether the row takes a touch.

API: [StreamlineListTile](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row and activate it. The entire row handles the action.
- **Screen readers.** Read the message title and its current status before and after activation.
- **Direction and type.** The title and status share a leading edge. Compare their positions in LTR and RTL at larger type.
