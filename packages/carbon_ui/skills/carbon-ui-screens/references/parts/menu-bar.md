# Menu bar: `CarbonMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`CarbonMenu`](menu.md) for the commands of one thing.
- [`CarbonToolbar`](toolbar.md) for the few tools people need all the time.
- [`CarbonCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`CarbonMenuBar(…)`

- `required List<CarbonMenuBarMenu> menus`: The menus, in order.
- `String? semanticLabel`: The name for a screen reader.
- `CarbonStyle? menuStyle`: The style of the menus, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style`.

## Its pieces

`CarbonMenuBarMenu(…)`

- `required String label`: Its label.
- `required List<CarbonMenuItem> items`: Its items.

`CarbonMenuItem(…)`

- `required String label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it has a checkmark, for a menu of choices; null for an item that isn't a choice.
- `String? shortcut`: Its keyboard shortcut as a text, such as "⌘D".
- `bool isDestructiveAction = false`: Whether it deletes something: it is red under the mouse.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonMenuBar(
          menus: [
            CarbonMenuBarMenu(
              label: 'Edit',
              items: [
                CarbonMenuItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                CarbonMenuItem(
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
