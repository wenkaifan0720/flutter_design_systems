# List row in Brutalism

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/brutal.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/brutal.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/brutal.md) for comparing several facts of each item.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Read a message

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
    child: BrutalListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's text.
- `subtitle`: A second line under title.
- `leading`: An icon at the start, 24 px.
- `trailing`: Places a widget at the trailing edge.
- `trailingText`: A value at the end, in the muted colour.
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `selected`: Whether the row is selected, filled with the foreground colour.
- `showChevron`: Controls the directional indicator at the end of the row.
- `isDestructiveAction`: Applies the destructive treatment to the row.
- `enabled`: Controls whether the row accepts input.
- `semanticLabel`: What a screen reader calls it when title is not the right name.
- `style`: Its style, over BrutalThemeData.listTileStyle.

API: [BrutalListTile](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
