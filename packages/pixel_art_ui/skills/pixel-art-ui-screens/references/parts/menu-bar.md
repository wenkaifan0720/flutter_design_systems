# Menu bar: `PixelMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`PixelMenu`](menu.md) for the commands of one thing.
- [`PixelToolbar`](toolbar.md) for the few tools people need all the time.
- [`PixelCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`PixelMenuBar(…)`

- `required List<PixelMenuBarMenu> menus`: The menus.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PixelMenuBarItem(…)`: A command in a `PixelMenuBarMenu`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? leading`: An icon before the label.
- `String? shortcut`: The shortcut, shown at the end.
- `bool? checked`: Whether it has a check mark; null for a command that isn't switched on and off.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.

`PixelMenuBarItem.divider(…)`: A line between groups of commands. Without `label`, `onPressed`, `leading`, `shortcut`, `checked`, `isDestructiveAction`.

`PixelMenuBarMenu(…)`: A menu of a `PixelMenuBar`, with its title and its commands.

- `required String label`: The title in the bar.
- `required List<PixelMenuBarItem> items`: The commands.

Used with it: [`PixelGapY`](page.md).

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelMenuBar(
          menus: [
            PixelMenuBarMenu(
              label: 'Edit',
              items: [
                PixelMenuBarItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                PixelMenuBarItem(
                  label: 'Clear review',
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const PixelGapY(6),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
```
