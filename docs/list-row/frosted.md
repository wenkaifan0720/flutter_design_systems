# List row in Frosted Glass

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/frosted.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/frosted.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/frosted.md) for comparing several facts of each item.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Read a message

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

void main() => runApp(
  const FrostedApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The main heading or row label.
- `meta`: Shows secondary information beside the title.
- `onPressed`: Runs when the reader activates the component.
- `selected`: Marks the row as selected.

API: [FrostedListTile](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row and activate it. The entire row handles the action.
- **Screen readers.** Read the message title and its current status before and after activation.
- **Direction and type.** The title and status share a leading edge. Compare their positions in LTR and RTL at larger type.
