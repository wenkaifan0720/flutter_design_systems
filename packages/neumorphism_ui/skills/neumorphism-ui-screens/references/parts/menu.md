# Menu: `showNeumorphicMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`NeumorphicSelect`](select.md) for an answer in a form.
- [`showNeumorphicActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`NeumorphicPopover`](popover.md) for a note or a control of another kind.

## How it is made

`showNeumorphicMenu<T>(context, …)` gives `Future<T?>`: Opens a menu beside `anchor`, in screen coordinates, and completes with the value of the chosen option, or with null if none is chosen.

- `BuildContext context`: A context inside the app.
- `required Rect anchor`: The place of the button that opens the menu, in screen coordinates.
- `required List<NeumorphicMenuItem<T>> items`: The options of the menu; `selected` marks the current one.
- `double? width`: The width of the menu.
- `bool matchWidth = false`: With `matchWidth` it is as wide as that place.
- `RawPopoverAlign align = RawPopoverAlign.start`: `align` is whether it lines up with the start, the middle or the end of that place.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `String? label`: The name of the menu for a screen reader.
- `String? closeLabel`: `closeLabel` is what a screen reader calls the place beside it, where a press closes it; null takes a text in the app's language.
- `double? textStart`: `textStart` is how far from the start the labels begin, for the list of a select; null leaves space for icons there.

## Its pieces

`NeumorphicMenuItem<T>(value, …)`: An option of a menu or a select, or a line between two of them.

- `T value`: The value it stands for.
- `required Widget? label`: The label.
- `Widget? icon`: An icon before the label.
- `Widget? note`: A second text below the label.
- `bool enabled = true`: Whether it can be chosen.
- `bool selected = false`: Whether it is marked as the chosen one.
- `bool danger = false`: Whether it destroys something, such as deleting.

`NeumorphicMenuItem<T>.divider(…)`: A line between two options. Without `value`, `label`, `icon`, `note`, `enabled`, `selected`, `danger`.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`NeumorphicButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        builder: (anchor) => NeumorphicButton(
          child: Text('Sort files'),
          onPressed: () async {
            final box = anchor.findRenderObject()! as RenderBox;
            final sort = await showNeumorphicMenu<String>(
              anchor,
              anchor: box.localToGlobal(Offset.zero) & box.size,
              label: 'Sort files',
              items: [
                for (final sort in ['Name', 'Date'])
                  NeumorphicMenuItem(
                    sort,
                    label: Text(sort),
                    selected: order == sort,
                  ),
              ],
            );
            if (mounted && sort != null) setState(() => order = sort);
          },
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
