# Menu: `GlassMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`GlassMenuPicker`](select.md) for an answer in a form.
- [`GlassConfirmationDialog`](action-sheet.md) for the commands on one item on a phone.
- [`GlassPopover`](popover.md) for a note or a control of another kind.

## How it is made

`GlassMenu(…)`

- `required List<GlassMenuItem> items`: The rows.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass for the button.
- `GlassShape shape = const GlassShape.capsule()`: The outline of the button.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls the button and the menu.
- `bool fixedOrder = false`: Whether the rows are always in the order of `items` from the top down, also where the menu opens upwards: for rows with an order of their own, as sizes or months.
- `required Widget child`: What is on the button.

`GlassMenu.internal(…)`: The same, with what only this package's own parts set. Also takes `bool button = true`, `bool glass = true`, `double? below`, `double? over`, `bool underAsker = false`, `bool framed = false`, `bool? shown`, `ValueChanged<bool>? onShownChanged`, `ValueGetter<Source?>? from`, `bool keys = false`, `Color? tint`, `GlassFade? fade`, `VoidCallback? onGone`, `VoidCallback? onStayed`, `bool melts = false`.

## Its pieces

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

`GlassShape.capsule()`

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});

  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            GlassMenuItem(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
