# Menu: `Fluent2Menu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`Fluent2Select`](select.md) for an answer in a form.
- [`showFluent2ActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`Fluent2Popover`](popover.md) for a note or a control of another kind.

## How it is made

`Fluent2Menu<T>(…)`

- `required List<Fluent2MenuItem<T>> items`: The entries, in order.
- `required ValueChanged<T> onSelected`: Called with the value of the chosen entry.
- `Widget? title`: A heading above the entries.
- `String? semanticLabel`: The name for a screen reader; `title` when null.

`Fluent2Menu.show<T>(context, …)` gives `Future<T?>`: Opens a menu under the button and returns the chosen value, or null when it is closed without a choice.

- `BuildContext context`: `context` must belong to the button, as from a `Builder` around it, not to the page.
- `required List<Fluent2MenuItem<T>> items`: The entries, in order.
- `String? title`: A heading above the entries.
- `String? semanticLabel`: The name for a screen reader; `title` when null.
- `BuildContext? anchor`: `anchor` is another widget to open under.
- `RawPopoverAlign align = RawPopoverAlign.start`: `align` is the edge to line up with.

Fluent2Menu.show takes the context of the control that opens it (a Builder round it), not the page's.

## Its pieces

`Fluent2MenuItem<T>(value, label, …)`: An entry of a `Fluent2Menu`.

- `T value`: The value that `Fluent2Menu.onSelected` gets.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `String? secondary`: A second, grey text at the end, such as a keyboard shortcut.
- `bool? checked`: Whether it has a check mark; null when it can't have one.
- `bool danger = false`: Whether it deletes something, which makes it red.
- `bool divider = false`: Whether there is a line above it.
- `bool enabled = true`: Whether it can be chosen.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`Fluent2Button`](button.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        builder: (anchor) => Fluent2Button(
          onPressed: () async {
            final sort = await Fluent2Menu.show<String>(
              anchor,
              semanticLabel: 'Sort files',
              items: [
                for (final sort in ['Name', 'Date'])
                  Fluent2MenuItem(sort, sort, checked: order == sort),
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
