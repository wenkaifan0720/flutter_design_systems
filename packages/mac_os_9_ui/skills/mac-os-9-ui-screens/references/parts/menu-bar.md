# Menu bar: `MacOs9MenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`MacOs9Menu`](menu.md) for the commands of one thing.
- [`MacOs9Toolbar`](toolbar.md) for the few tools people need all the time.
- [`showMacOs9CommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`MacOs9MenuBar(…)`

- `required List<MacOs9MenuEntry> menus`: The menus, in order.
- `Widget? trailing`: What stands at the end of the bar, usually a `Text` with the time.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`MacOs9MenuEntry(…)`: A row of a menu: a command, a submenu or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `Widget? icon`: The picture before the label, 16 pixels large; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `String? detail`: A short note at the end of the row, such as how many there are; null for none.
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.

`MacOs9MenuEntry.divider(…)`: A line between two groups of commands. Without `label`, `icon`, `shortcut`, `detail`, `checked`, `isRadio`, `children`, `onPressed`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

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
```
