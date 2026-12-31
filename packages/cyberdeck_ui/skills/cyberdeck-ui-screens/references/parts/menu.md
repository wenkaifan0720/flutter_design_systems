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

`CyberdeckMenuItem(…)`: A row of a `CyberdeckMenu`.

- `required Widget label`: The label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: The icon before the label.
- `bool? checked`: Whether it is the current choice, which has a check; null for a row that isn't a choice.
- `Widget? shortcut`: The keys that do the same, such as `Text('Ctrl+D')`.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

`RawPopoverPlacement(…)`: Where a popover opens relative to its anchor.

- `RawPopoverSide side = RawPopoverSide.below`: The side it opens on when there is space.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with the anchor.
- `double gap = 4`: The space between the anchor and the popover.
- `double margin = 8`: The least space to the edges of the screen, inside the safe area.
- `bool flip = true`: Whether it may open on the opposite side when its own has too little space.
- `double preferredExtent = 200`: The space it needs on its side; with less, it opens on the opposite side if that has more.
- `RawPopoverFit fit = RawPopoverFit.scroll`: Whether it gets smaller and scrolls, as a list, or needs its whole size, as a calendar.
- `bool matchAnchorWidth = true`: Whether it is as wide as its anchor, as the list of a select.
- `double maxWidth = 320`: How wide it may get for a wide item with `matchAnchorWidth`.

Has to be true: `maxWidth > 0`.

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
