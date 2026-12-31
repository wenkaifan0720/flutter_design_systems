# Menu bar: `GlossMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`GlossMenu`](menu.md) for the commands of one thing.
- [`GlossButtonGroup`](toolbar.md) for the few tools people need all the time.
- [`GlossCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`GlossMenuBar(…)`

- `required List<GlossMenuBarMenu> menus`: The menus.

## Its pieces

`GlossMenuBarMenu(label, items, …)`

- `Widget label`: What the bar says.
- `List<GlossMenuItem> items`: Its rows.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.

`GlossMenuItem(…)`

- `required Widget label`: What the row says.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? leading`: Custom leading adornment.
- `required VoidCallback? onPressed`: Called when pressed, after the menu closes; null disables the row.
- `Widget? icon`: An icon before the label; an `Icon` takes the row's size and colour.
- `bool? checked`: Whether it is the option in use, which shows a check mark; null when it isn't an option.
- `String? shortcut`: Its keyboard shortcut, shown at the end (⌘D).
- `bool isDestructiveAction = false`: Whether it destroys something, which makes its text red.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossMenuBar(
          menus: [
            GlossMenuBarMenu(Text('Edit'), [
              GlossMenuItem(
                label: Text('Mark reviewed'),
                onPressed: () => setState(() => reviewed = true),
              ),
              GlossMenuItem(
                label: Text('Clear review'),
                onPressed: () => setState(() => reviewed = false),
              ),
            ]),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
```
