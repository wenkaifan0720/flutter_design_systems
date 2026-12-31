# Menu bar: `AntMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`AntDropdown`](menu.md) for the commands of one thing.
- [`AntToolbar`](toolbar.md) for the few tools people need all the time.
- [`showAntCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`AntMenuBar(…)`

- `required List<AntDropdownItem> menus`: The menus.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AntDropdownItem(…)`: An entry of an `AntDropdown`: an action, a menu of its own, a title or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? icon`: An icon before the label.
- `String? extra`: A grey text at the end, usually the keyboard shortcut.
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool danger = false`: Whether the action is destructive, such as deleting.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when the action is chosen.

`AntDropdownItem.header(…)`: A title above some actions. Without `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`AntDropdownItem.divider(…)`: A line between two groups of actions. Without `label`, `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntMenuBar(
          menus: [
            AntDropdownItem(
              label: 'Edit',
              children: [
                AntDropdownItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                AntDropdownItem(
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
```
