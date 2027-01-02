# Menu bar in Windows 95

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/windows_95.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/windows_95.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/windows_95.md) for finding a command by its name.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Run an editing command

Alt alone or F10 goes to the bar, and Alt with an underlined letter opens its menu.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95MenuBar(
          menus: [
            Win95MenuEntry(
              label: 'Edit',
              children: [
                Win95MenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                Win95MenuEntry(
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
  const Win95App(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus, in order.
- `usesAccessKeys`: Whether the underlined letters work on the keyboard; null does so in an app on Windows and Linux.
- `semanticLabel`: The name for a screen reader.

API: [Win95MenuBar](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95MenuBar-class.html)

## Parameters of Win95MenuEntry

- `label`: The item's text, also its name for a screen reader and for typed letters.
- `icon`: The picture before the label, 16 pixels large; null for none.
- `shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `isRadio`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `children`: The items of its submenu; null for a command.
- `onPressed`: Called when it is selected, after the menu has started to close.

API: [Win95MenuEntry](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95MenuEntry-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu is at the right, and Left and Right change places.
