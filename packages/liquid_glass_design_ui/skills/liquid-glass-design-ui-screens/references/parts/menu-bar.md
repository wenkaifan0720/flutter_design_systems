# Menu bar: `GlassMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`GlassMenu`](menu.md) for the commands of one thing.
- [`GlassToolbar`](toolbar.md) for the few tools people need all the time.
- [`showGlassCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`GlassMenuBar(…)`

- `required List<GlassMenuItem> menus`: The menus, each a `GlassMenuItem.submenu`: its label is the title on the bar, its items the rows.
- `required Widget child`: What is below the bar: the app's page.
- `String? appName`: The name on macOS's app menu, which macOS shows as the app's own name; null: none given.
- `Brightness? brightness`: Light or dark, for the bar drawn in the window and its menus; null: the platform's.
- `String? semanticLabel`: What a screen reader calls the bar drawn in the window; null: the platform's word for a menu bar.

Used with it: [`GlassMenuItem`](over-the-page.md).

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});

  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  // On macOS the menus go to the system's own bar at the top of the screen; elsewhere a bar of titles is drawn over the page.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: GlassMenuBar(
      menus: [
        GlassMenuItem.submenu(
          label: 'Edit',
          items: [
            GlassMenuItem(
              label: 'Mark reviewed',
              onPressed: () => setState(() => reviewed = true),
            ),
            GlassMenuItem(
              label: 'Clear review',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ],
      child: Center(child: Text(reviewed ? 'Reviewed' : 'Draft')),
    ),
  );
}
```
