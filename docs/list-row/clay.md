# List row in Claymorphism

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/clay.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/clay.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/clay.md) for comparing several facts of each item.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Read a message

```dart
import 'package:clay_ui/clay_ui.dart';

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
    child: ClayListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's text.
- `subtitle`: A second line under the title.
- `leading`: An icon or a badge before them.
- `trailing`: A control at the row's end (a switch, a checkbox).
- `trailingText`: A value at the row's end.
- `onTap`: Called when the row is pressed; null: the row is not a control.
- `selected`: Whether the row is the one shown beside the list (a list beside its detail).
- `showChevron`: Whether a chevron shows at the end; by default when onTap is set and no trailing control is.
- `isDestructiveAction`: Whether the row destroys something: its text in the error colour.
- `enabled`: Whether the row is on.
- `semanticLabel`: What a screen reader says for the row, when not its text.
- `style`: This row's own style, over ClayThemeData.listTileStyle.

API: [ClayListTile](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
