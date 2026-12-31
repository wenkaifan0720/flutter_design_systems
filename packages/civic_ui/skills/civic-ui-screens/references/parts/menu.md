# Menu: `CivicMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`CivicSelect`](select.md) for an answer in a form.
- [`showCivicActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`CivicPopover`](popover.md) for a note or a control of another kind.

## How it is made

`CivicMenu<T>(…)`

- `required List<CivicMenuItem<T>> items`: The rows, in order.
- `required ValueChanged<T> onSelected`: Called with the value of the pressed row, after the menu has closed.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `String? semanticLabel`: The name of the menu for a screen reader.
- `MenuController? controller`: Opens and closes the menu; null creates one.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which side of the button it is aligned with; the start unless you set it.

## Its pieces

`CivicMenuItem<T>(…)`: A row of a `CivicMenu`.

- `required T value`: The value for `CivicMenu.onSelected`.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is selected, shown by a check mark; null for a row that can't be selected, such as a command.
- `String? trailing`: A second text at the end, such as a keyboard shortcut.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `bool enabled = true`: Whether it can be pressed.
- `bool startsGroup = false`: Whether a line above it starts a new group.

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`CivicButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicMenu<String>(
        semanticLabel: 'Sort order',
        items: [
          for (final sort in ['Name', 'Date'])
            CivicMenuItem(value: sort, label: sort, checked: order == sort),
        ],
        onSelected: (next) => setState(() => order = next),
        builder: (context, anchor) => CivicButton.secondary(
          expand: false,
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      Text('Sort order: $order'),
    ],
  );
}
```
