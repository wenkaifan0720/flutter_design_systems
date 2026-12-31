# Menu: `HologramMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`HologramSelect`](select.md) for an answer in a form.
- [`showHologramActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`HologramPopover`](popover.md) for a note or a control of another kind.

## How it is made

`HologramMenu(…)`

- `required List<RawMenuEntry> entries`: The rows; `RawMenuEntry.divider()` is a line between them.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Makes the button that opens the menu.
- `String? semanticLabel`: The name for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: Whether the menu starts at the start of the button, is centred, or ends at its end.

Used with it: [`HologramButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      HologramMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            RawMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => HologramButton(
          onPressed: anchor.toggle,
          icon: const Icon(LucideIcons.arrowDownUp),
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
