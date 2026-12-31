# Menu bar: `StreamlineMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`StreamlineMenu`](menu.md) for the commands of one thing.
- [`StreamlineToolbar`](toolbar.md) for the few tools people need all the time.
- [`showStreamlineCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`StreamlineMenuBar(…)`

- `required List<StreamlineMenuEntry> menus`: The menus, in order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StreamlineMenuEntry(…)`: One entry of a `StreamlineMenu`: an action, or a line between groups.

- `required String label`: Its text.
- `Widget? labelWidget`: A widget in place of `label`, as a `StreamlineSwap` that changes while the menu is open.
- `VoidCallback? onPressed`: Called when chosen; null disables it.
- `Widget? icon`: An icon before the text.
- `bool? checked`: Whether it is the option in use, shown by a check mark and told by a screen reader.
- `String? shortcut`: A keyboard shortcut after the text.
- `bool isDestructiveAction = false`: Whether the action destroys something; the text is then in the error colour.
- `List<StreamlineMenuEntry>? children`: The entries of a submenu, in a `StreamlineMenuBar` or a `StreamlineContextMenu`.

`StreamlineMenuEntry.divider(…)`: A line between groups of entries. Without `label`, `labelWidget`, `onPressed`, `icon`, `checked`, `shortcut`, `isDestructiveAction`, `children`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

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
```
