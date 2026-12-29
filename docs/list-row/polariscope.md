# List row in Polariscope

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/polariscope.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/polariscope.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/polariscope.md) for comparing several facts of each item.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Read a message

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
    child: PolariscopeListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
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

API: [PolariscopeListTile](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
