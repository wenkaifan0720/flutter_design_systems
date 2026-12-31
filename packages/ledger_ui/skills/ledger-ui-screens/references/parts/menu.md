# Menu: `LedgerMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`LedgerSelect`](select.md) for an answer in a form.
- [`LedgerActionSheet.show`](action-sheet.md) for the commands on one item on a phone.
- [`LedgerPopover`](popover.md) for a note or a control of another kind.

## How it is made

`LedgerMenu<T>(…)`

- `required List<LedgerMenuItem<T>> items`: The entries.
- `T? value`: The value of the chosen entry; null checks none.
- `ValueChanged<T>? onChanged`: Called with the value of the entry that is pressed, also of the chosen one; null disables the menu.
- `Widget? head`: The heading; it is shown in capitals.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`LedgerMenuItem<T>(…)`: An entry of a `LedgerMenu`.

- `required T value`: What `LedgerMenu.onChanged` is called with.
- `required String label`: Its label.
- `Widget? leading`: What is before the label, usually an icon.
- `num? amount`: An amount at its end.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`LedgerButton`](button.md), [`LedgerSheet`](bottom-sheet.md).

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
      LedgerButton(
        Text('Sort files'),
        onPressed: () async {
          final sort = await LedgerSheet.show<String>(
            context,
            title: 'Sort files',
            builder: (sheet) => [
              LedgerMenu<String>(
                value: order,
                onChanged: (sort) => Navigator.pop(sheet, sort),
                semanticLabel: 'Sort order',
                items: [
                  for (final sort in ['Name', 'Date'])
                    LedgerMenuItem(value: sort, label: sort),
                ],
              ),
            ],
          );
          if (mounted && sort != null) setState(() => order = sort);
        },
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
