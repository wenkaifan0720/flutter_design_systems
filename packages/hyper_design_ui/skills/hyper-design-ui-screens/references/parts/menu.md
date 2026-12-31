# Menu: `HyperMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`HyperSelect`](select.md) for an answer in a form.
- [`showHyperActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`HyperPopover`](popover.md) for a note or a control of another kind.

## How it is made

`HyperMenu(…)`

- `required List<RawMenuEntry> entries`: The entries in their order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `RawPopoverAlign align = RawPopoverAlign.end`: Whether it lines up with the start, the middle or the end of the button.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`HyperBackdrop`](page.md), [`HyperButton`](button.md), [`HyperScene`](page.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';
  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HyperMenu(
          semanticLabel: 'Sort files',
          entries: [
            for (final sort in ['Name', 'Date'])
              HyperMenuEntry(
                label: sort,
                checked: order == sort,
                onPressed: () => setState(() => order = sort),
              ),
          ],
          builder: (_, anchor) => HyperButton(
            onPressed: anchor.toggle,
            child: const Text('Sort files'),
          ),
        ),
        const SizedBox(height: 12),
        Text('Sort order: $order'),
      ],
    ),
  );
}
```
