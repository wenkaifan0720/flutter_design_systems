# List row in Appliance

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/appliance.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/appliance.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/appliance.md) for comparing several facts of each item.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Read a message

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's text.
- `subtitle`: A supporting line under the title.
- `leading`: An icon at the start, 20 px.
- `trailing`: A control at the end (a switch, a checkbox).
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `selected`: Whether the row is latched down as the current choice.
- `showChevron`: Controls the directional indicator at the end of the row.
- `isDestructiveAction`: Applies the destructive treatment to the row.
- `enabled`: Whether it can be pressed.
- `semanticLabel`: The row's name for a screen reader, in place of its text.
- `style`: Its style, over ApplianceThemeData.listTileStyle.

API: [ApplianceListTile](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
