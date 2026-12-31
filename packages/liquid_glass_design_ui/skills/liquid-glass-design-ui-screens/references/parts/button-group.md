# Button group: `GlassButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`GlassToggleGroup`](toggle-group.md) for options that stay on.
- [`GlassToolbar`](toolbar.md) for a longer set of tools.
- [`GlassSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`GlassButtonGroup(…)`

- `required List<GlassBarItem> items`: Its buttons, in reading order.
- `GlassBarPlace? place`: How large it is; the bar's around it, or `GlassBarPlace.top`, when null.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `Color? tint`: A colour to dye the glass in.
- `List<GlassMenuItem> overflow = const []`: Rows of the group's ··· menu after the buttons that have gone into it, as iOS's toolbar overflow menu: where there are any, ··· is always there.
- `bool shown = true`: Whether it is there: see `Glass.shown`.
- `Key? from`: The glass it comes out of and goes back into, by its key: see `Glass.from`.
- `Object? union`: The glass it is drawn as one with in its `GlassGroup`: see `Glass.union`.

## Its pieces

`GlassBarPlace`: `top`, `bottom`

`GlassKind`: `regular`, `clear`, `sheet`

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

Used with it: [`GlassBarItem`](bars.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Zoom',
        child: GlassButtonGroup(
          items: [
            GlassBarItem(
              label: const Text('Out'),
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            GlassBarItem(
              label: const Text('In'),
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
```
