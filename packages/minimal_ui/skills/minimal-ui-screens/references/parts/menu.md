# Menu: `MinimalMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`MinimalSelect`](select.md) for an answer in a form.
- [`showMinimalActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`MinimalPopover`](popover.md) for a note or a control of another kind.

## How it is made

`MinimalMenu(…)`

- `required List<MinimalMenuItem> items`: The items.
- `required Widget child`: What the menu opens from, such as an icon.
- `MinimalMenuTrigger trigger = MinimalMenuTrigger.tap`: What opens it.
- `String? semanticLabel`: The name for a screen reader, of the control and of the open menu; `MinimalLocalizations.moreActions` when null.
- `String? regionLabel`: With `MinimalMenuTrigger.longPress`, the name for a screen reader of a `child` that holds several things; null reads those.
- `bool mergeSemantics = false`: With `MinimalMenuTrigger.longPress`, whether a screen reader reads `child` as one thing, such as a message.

`MinimalMenu.button(…)`: A menu with a button: only `icon`, or `icon` and `text`. Also takes `Widget icon`, `Widget? text`, `bool small = false`. Without `child`, `trigger`, `regionLabel`, `mergeSemantics`.

## Its pieces

`MinimalMenuItem(label, …)`: An item of a `MinimalMenu`.

- `String label`: The label.
- `Widget? labelWidget`: Something to show in place of `label`, which a screen reader still reads.
- `VoidCallback? onPressed`: Called when it is chosen, after the menu has closed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool selected = false`: Whether it is the chosen one, in a menu to choose from.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `bool startsGroup = false`: Whether it starts a new group, with a line above it.
- `MenuSerializableShortcut? shortcut`: Its shortcut, shown at the end.

`MinimalMenuTrigger`: `tap`, `longPress`

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalMenu.button(
        Icon(LucideIcons.arrowUpDown),
        text: Text(order),
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            MinimalMenuItem(
              sort,
              selected: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
