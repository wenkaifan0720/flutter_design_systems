# Menu: `CyberdeckMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`CyberdeckSelect`](select.md) for an answer in a form.
- [`showCyberdeckActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`CyberdeckPopover`](popover.md) for a note or a control of another kind.

## How it is made

`CyberdeckMenu(…)`

- `required List<CyberdeckMenuItem> items`: The rows in their order.
- `required RawOverlayAnchorBuilder anchorBuilder`: Builds the button that opens it.
- `MenuController? controller`: Opens and closes it from outside.
- `RawPopoverPlacement placement`: Where it is beside the button.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`CyberdeckMenuItem(…)`

- `required Widget label`: The label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: The icon before the label.
- `bool? checked`: Whether it is the current choice, which has a check; null for a row that isn't a choice.
- `Widget? shortcut`: The keys that do the same, such as `Text('Ctrl+D')`.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

Used with it: [`CyberdeckButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            CyberdeckMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        anchorBuilder: (_, anchor) => CyberdeckButton(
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
