# Menu: `ComicMenuAnchor`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ComicSelect`](select.md) for an answer in a form.
- [`showComicActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`ComicPopover`](popover.md) for a note or a control of another kind.

## How it is made

`ComicMenuAnchor<T>(…)`

- `required List<ComicMenuItem<T>> items`: The choices, in order.
- `required Widget Function(BuildContext, void Function()) builder`: Builds the button.
- `ValueChanged<T>? onSelected`: Called with the value that was chosen, but not when the menu is closed without a choice.
- `bool matchAnchorWidth = false`: Whether the menu is as wide as the button, as for a field.

## Its pieces

`ComicMenuItem<T>(value, label, …)`: A choice in a `ComicMenu`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: A widget in place of `label`, which is still what a screen reader reads and what the user can type to find it.
- `Widget? icon`: An icon before the label; null for none.
- `bool enabled = true`: Whether it can be chosen.
- `bool selected = false`: Whether it is the current choice, with a check mark.

Used with it: [`ComicButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicMenuAnchor<String>(
        items: [
          for (final sort in ['Name', 'Date'])
            ComicMenuItem(sort, sort, selected: order == sort),
        ],
        builder: (_, open) =>
            ComicButton(onPressed: open, child: Text('Sort files')),
        onSelected: (sort) => setState(() => order = sort),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
