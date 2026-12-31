# Menu: `StudioMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`StudioSelect`](select.md) for an answer in a form.
- [`showStudioActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`StudioPopover`](popover.md) for a note or a control of another kind.

## How it is made

`StudioMenu(…)`

- `required List<StudioMenuItem> items`: The actions, in order.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button that opens the menu, with a function to open and close it and whether it is open.
- `String? semanticLabel`: The name of the menu for a screen reader.
- `bool alignEnd = false`: Whether the menu stands at the end of the button instead of its start.

## Its pieces

`StudioMenuItem(…)`: An action in a menu.

- `required Widget label`: The label: a `Text` or any widget.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader and for finding it by typing; null uses the text of `label`.
- `bool? checked`: Whether it is the current choice, with a light at its end that is on or off.
- `String? shortcut`: The keyboard shortcut to show at the end, as `⌘ R`.
- `bool isDestructiveAction = false`: Whether it destroys something; its label is then in the danger colour.

Used with it: [`StudioButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            StudioMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            StudioButton(Text('Sort files'), onPressed: toggle),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
