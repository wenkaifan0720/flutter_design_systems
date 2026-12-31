# Menu bar: `StudioMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`StudioMenu`](menu.md) for the commands of one thing.
- [`StudioToolbar`](toolbar.md) for the few tools people need all the time.
- [`StudioCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`StudioMenuBar(…)`

- `required List<StudioMenuBarMenu> menus`: The menus, in order.

## Its pieces

`StudioMenuBarMenu(label, items, …)`

- `Widget label`: The title: a `Text` or any widget.
- `List<StudioMenuItem> items`: The actions, in order.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

`StudioMenuItem(…)`

- `required Widget label`: The label: a `Text` or any widget.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader and for finding it by typing; null uses the text of `label`.
- `bool? checked`: Whether it is the current choice, with a light at its end that is on or off.
- `String? shortcut`: The keyboard shortcut to show at the end, as `⌘ R`.
- `bool isDestructiveAction = false`: Whether it destroys something; its label is then in the danger colour.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioMenuBar(
          menus: [
            StudioMenuBarMenu(Text('Edit'), [
              StudioMenuItem(
                label: Text('Mark reviewed'),
                onPressed: () => setState(() => reviewed = true),
              ),
              StudioMenuItem(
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
