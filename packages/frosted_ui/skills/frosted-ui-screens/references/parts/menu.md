# Menu: `FrostedMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`FrostedSelect`](select.md) for an answer in a form.
- [`FrostedActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`FrostedPopover`](popover.md) for a note or a control of another kind.

## How it is made

`FrostedMenu<T>(…)`

- `required List<FrostedMenuItem<T>> items`: The items.
- `required ValueChanged<T> onSelected`: Called with the value of the selected item.
- `Widget? title`: The title above the items.
- `String? semanticLabel`: Its name for a screen reader; null uses the `title`.
- `double? width`: The width; null uses 288.

`FrostedMenu.show<T>(context, …)` gives `Future<T?>`: Opens a menu below the control at `context`, which has to be the context of a `Builder` round that control, not that of the page.

- `BuildContext context`: A context inside the app.
- `required List<FrostedMenuItem<T>> items`: The items.
- `String? title`: The title above the items.
- `String? semanticLabel`: Its name for a screen reader; null uses the `title`.
- `BuildContext? anchor`: `anchor` is the context of a larger area, such as the row of the control.
- `bool fitAnchor = false`: With `fitAnchor` the menu is at least as wide as that area and starts at its edge.

FrostedMenu.show takes the context of the control that opens it (a Builder round it), not the page's.

## Its pieces

`FrostedMenuItem<T>(value, label, …)`: An item of a `FrostedMenu`.

- `T value`: The value that it stands for.
- `Widget label`: The label, usually a `Text`.
- `Widget? leading`: What is before the label, such as an icon.
- `Color? hue`: The colour of a dot before the label.
- `String? semanticLabel`: Its name for a screen reader and for typing; null uses the text of `label`.
- `Widget? trailing`: What is at the end.
- `bool checked = false`: Whether it has the check mark.
- `bool enabled = true`: Whether it can be selected.
- `bool isDestructiveAction = false`: Whether it loses something, as "Delete", which makes it red.

Used with it: [`FrostedButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      Builder(
        builder: (anchor) => FrostedButton(
          onPressed: () async {
            final sort = await FrostedMenu.show<String>(
              anchor,
              semanticLabel: 'Sort files',
              items: [
                for (final sort in ['Name', 'Date'])
                  FrostedMenuItem(sort, Text(sort), checked: order == sort),
              ],
            );
            if (mounted && sort != null) setState(() => order = sort);
          },
          child: Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
