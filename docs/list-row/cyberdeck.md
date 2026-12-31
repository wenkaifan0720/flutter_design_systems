# List row in Cyberpunk

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cyberdeck.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/cyberdeck.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/cyberdeck.md) for comparing several facts of each item.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read a message

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    child: CyberdeckListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The first line.
- `subtitle`: The second line.
- `index`: A short number before the title, such as `01`.
- `leading`: What is at the start, such as an icon.
- `trailing`: What is at the end, such as a number or a tag.
- `onTap`: Called when the row is pressed; null for a row that can't be.
- `selected`: Whether it is chosen.
- `showRule`: Whether there is a line below it.
- `style`: Its style, over `CyberdeckThemeData.listTileStyle`.

API: [CyberdeckListTile](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
