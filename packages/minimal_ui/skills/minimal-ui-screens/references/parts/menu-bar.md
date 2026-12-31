# Menu bar: `MinimalMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`MinimalMenu`](menu.md) for the commands of one thing.
- [`MinimalToolbar`](toolbar.md) for the few tools people need all the time.
- [`MinimalCommand`](command-palette.md) for finding a command by its name.

## How it is made

`MinimalMenuBar(…)`

- `required List<MinimalMenuEntry> menus`: The menus.
- `String? semanticLabel`: The name for a screen reader; `MinimalLocalizations.menuBar` when null.

## Its pieces

`MinimalMenuEntry(label, …)`: An entry of a `MinimalMenuBar`: a menu with `children`, or a command with `onPressed`.

- `String label`: The label.
- `VoidCallback? onPressed`: Called when the command is chosen, after the menu has closed; null disables it.
- `List<MinimalMenuEntry>? children`: The entries of the menu; null for a command.
- `Widget? icon`: An icon before the label.
- `MenuSerializableShortcut? shortcut`: Its shortcut, shown at the end.
- `bool? checked`: Whether it is checked; null for a command that can't be.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

`MinimalMenuEntry.divider(…)`: A line between two groups. Without `label`, `onPressed`, `children`, `icon`, `shortcut`, `checked`, `isDestructiveAction`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalMenuBar(
          menus: [
            MinimalMenuEntry(
              'Edit',
              children: [
                MinimalMenuEntry(
                  'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                MinimalMenuEntry(
                  'Clear review',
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
