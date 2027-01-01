# Menu: `LedgerMenuAnchor`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`LedgerSelect`](select.md) for an answer in a form.
- [`LedgerActionSheet.show`](action-sheet.md) for the commands on one item on a phone.
- [`LedgerPopover`](popover.md) for a note or a control of another kind.

## How it is made

`LedgerMenuAnchor<T>(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) anchor`: Builds the button that opens it.
- `required List<LedgerMenuItem<T>> items`: The entries.
- `required String semanticLabel`: The name of the menu for a screen reader.
- `T? value`: The value of the chosen entry; null checks none.
- `ValueChanged<T>? onChanged`: Called with the value of the entry that is pressed, also of the chosen one, as the menu closes; null disables its entries.
- `Widget? head`: The heading; it is shown in capitals.
- `bool alignEnd = false`: Whether it is aligned with the end of the button instead of the start.

## Its pieces

`LedgerMenuItem<T>(…)`: An entry of a `LedgerMenu`.

- `required T value`: What `LedgerMenu.onChanged` is called with.
- `required String label`: Its label.
- `Widget? leading`: What is before the label, usually an icon.
- `num? amount`: An amount at its end.
- `bool enabled = true`: Whether it can be chosen.

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

Used with it: [`LedgerButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerMenuAnchor<String>(
        semanticLabel: 'Sort files',
        value: order,
        onChanged: (sort) => setState(() => order = sort),
        items: [
          for (final sort in ['Name', 'Date'])
            LedgerMenuItem(value: sort, label: sort),
        ],
        anchor: (_, menu) =>
            LedgerButton(Text('Sort files'), onPressed: menu.toggle),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
