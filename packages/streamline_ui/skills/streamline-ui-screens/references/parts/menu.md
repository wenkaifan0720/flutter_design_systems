# Menu: `StreamlineMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`StreamlineSelect`](select.md) for an answer in a form.
- [`showStreamlineActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`StreamlinePopover`](popover.md) for a note or a control of another kind.

## How it is made

`StreamlineMenu(…)`

- `required List<StreamlineMenuEntry> entries`: The entries, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens it.
- `RawPopoverAlign align = RawPopoverAlign.start`: The edge of the button that the menu lines up with.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

`StreamlineMenuEntry(…)`: One entry of a `StreamlineMenu`: an action, or a line between groups.

- `required String label`: Its text.
- `Widget? labelWidget`: A widget in place of `label`, as a `StreamlineSwap` that changes while the menu is open.
- `VoidCallback? onPressed`: Called when chosen; null disables it.
- `Widget? icon`: An icon before the text.
- `bool? checked`: Whether it is the option in use, shown by a check mark and told by a screen reader.
- `String? shortcut`: A keyboard shortcut after the text.
- `bool isDestructiveAction = false`: Whether the action destroys something; the text is then in the error colour.
- `List<StreamlineMenuEntry>? children`: The entries of a submenu, in a `StreamlineMenuBar` or a `StreamlineContextMenu`.

`StreamlineMenuEntry.divider(…)`: A line between groups of entries. Without `label`, `labelWidget`, `onPressed`, `icon`, `checked`, `shortcut`, `isDestructiveAction`, `children`.

Used with it: [`StreamlineButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            StreamlineMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => StreamlineButton(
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
