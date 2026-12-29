# Menu bar in Streamline

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/streamline.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/streamline.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/streamline.md) for finding a command by its name.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Run an editing command

Arrows move along the bar and through an open menu; each item is a `StreamlineMenuEntry` with `onPressed`, an optional `shortcut` and `isDestructiveAction`.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});
  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamlineMenuBar(
          menus: [
            StreamlineMenuEntry(
              label: 'Edit',
              children: [
                StreamlineMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                StreamlineMenuEntry(
                  label: 'Clear review',
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The bar's menus: each a `StreamlineMenuEntry` whose `children` are its items.
- `semanticLabel`: Names the bar for a screen reader.

API: [StreamlineMenuBar](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu stands at the right, and Left and Right change places.
