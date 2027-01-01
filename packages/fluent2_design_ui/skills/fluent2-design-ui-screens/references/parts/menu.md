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

`Fluent2MenuButton(…)`: A button with a chevron that opens a menu.

- `required Widget child`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Fluent2ButtonAppearance appearance = Fluent2ButtonAppearance.secondary`: How strongly it stands out.
- `Fluent2ButtonSize size = Fluent2ButtonSize.medium`: The size.
- `Widget? icon`: An icon before `child`.
- `String? semanticLabel`: The name for a screen reader; the text of `child` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`Fluent2MenuButton.iconOnly(…)`: A menu button that shows only `icon`, named `semanticLabel`. Needs `semanticLabel`. Without `child`.

`Fluent2MenuItem<T>(value, label, …)`: An entry of a `Fluent2Menu`.

- `T value`: The value that `Fluent2Menu.onSelected` gets.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `String? secondary`: A second, grey text at the end, such as a keyboard shortcut.
- `bool? checked`: Whether it has a check mark; null when it can't have one.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the order of a list.
- `bool danger = false`: Whether it deletes something, which makes it red.
- `bool divider = false`: Whether there is a line above it.
- `bool enabled = true`: Whether it can be chosen.
- `List<Fluent2MenuItem<T>>? children`: The entries of a menu that opens beside it.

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

## Open a menu in a menu

Open View and go to Sort by: its menu opens beside it. Choose Date, and both menus close. Open them again: Date has the mark of the one chosen. Details goes on and off by itself.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SortInMenu extends StatefulWidget {
  const SortInMenu({super.key});
  @override
  State<SortInMenu> createState() => _SortInMenuState();
}

class _SortInMenuState extends State<SortInMenu> {
  String order = 'Name';
  bool details = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Builder(
        builder: (anchor) => Fluent2MenuButton(
          onPressed: () async {
            final choice = await Fluent2Menu.show<String>(
              anchor,
              semanticLabel: 'View',
              items: [
                Fluent2MenuItem('Details', 'Details', checked: details),
                Fluent2MenuItem(
                  'Sort by',
                  'Sort by',
                  children: [
                    for (final sort in ['Name', 'Date', 'Size'])
                      Fluent2MenuItem(
                        sort,
                        sort,
                        checked: order == sort,
                        isRadio: true,
                      ),
                  ],
                ),
              ],
            );
            if (!mounted || choice == null) return;
            setState(
              () => choice == 'Details' ? details = !details : order = choice,
            );
          },
          child: const Text('View'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sorted by $order, ${details ? 'with' : 'without'} details'),
    ],
  );
}
```
