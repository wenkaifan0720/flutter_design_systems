# Menu: `PolariscopeMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`PolariscopeSelect`](select.md) for an answer in a form.
- [`showPolariscopeActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`PolariscopePopover`](popover.md) for a note or a control of another kind.

## How it is made

`PolariscopeMenu(…)`

- `required List<PolariscopeMenuEntry> entries`: The entries, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `String? semanticLabel`: The name for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: Whether it is aligned with the start, the middle or the end of the button.

## Its pieces

`PolariscopeMenuEntry(…)`: An entry of a `PolariscopeMenuBar`, a `PolariscopeMenu` or a `PolariscopeContextMenu`.

- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which stays its name for a screen reader.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it, unless it has `children`.
- `List<PolariscopeMenuEntry>? children`: The entries of the menu that it opens; null for a command.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is checked; null for an entry that can't be.
- `String? shortcut`: Its keyboard shortcut, such as "Ctrl+S", shown at the end.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

`PolariscopeMenuEntry.divider(…)`: A line between two groups of entries. Without `label`, `labelWidget`, `onPressed`, `children`, `icon`, `checked`, `shortcut`, `isDestructiveAction`.

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`PolariscopeButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            PolariscopeMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => PolariscopeButton(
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
