# Menu: `PixelMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`PixelSelect`](select.md) for an answer in a form.
- [`showPixelActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`PixelPopover`](popover.md) for a note or a control of another kind.

## How it is made

`PixelMenu(…)`

- `required List<RawMenuEntry> entries`: The rows and lines, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `String? semanticLabel`: The name for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which side of the button it is aligned with.

## Its pieces

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            PixelMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => PixelButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const PixelGapY(6),
      PixelText('Sort order: $order'),
    ],
  );
}
```
