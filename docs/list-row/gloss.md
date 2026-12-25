# List row in Gloss

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/gloss.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/gloss.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/gloss.md) for comparing several facts of each item.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Read a message

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's name.
- `subtitle`: A second line.
- `leading`: An icon at the row's start.
- `trailing`: A control at the row's end (a switch, a stepper).
- `value`: Shows the row’s value at its trailing edge.
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `selected`: Indicates whether the item is selected.
- `showChevron`: Controls the directional indicator at the end of the row.
- `isDestructiveAction`: Applies the destructive treatment to the row.
- `enabled`: Whether the row takes presses.
- `semanticLabel`: What a screen reader says, when not the row's text.
- `style`: This row's own style, over GlossThemeData.listTileStyle.

API: [GlossListTile](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row and activate it. The entire row handles the action.
- **Screen readers.** Read the message title and its current status before and after activation.
- **Direction and type.** The title and status share a leading edge. Compare their positions in LTR and RTL at larger type.
