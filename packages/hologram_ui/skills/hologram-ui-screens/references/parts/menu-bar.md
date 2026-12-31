# Menu bar: `HologramMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`HologramMenu`](menu.md) for the commands of one thing.
- [`HologramToolbar`](toolbar.md) for the few tools people need all the time.
- [`showHologramCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`HologramMenuBar(…)`

- `required List<HologramMenuBarMenu> menus`: The menus.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HologramMenuBarItem(…)`: A command in a `HologramMenuBarMenu`.

- `required String label`: The name.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `String? shortcut`: The shortcut to show at the end of the row.
- `bool? checked`: Whether it is on, for a command that switches something; null for all others.
- `Widget? leading`: An icon before the name.
- `bool isDestructiveAction = false`: Whether it destroys something.

`HologramMenuBarItem.divider(…)`: A line between groups of commands. Without `label`, `onPressed`, `shortcut`, `checked`, `leading`, `isDestructiveAction`.

`HologramMenuBarMenu(…)`: A menu of a `HologramMenuBar`.

- `required String label`: The name in the bar.
- `required List<HologramMenuBarItem> items`: The commands.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramMenuBar(
          menus: [
            HologramMenuBarMenu(
              label: 'Edit',
              items: [
                HologramMenuBarItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                HologramMenuBarItem(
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
