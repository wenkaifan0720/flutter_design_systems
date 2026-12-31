# Menu bar: `BrutalMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`BrutalMenu`](menu.md) for the commands of one thing.
- [`BrutalButtonGroup`](toolbar.md) for the few tools people need all the time.
- [`BrutalCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`BrutalMenuBar(…)`

- `required List<BrutalMenuBarMenu> menus`: The menus, from the start to the end.

## Its pieces

`BrutalMenuBarMenu(label, items)`

- `String label`: The name in the bar.
- `List<BrutalMenuItem> items`: The items.

`BrutalMenuItem(…)`

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the item is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether the item is the current choice; its text is then bold, with a mark at the end.
- `String? shortcut`: The shortcut shown at the end, as a text such as `⌘S`.
- `MenuSerializableShortcut? activator`: The shortcut shown at the end when there is no `shortcut`, as the platform writes it: `⌘S` on a Mac and `Ctrl+S` elsewhere.
- `bool isDestructiveAction = false`: Whether the item destroys something.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalMenuBar(
          menus: [
            BrutalMenuBarMenu('Edit', [
              BrutalMenuItem(
                label: Text('Mark reviewed'),
                onPressed: () => setState(() => reviewed = true),
              ),
              BrutalMenuItem(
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
