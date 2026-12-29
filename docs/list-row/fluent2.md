# List row in Fluent

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/fluent2.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/fluent2.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/fluent2.md) for comparing several facts of each item.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read a message

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    child: Fluent2ListItem(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The item's main text.
- `subtitle`: The line under the title.
- `leading`: Places a widget before the main label.
- `icon`: An icon at the start where there is no leading part.
- `value`: A value at the end, before trailing (Monthly, 12 MB).
- `trailing`: Places a widget at the trailing edge.
- `chevron`: The chevron of a row that opens a page.
- `onTap`: What a press on the row does.
- `onLongPress`: What a long press does (the row's menu on a phone).
- `selected`: Marks the row the page is about (the open thread).
- `checked`: Sets the row’s checked state.
- `onChanged`: Asked for the other state when a selection row is pressed.
- `enabled`: False draws the row disabled and inert.
- `semanticLabel`: Names the component for a screen reader.
- `style`: Overrides the component’s themed appearance for this instance.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [Fluent2ListItem](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2ListItem-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
