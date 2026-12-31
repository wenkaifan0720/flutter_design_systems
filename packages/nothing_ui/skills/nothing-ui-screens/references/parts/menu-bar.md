# Menu bar: `NothingMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`NothingMenu`](menu.md) for the commands of one thing.
- [`NothingToolbar`](toolbar.md) for the few tools people need all the time.
- [`showNothingCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`NothingMenuBar(…)`

- `required List<RawMenuEntry> menus`: The menus, each with its entries.
- `String? semanticLabel`: The name for a screen reader.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingMenuBar(
          menus: [
            NothingMenuEntry(
              label: 'Edit',
              children: [
                NothingMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                NothingMenuEntry(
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
