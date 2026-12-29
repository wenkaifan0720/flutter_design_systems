# List row in Retro Desktop

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/retro_desktop.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/retro_desktop.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/retro_desktop.md) for comparing several facts of each item.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read a message

Retro Desktop takes the title as the row’s default accessible name. This example includes the changing status in label.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopListTile(
        title: Text('Route change'),
        semanticLabel: read ? 'Route change, read' : 'Route change, unread',
        subtitle: Text(read ? 'Read' : 'Unread'),
        onPressed: () => setState(() => read = !read),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The heading displayed above the content.
- `subtitle`: Secondary information displayed with the main content.
- `semanticLabel`: The visible or accessible name of this part.
- `note`: Supporting text shown with the main content.
- `leading`: Places a widget before the main label.
- `trailing`: A figure or a RetroDesktopFlag beside the title, held to a share of the row.
- `figure`: The main figure displayed by this part.
- `action`: Places a short secondary action beside the row.
- `onPressed`: The whole row opens something.
- `isFirst`: Applies the treatment for the first row in a group.
- `selected`: Whether the part represents the current selection.
- `enabled`: Controls whether the row accepts input.
- `style`: Overrides the component’s themed appearance for this instance.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [RetroDesktopListTile](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
