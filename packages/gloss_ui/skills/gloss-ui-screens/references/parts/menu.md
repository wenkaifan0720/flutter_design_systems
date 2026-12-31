# Menu: `GlossMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`GlossSelect`](select.md) for an answer in a form.
- [`showGlossActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`GlossPopover`](popover.md) for a note or a control of another kind.

## How it is made

`GlossMenu(…)`

- `required List<GlossMenuItem> items`: The rows.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button that opens it: call `toggle` when it is pressed.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether it lines up with the button's end, as for one at the end of a bar.

## Its pieces

`GlossMenuItem(…)`: One row of a `GlossMenu`.

- `required Widget label`: What the row says.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? leading`: Custom leading adornment.
- `required VoidCallback? onPressed`: Called when pressed, after the menu closes; null disables the row.
- `Widget? icon`: An icon before the label; an `Icon` takes the row's size and colour.
- `bool? checked`: Whether it is the option in use, which shows a check mark; null when it isn't an option.
- `String? shortcut`: Its keyboard shortcut, shown at the end (⌘D).
- `bool isDestructiveAction = false`: Whether it destroys something, which makes its text red.

Used with it: [`GlossButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            GlossMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            GlossButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
