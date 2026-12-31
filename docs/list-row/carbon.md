# List row in IBM Carbon

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/carbon.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/carbon.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/carbon.md) for comparing several facts of each item.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read a message

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    child: CarbonListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The title, usually a `Text`.
- `subtitle`: A second line below the title.
- `leading`: Something at the start, such as an icon or an avatar.
- `trailing`: Something at the end, such as a button.
- `value`: A short text at the end, such as "Daily"; below the title when there is little room.
- `onTap`: Called when pressed; null for a row that isn't a button.
- `selected`: Whether it is the selected row.
- `enabled`: Whether it is enabled.
- `showChevron`: Whether there is an arrow at the end; null shows one when it has `onTap` and no `trailing`.
- `style`: Its style, over `CarbonThemeData.listTileStyle`.

API: [CarbonListTile](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
