# Menu: `ClayMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ClaySelect`](select.md) for an answer in a form.
- [`showClayActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`ClayPopover`](popover.md) for a note or a control of another kind.

## How it is made

`ClayMenu(…)`

- `required List<ClayMenuItem> items`: The items, in order.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button, with a function that opens and closes the menu and whether it is open.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether the menu is at the end of the button instead of its start.

## Its pieces

`ClayMenuItem(…)`: An item of a `ClayMenu` or a `ClayContextMenu`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is checked, with a tick at its end; null for an action that is no choice.
- `String? shortcut`: The keyboard shortcut to show at the end, such as "⌘D".
- `bool isDestructiveAction = false`: Whether it destroys something.

Used with it: [`ClayButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            ClayMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            ClayButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
