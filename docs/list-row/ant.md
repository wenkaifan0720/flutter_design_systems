# List row in Ant Design

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/ant.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/ant.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/ant.md) for comparing several facts of each item.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read a message

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: AntListItem(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: Its first line.
- `description`: Its second line, quiet.
- `leading`: What stands before the words: an icon, a picture, a check box.
- `extra`: What stands at its end: quiet words, a switch, buttons.
- `arrow`: Whether an arrow at its end says that it leads on; on a phone, a row that can be pressed has one when null.
- `onPressed`: Called on a press; null for a row that is not pressed.
- `onLongPress`: Called on a long press.
- `isSelected`: Whether it is the one that shows beside the list.
- `enabled`: Whether it can be used.

API: [AntListItem](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntListItem-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
