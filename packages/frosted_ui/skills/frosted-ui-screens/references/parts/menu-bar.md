# Menu bar: `FrostedMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`FrostedMenu`](menu.md) for the commands of one thing.
- [`FrostedButtonGroup`](toolbar.md) for the few tools people need all the time.
- [`FrostedCommand`](command-palette.md) for finding a command by its name.

## How it is made

`FrostedMenuBar(…)`

- `required List<RawMenuEntry> menus`: Top-level menus and their ordered commands.
- `String? semanticLabel`: What a screen reader calls the bar.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedMenuBar(
          menus: [
            RawMenuEntry(
              label: 'Edit',
              children: [
                RawMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                RawMenuEntry(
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
