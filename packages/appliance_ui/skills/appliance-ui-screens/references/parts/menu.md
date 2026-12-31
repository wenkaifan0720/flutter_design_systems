# Menu: `ApplianceMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ApplianceSelect`](select.md) for an answer in a form.
- [`showApplianceActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`AppliancePopover`](popover.md) for a note or a control of another kind.

## How it is made

`ApplianceMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button; `anchor.toggle` opens and closes the menu.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`ApplianceButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            RawMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => ApplianceButton(
          onPressed: anchor.toggle,
          child: Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
