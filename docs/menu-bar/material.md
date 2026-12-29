# Menu bar in Material (Flutter)

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/material.md) for finding a command by its name.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Run an editing command

```dart
import 'package:material_ui/material_ui.dart';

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
        MenuBar(
          children: [
            SubmenuButton(
              menuChildren: [
                MenuItemButton(
                  onPressed: () => setState(() => reviewed = true),
                  child: const Text('Mark reviewed'),
                ),
                MenuItemButton(
                  onPressed: () => setState(() => reviewed = false),
                  child: const Text('Clear review'),
                ),
              ],
              child: const Text('Edit'),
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
  const MaterialApp(
    home: Scaffold(body: Center(child: EditNote())),
  ),
);
```

## Parameters

- `children`: The menus, usually SubmenuButton widgets with MenuItemButton entries.
- `controller`: Opens and closes the menus from code.
- `style`: The bar's MenuStyle, over the theme's MenuBarThemeData.

API: [MenuBar](https://pub.dev/documentation/material_ui/latest/material_ui/MenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu stands at the right, and Left and Right change places.
