# Menu bar: `SketchMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`SketchMenu`](menu.md) for the commands of one thing.
- [`SketchToolbar`](toolbar.md) for the few tools people need all the time.
- [`SketchCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`SketchMenuBar(…)`

- `required List<SketchMenuBarMenu> menus`: The menus, in order.
- `String? semanticLabel`: The name for a screen reader.
- `SketchStyle? menuStyle`: The style of the menus; it overrides `SketchThemeData.menuStyle`.

## Its pieces

`SketchMenuBarMenu(…)`

- `required String label`: The title.
- `required List<SketchMenuItem> items`: The actions, in order.

`SketchMenuItem(…)`

- `required String label`: Its text.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is checked, with a tick at its end; null for an action that is no choice.
- `String? shortcut`: The keyboard shortcut to show at the end, such as "⌘D".
- `bool isDestructiveAction = false`: Whether it destroys something.

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchMenuBar(
          menus: [
            SketchMenuBarMenu(
              label: 'Edit',
              items: [
                SketchMenuItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                SketchMenuItem(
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
