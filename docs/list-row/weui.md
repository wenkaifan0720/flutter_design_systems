# List row in WeUI

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/weui.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/weui.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/weui.md) for comparing several facts of each item.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Read a message

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: WeListGroup(
      children: [
        WeListTile(
          title: const Text('Route change'),
          subtitle: Text(read ? 'Read' : 'Unread'),
          onTap: () => setState(() => read = !read),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The title.
- `subtitle`: A second line below the title.
- `leading`: What is before the title, such as an icon or a picture.
- `trailing`: What is after the title.
- `onTap`: Called when the row is pressed; null for one that can't be.
- `selected`: Whether it is selected.
- `enabled`: Whether it can be used.
- `onLongPress`: Called on a long press.
- `semanticLabel`: What a screen reader reads instead of the text.
- `showChevron`: Whether it has an arrow at its end, for a row that opens a page.

API: [WeListTile](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
