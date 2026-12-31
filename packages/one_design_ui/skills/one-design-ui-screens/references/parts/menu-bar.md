# Menu bar: `OneMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`OneMenu`](menu.md) for the commands of one thing.
- [`OneToolbar`](toolbar.md) for the few tools people need all the time.
- [`showOneCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`OneMenuBar(…)`

- `required List<RawMenuEntry> menus`: The menus, each with its entries.
- `String? semanticLabel`: The name for a screen reader.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneMenuBar(
          menus: [
            OneMenuEntry(
              label: 'Edit',
              children: [
                OneMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                OneMenuEntry(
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
