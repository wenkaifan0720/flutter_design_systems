# List row in Art Deco

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/lacquer.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/lacquer.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/lacquer.md) for comparing several facts of each item.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Read a message

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
    child: LacquerListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: Its text.
- `subtitle`: A line under the title.
- `leading`: A part at its start (a cover, an icon).
- `trailing`: A part at its end (a menu button, a chevron).
- `value`: A value at its end, as its own text ("Fiction").
- `below`: A part under the text (a tag).
- `onTap`: What a press does; null, the row is not a button.
- `selected`: Whether it is the chosen row (a list beside its detail).
- `semanticLabel`: Its name to a screen reader, when not its text.
- `style`: Overrides, over `LacquerThemeData.listTileStyle`.

API: [LacquerListTile](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
