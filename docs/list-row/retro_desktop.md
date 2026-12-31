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

- `title`: The title.
- `subtitle`: The text below the title.
- `semanticLabel`: The name for a screen reader; null reads `title` and `subtitle`.
- `note`: A smaller text below that.
- `leading`: What is before the title, such as an icon or a small picture.
- `trailing`: What is at the end, such as a number or a `RetroDesktopFlag`.
- `figure`: A large number at the end.
- `action`: A button at the end.
- `onPressed`: Called when the row is pressed; null makes it a row to read.
- `isFirst`: Whether it has no line above it.
- `selected`: Whether it is selected.
- `enabled`: Whether it can be pressed.
- `style`: Its style, over the theme's.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [RetroDesktopListTile](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
