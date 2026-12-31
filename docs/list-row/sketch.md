# List row in Sketch

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/sketch.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/sketch.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/sketch.md) for comparing several facts of each item.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Read a message

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
    child: SketchListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The title, usually a `Text`.
- `subtitle`: A second line below the title.
- `leading`: An icon or a small picture at the start.
- `trailing`: A widget at the end.
- `value`: A short text at the end, such as "Daily".
- `onTap`: Called when the row is pressed; null for a row that isn't a button.
- `selected`: Whether it is the selected row, such as the one whose details are beside the list.
- `enabled`: Whether it can be used.
- `showChevron`: Whether an arrow at the end shows that the row opens something.
- `style`: The style; it overrides `SketchThemeData.listTileStyle`.

API: [SketchListTile](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
