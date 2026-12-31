# Menu: `BrutalMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`BrutalSelect`](select.md) for an answer in a form.
- [`showBrutalActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`BrutalPopover`](popover.md) for a note or a control of another kind.

## How it is made

`BrutalMenu(…)`

- `required List<BrutalMenuItem> items`: The items, from the top.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button, with a function that opens and closes the menu and whether it is open.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether the menu lines up with the end of the button instead of its start.

## Its pieces

`BrutalMenuItem(…)`: An item of a `BrutalMenu`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the item is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether the item is the current choice; its text is then bold, with a mark at the end.
- `String? shortcut`: The shortcut shown at the end, as a text such as `⌘S`.
- `MenuSerializableShortcut? activator`: The shortcut shown at the end when there is no `shortcut`, as the platform writes it: `⌘S` on a Mac and `Ctrl+S` elsewhere.
- `bool isDestructiveAction = false`: Whether the item destroys something.

Used with it: [`BrutalButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            BrutalMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            BrutalButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
