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

- `title`: The title.
- `subtitle`: A line under the title.
- `leading`: Something before the title, such as an icon or an avatar.
- `trailing`: Something after the title, such as a value, an arrow or a switch.
- `onTap`: Called when pressed; null for a row that can't be pressed.
- `selected`: Whether it is the selected row.
- `enabled`: Whether it can be used.

API: [PolariscopeListTile](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
