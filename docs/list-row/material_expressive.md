# List row in Material 3 Expressive

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/material_expressive.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/material_expressive.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/material_expressive.md) for comparing several facts of each item.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read a message

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    child: ExpressiveListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: Supplies the main title.
- `style`: Stateful visual overrides before the list-tile theme.
- `overline`: A line above the headline.
- `subtitle`: Adds a second line below the title.
- `leading`: Places a widget before the main label.
- `trailing`: Places a widget at the trailing edge.
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `onLongPress`: What a long press does.
- `enabled`: Controls whether the row accepts input.
- `dragged`: Applies the visual treatment for a dragged item.
- `expanded`: Reports the current expanded state.
- `semanticLabel`: What a screen reader says, over the content's own text.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Whether to take focus when first built.
- `selected`: Whether the item is selected (checked, for a toggleable one).
- `onChanged`: Receives the updated value.

API: [ExpressiveListTile](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
