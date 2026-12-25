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

- `title`: The row's text.
- `subtitle`: A supporting line.
- `leading`: A glyph at its start.
- `trailing`: A control or a value at its end (a switch, a count, a time).
- `onTap`: Called when the row is pressed; null for a row that is only read.
- `selected`: Whether the row is the chosen one (the note open beside the list).
- `enabled`: Whether the row is on.
- `style`: Overrides, over PixelThemeData.listTileStyle.

API: [PixelListTile](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row and activate it. The entire row handles the action.
- **Screen readers.** Read the message title and its current status before and after activation.
- **Direction and type.** The title and status share a leading edge. Compare their positions in LTR and RTL at larger type.
