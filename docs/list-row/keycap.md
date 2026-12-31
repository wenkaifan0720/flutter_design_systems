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

- `title`: The title, usually a `Text`.
- `subtitle`: A second line below the title.
- `leading`: An icon or a small picture at the start.
- `trailing`: A widget at the end, such as a switch or a checkbox.
- `trailingText`: A value as text at the end.
- `onTap`: Called when the row is pressed; null for a row that isn't a button.
- `selected`: Whether it is the selected row, such as the one whose details are beside the list.
- `showChevron`: Whether an arrow at the end shows that the row opens something; null shows it when there is an `onTap`.
- `isDestructiveAction`: Whether the row destroys something.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; null reads the texts of the row.
- `style`: The style; it overrides `KeycapThemeData.listTileStyle`.

API: [KeycapListTile](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
