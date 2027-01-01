# Menu bar in Liquid Glass

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/liquid_glass.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/liquid_glass.md) for finding a command by its name.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Run an editing command

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});

  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  // On macOS the menus go to the system's own bar at the top of the screen; elsewhere a bar of titles is drawn over the page.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: GlassMenuBar(
      menus: [
        GlassMenuItem.submenu(
          label: 'Edit',
          items: [
            GlassMenuItem(
              label: 'Mark reviewed',
              onPressed: () => setState(() => reviewed = true),
            ),
            GlassMenuItem(
              label: 'Clear review',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ],
      child: Center(child: Text(reviewed ? 'Reviewed' : 'Draft')),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus, each a `GlassMenuItem.submenu`: its label is the title on the bar, its items the rows.
- `child`: What is below the bar: the app's page.
- `appName`: The name on macOS's app menu, which macOS shows as the app's own name; null: none given.
- `semanticLabel`: What a screen reader calls the bar drawn in the window; null: the platform's word for a menu bar.
- `GlassMenuItem`: One line of a menu: something to do, a submenu of more of them, a few of them side by side as icons, or a heading or a line between groups of rows.

API: [GlassMenuBar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu is at the right, and Left and Right change places.
