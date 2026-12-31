# List row in Neumorphism

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/neumorphism.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/neumorphism.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/neumorphism.md) for comparing several facts of each item.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Read a message

Neumorphism takes the pressed row’s title as its accessible name. This example keeps the read status in the title so it is also spoken.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
    child: NeumorphicListTile(
      title: Text(read ? 'Route change, read' : 'Route change, unread'),
      subtitle: Text('Service notice'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `focusNode`: The focus node of a row that can be pressed; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `title`: The title, usually a `Text`.
- `subtitle`: A second line below the title.
- `note`: A third line below the title.
- `leading`: An icon or a small picture at the start.
- `trailing`: A short text or a `NeumorphicStatus` at the end of the line.
- `action`: A button or another control at the end, such as a `NeumorphicIconButton`.
- `onPressed`: Called when the row is pressed; null makes it a row to read.
- `selected`: Whether it is the selected row, such as the one whose details are beside the list.
- `isFirst`: Whether it has no line above it.
- `dense`: Whether its text is smaller, for a list in a sidebar or in a small card.
- `top`: Whether `leading` and `action` are at the top of the row.

API: [NeumorphicListTile](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
