# Menu: `LacquerMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`LacquerSelect`](select.md) for an answer in a form.
- [`showLacquerActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`LacquerPopover`](popover.md) for a note or a control of another kind.

## How it is made

`LacquerMenu(…)`

- `required List<LacquerMenuItem> items`: The items.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether the menu starts from the end of the button instead of its start.

## Its pieces

`LacquerMenuItem(…)`: An action in a menu.

- `required Widget label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is the option in use, which shows a check mark; null when it isn't an option.
- `String? shortcut`: Its keyboard shortcut as a text, such as "⌘D".
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

Used with it: [`LacquerButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            LacquerMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            LacquerButton(onPressed: toggle, child: const Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
