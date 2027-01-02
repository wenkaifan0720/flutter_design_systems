# Menu bar in Mac OS 9

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/mac_os_9.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/mac_os_9.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/mac_os_9.md) for finding a command by its name.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Run an editing command

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9MenuBar(
          menus: [
            MacOs9MenuEntry(
              label: 'Edit',
              children: [
                MacOs9MenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                MacOs9MenuEntry(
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
  const MacOs9App(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus, in order.
- `trailing`: What stands at the end of the bar, usually a `Text` with the time.
- `semanticLabel`: The name for a screen reader.

API: [MacOs9MenuBar](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9MenuBar-class.html)

## Parameters of MacOs9MenuEntry

- `label`: The item's text, also its name for a screen reader and for typed letters.
- `icon`: The picture before the label, 16 pixels large; null for none.
- `shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `detail`: A short note at the end of the row, such as how many there are; null for none.
- `checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `isRadio`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `children`: The items of its submenu; null for a command.
- `onPressed`: Called when it is selected, after the menu has started to close.

API: [MacOs9MenuEntry](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9MenuEntry-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu is at the right, and Left and Right change places.
