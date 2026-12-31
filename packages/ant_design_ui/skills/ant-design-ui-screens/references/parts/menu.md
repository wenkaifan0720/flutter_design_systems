# Menu: `AntDropdown`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`AntSelect`](select.md) for an answer in a form.
- [`showAntActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`AntPopover`](popover.md) for a note or a control of another kind.

## How it is made

`AntDropdown(…)`

- `required List<AntDropdownItem> items`: The entries, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `bool alignEnd = false`: Whether the end of the menu is at the end of the button, for a button at the end of a row.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AntDropdownItem(…)`: An entry of an `AntDropdown`: an action, a menu of its own, a title or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? icon`: An icon before the label.
- `String? extra`: A grey text at the end, usually the keyboard shortcut.
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool danger = false`: Whether the action is destructive, such as deleting.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when the action is chosen.

`AntDropdownItem.header(…)`: A title above some actions. Without `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`AntDropdownItem.divider(…)`: A line between two groups of actions. Without `label`, `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

Used with it: [`AntButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntDropdown(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            AntDropdownItem(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => AntButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
