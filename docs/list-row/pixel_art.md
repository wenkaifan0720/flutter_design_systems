# List row in Pixel

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/pixel_art.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/pixel_art.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/pixel_art.md) for comparing several facts of each item.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read a message

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: PixelListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The title.
- `subtitle`: A second line.
- `leading`: Something before the title, such as an icon or an avatar.
- `trailing`: Something at the end, such as an icon, a text or a switch.
- `onTap`: Called when pressed; null for a row that can't be pressed.
- `selected`: Whether it is the selected row.
- `enabled`: Whether it can be used.
- `style`: Its style, over `PixelThemeData.listTileStyle`.

API: [PixelListTile](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
