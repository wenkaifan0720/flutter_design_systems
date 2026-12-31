# Menu bar: `ExpressiveMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`ExpressiveMenu`](menu.md) for the commands of one thing.
- [`ExpressiveFloatingToolbar`](toolbar.md) for the few tools people need all the time.

## How it is made

`ExpressiveMenuBar(…)`

- `required List<ExpressiveMenuBarEntry> menus`: The menus, from the start to the end.

## Its pieces

`ExpressiveMenuBarEntry(label, …)`: A menu of an `ExpressiveMenuBar`, or an entry in one of its menus.

- `String label`: The label.
- `VoidCallback? onPressed`: Called when it is chosen.
- `List<ExpressiveMenuBarEntry>? children`: The entries of its menu.
- `String? shortcut`: Its shortcut as text, such as `Ctrl S`.
- `bool? checked`: Whether it has a check mark; null for an entry that is never checked.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

`ExpressiveMenuBarEntry.divider(…)`: A line between two groups. Without `label`, `onPressed`, `children`, `shortcut`, `checked`, `isDestructiveAction`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveMenuBar(
          menus: [
            ExpressiveMenuBarEntry(
              'Edit',
              children: [
                ExpressiveMenuBarEntry(
                  'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                ExpressiveMenuBarEntry(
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
