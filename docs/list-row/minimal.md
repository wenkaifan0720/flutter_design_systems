# List row in Minimal

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/minimal.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/minimal.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/minimal.md) for comparing several facts of each item.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Read a message

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: What the row is.
- `subtitle`: One caption line under the title.
- `below`: Places secondary content beneath the row’s title and subtitle.
- `icon`: The row's 18 px icon, in the quiet colour unless iconColor says otherwise.
- `iconColor`: Overrides the leading icon’s colour.
- `leading`: Places a widget before the main label.
- `leadingWidth`: Reserves space for the leading content.
- `trailing`: Places a widget at the trailing edge.
- `meta`: Displays a short secondary value beside the title.
- `metaWidth`: Reserves room for the secondary value.
- `metaLabel`: Supplies the accessible name for the secondary value.
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `chevron`: Show a chevron affordance (the row pushes a page).
- `destructive`: Applies the destructive treatment to the row.
- `selected`: Indicates whether the item is selected.
- `muted`: Uses the muted text treatment for this row.
- `dense`: Uses tighter row spacing.
- `enabled`: Controls whether the row accepts input.
- `padding`: Sets the space between the frame and its content.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [MinimalListTile](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
