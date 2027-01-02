# Menu bar: `Win95MenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`Win95Menu`](menu.md) for the commands of one thing.
- [`Win95Toolbar`](toolbar.md) for the few tools people need all the time.
- [`showWin95CommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`Win95MenuBar(…)`

- `required List<Win95MenuEntry> menus`: The menus, in order.
- `bool? usesAccessKeys`: Whether the underlined letters work on the keyboard; null does so in an app on Windows and Linux.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`Win95MenuEntry(…)`: A row of a menu: a command, a submenu or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `Widget? icon`: The picture before the label, 16 pixels large; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.

`Win95MenuEntry.divider(…)`: A line between two groups of commands. Without `label`, `icon`, `shortcut`, `checked`, `isRadio`, `children`, `onPressed`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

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
```
