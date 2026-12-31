# Menu bar: `LacquerMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`LacquerMenu`](menu.md) for the commands of one thing.
- [`LacquerToolbar`](toolbar.md) for the few tools people need all the time.
- [`LacquerCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`LacquerMenuBar(…)`

- `required List<LacquerMenuBarMenu> menus`: The menus, in order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`LacquerMenuBarMenu(…)`: A menu of a `LacquerMenuBar`.

- `required Widget label`: The name in the bar.
- `required List<LacquerMenuItem> items`: The items.

Used with it: [`LacquerMenuItem`](menu.md).

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerMenuBar(
          menus: [
            LacquerMenuBarMenu(
              label: Text('Edit'),
              items: [
                LacquerMenuItem(
                  label: Text('Mark reviewed'),
                  onPressed: () => setState(() => reviewed = true),
                ),
                LacquerMenuItem(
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
