# List row in Studio

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/studio.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/studio.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/studio.md) for comparing several facts of each item.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Read a message

```dart
import 'package:studio_ui/studio_ui.dart';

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
    child: StudioListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The title.
- `subtitle`: A text below the title.
- `leading`: An icon or a picture at the start.
- `trailing`: A widget at the end, up to two thirds of the row wide.
- `trailingText`: A value at the end, in a lighter colour.
- `onTap`: Called when the row is pressed.
- `selected`: Whether it is the selected row, as the one whose details show beside the list.
- `showChevron`: Whether an arrow at the end shows that the row opens something.
- `isDestructiveAction`: Whether a press destroys something; the title is then in the danger colour.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; null uses the title.
- `style`: Its style, over `StudioComponentThemes.listTile`.
- `value`: Whether the switch is on or the checkbox checked.
- `onChanged`: Called with the new value; null disables the switch or the checkbox.

API: [StudioListTile](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
