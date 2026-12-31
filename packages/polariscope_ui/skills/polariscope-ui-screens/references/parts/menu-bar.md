# Menu bar: `PolariscopeMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`PolariscopeMenu`](menu.md) for the commands of one thing.
- [`PolariscopeToolbar`](toolbar.md) for the few tools people need all the time.
- [`showPolariscopeCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`PolariscopeMenuBar(…)`

- `required List<PolariscopeMenuEntry> menus`: The menus, in order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PolariscopeMenuEntry(…)`: An entry of a `PolariscopeMenuBar`, a `PolariscopeMenu` or a `PolariscopeContextMenu`.

- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which stays its name for a screen reader.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it, unless it has `children`.
- `List<PolariscopeMenuEntry>? children`: The entries of the menu that it opens; null for a command.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is checked; null for an entry that can't be.
- `String? shortcut`: Its keyboard shortcut, such as "Ctrl+S", shown at the end.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

`PolariscopeMenuEntry.divider(…)`: A line between two groups of entries. Without `label`, `labelWidget`, `onPressed`, `children`, `icon`, `checked`, `shortcut`, `isDestructiveAction`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeMenuBar(
          menus: [
            PolariscopeMenuEntry(
              label: 'Edit',
              children: [
                PolariscopeMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                PolariscopeMenuEntry(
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
