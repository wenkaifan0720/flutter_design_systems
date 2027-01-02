# Menu: `Win95Menu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`Win95Select`](select.md) for an answer in a form.
- [`showWin95ActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`Win95Popover`](popover.md) for a note or a control of another kind.

## How it is made

`Win95Menu(…)`

- `required List<Win95MenuEntry> entries`: The rows, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button, usually a `Win95Button` or a `Win95ToolButton`.
- `Widget? banner`: A text that runs up along the start side of a menu with large rows, usually the name of the app; null for an ordinary menu.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`Win95MenuEntry(…)`: A row of a menu: a command, a submenu or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `Widget? icon`: The picture before the label, 16 pixels large; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.

`Win95MenuEntry.divider(…)`: A line between two groups of commands. Without `label`, `icon`, `shortcut`, `checked`, `isRadio`, `children`, `onPressed`.

Used with it: [`Win95Button`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Menu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            Win95MenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => Win95Button(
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
