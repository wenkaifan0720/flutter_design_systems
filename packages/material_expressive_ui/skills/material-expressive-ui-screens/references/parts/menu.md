# Menu: `ExpressiveMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ExpressiveSelect`](select.md) for an answer in a form.
- [`ExpressivePopover`](popover.md) for a note or a control of another kind.

## How it is made

`ExpressiveMenu(…)`

- `List<ExpressiveMenuGroup>? groups`: The groups of the menu.
- `List<ExpressiveMenuEntry>? entries`: The rows, when there is only one group.
- `Widget? child`: What the menu opens from.
- `Widget Function(BuildContext, ExpressiveMenuController)? builder`: Builds the button, which opens the menu with `menu.toggle`.
- `ExpressiveMenuTrigger trigger = ExpressiveMenuTrigger.tap`: What opens the menu from `child`.
- `bool vibrant = false`: Whether it has stronger colours, for the one menu that should stand out.
- `ExpressiveMenuPosition position = ExpressiveMenuPosition.below`: Where the menu opens.
- `String? label`: The name for a screen reader.
- `ExpressiveMenuController? controller`: Opens and closes the menu; null creates one.
- `bool matchAnchorWidth = false`: Whether the menu is as wide as what opened it, or wider when a row needs more.
- `double? maxHeight`: The largest height; null for the height of the window.
- `double? textStart`: Where the text of the rows starts, from the edge of the menu, so that it lines up with the text of a field; null keeps the usual place.
- `bool modal = true`: Whether the menu takes the focus and a press outside only closes it.

Has to be true: `(groups == null) != (entries == null)`; `(child == null) != (builder == null)`.

## Its pieces

`ExpressiveMenuController()`: Opens and closes an `ExpressiveMenu` or an `ExpressivePopover`.

`ExpressiveMenuGroup(entries, …)`: Rows of a menu that belong together, with an optional `label` above them.

- `List<ExpressiveMenuEntry> entries`: The rows, in order.
- `Widget? label`: The label above the rows.

`ExpressiveMenuPosition`: `below`, `above`, `start`, `end`

`ExpressiveMenuRadioItem(label, …)`: One of several options, of which one is chosen.

- `Widget label`: The label.
- `required bool selected`: Whether it is the chosen one.
- `required VoidCallback? onSelected`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `Widget? selectedIcon`: The icon while chosen; when null, the `icon` or else a check mark.
- `Widget? supportingText`: A second line under the label.
- `Widget? trailingText`: A text at the end, such as a shortcut.
- `bool closesMenu = true`: Whether the menu closes when it is chosen.
- `bool check = true`: Whether the check mark is before the label.

`ExpressiveMenuTrigger`: `tap`, `longPress`

Used with it: [`ExpressiveFilledButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveMenu(
        label: 'Sort files',
        builder: (_, menu) => ExpressiveFilledButton(
          onPressed: menu.toggle,
          child: Text('Sort files'),
        ),
        entries: [
          for (final sort in ['Name', 'Date'])
            ExpressiveMenuRadioItem(
              Text(sort),
              selected: order == sort,
              onSelected: () => setState(() => order = sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
