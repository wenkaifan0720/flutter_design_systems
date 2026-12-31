# Menu: `WeMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`WeSelect`](select.md) for an answer in a form.
- [`showWeActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`WePopover`](popover.md) for a note or a control of another kind.

## How it is made

`WeMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether its end is at the end of the button instead of its start at the start.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

Used with it: [`WeButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            WeMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) =>
            WeButton(onPressed: anchor.toggle, child: const Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
