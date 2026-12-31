# Menu: `SpectrumMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`SpectrumPicker`](select.md) for an answer in a form.
- [`showSpectrumActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`SpectrumPopover`](popover.md) for a note or a control of another kind.

## How it is made

`SpectrumMenu(…)`

- `required List<SpectrumMenuEntry> entries`: The rows, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `SpectrumSize size = SpectrumSize.m`: The size of the rows.
- `bool alignEnd = false`: Whether it is aligned with the end of the button instead of the start.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`SpectrumMenuEntry(…)`: A row of a `SpectrumMenu`: an action, a submenu, a title or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when it is pressed.

`SpectrumMenuEntry.header(…)`: A title above some actions. Without `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumMenuEntry.divider(…)`: A line between two groups of actions. Without `label`, `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            SpectrumMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => SpectrumButton(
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
