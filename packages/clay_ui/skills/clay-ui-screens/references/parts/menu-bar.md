# Menu bar: `ClayMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`ClayMenu`](menu.md) for the commands of one thing.
- [`ClayButtonGroup`](toolbar.md) for the few tools people need all the time.
- [`ClayCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`ClayMenuBar(…)`

- `required List<ClayMenuBarMenu> menus`: The menus, in order.

## Its pieces

`ClayMenuBarMenu(…)`: One menu of a `ClayMenuBar`.

- `required String label`: The label.
- `required List<ClayMenuItem> items`: The items, in order.

Used with it: [`ClayMenuItem`](menu.md).

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayMenuBar(
          menus: [
            ClayMenuBarMenu(
              label: 'Edit',
              items: [
                ClayMenuItem(
                  label: Text('Mark reviewed'),
                  onPressed: () => setState(() => reviewed = true),
                ),
                ClayMenuItem(
                  label: Text('Clear review'),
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
