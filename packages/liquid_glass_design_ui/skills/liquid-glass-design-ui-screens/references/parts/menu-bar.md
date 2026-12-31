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

## Its pieces

`GlassMenuItem(…)`

- `required String label`: What the row says, and what a screen reader says; null for a divider and for `GlassMenuItem.icons`.
- `String? subtitle`: A second line under the `label`, smaller and grey, as an iOS menu's subtitle: what the row stands for now, such as how many filters are on.
- `Widget? icon`: Comes before the `label`.
- `required VoidCallback? onPressed`: Called when the row is chosen, once the menu has begun to close; see `closeOnActivate`.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red in the iOS menu; a desktop's menu draws it as any row, as a Mac does.
- `bool? checked`: Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked.
- `MenuSerializableShortcut? shortcut`: Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac).
- `bool closeOnActivate = true`: Whether the menu closes as the row is chosen.

`GlassMenuItem.submenu(…)`: A row named `label` that opens `items`: over a phone's menu, under a heading of the same name; on a wider screen and on a desktop, beside the row. Also takes `required List<GlassMenuItem> items`. Without `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

`GlassMenuItem.icons(…)`: The `items` side by side, by their icons, as the few that a menu is opened for most. Also takes `List<GlassMenuItem> items`. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

`GlassMenuItem.heading(…)`: What the rows after it have in common, small and grey over them, up to the next heading or divider. Without `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

`GlassMenuItem.divider(…)`: A line that sets the rows before it apart from the rows after it. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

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
