# List row in Keycap

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/keycap.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/keycap.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/keycap.md) for comparing several facts of each item.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Read a message

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: KeycapListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's text.
- `subtitle`: A supporting line.
- `leading`: An icon at its start.
- `trailing`: A control at its end (a switch, a checkbox).
- `trailingText`: A value at its end, printed on the row (a time, a count, a status such as "Just now"): read, not pressed.
- `onTap`: Called when the row is pressed; null for a row that is only read.
- `selected`: Whether the row is the chosen one (the note open beside the list).
- `showChevron`: Whether a chevron says the row opens something; by onTap when null.
- `isDestructiveAction`: Whether pressing it destroys something.
- `enabled`: Whether the row is on.
- `semanticLabel`: What a screen reader says for the row, when its text is not enough.
- `style`: Overrides, over KeycapThemeData.listTileStyle.

API: [KeycapListTile](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
