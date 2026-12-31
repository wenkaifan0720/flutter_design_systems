# Menu bar: `SpectrumMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`SpectrumMenu`](menu.md) for the commands of one thing.
- [`SpectrumToolbar`](toolbar.md) for the few tools people need all the time.
- [`showSpectrumCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`SpectrumMenuBar(…)`

- `required List<SpectrumMenuEntry> menus`: The menus, in order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`SpectrumMenuEntry(…)`: A row of a `SpectrumMenu`: an action, a submenu, a title or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when it is pressed.

`SpectrumMenuEntry.header(…)`: A title above some actions. Without `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumMenuEntry.divider(…)`: A line between two groups of actions. Without `label`, `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMenuBar(
          menus: [
            SpectrumMenuEntry(
              label: 'Edit',
              children: [
                SpectrumMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                SpectrumMenuEntry(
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
