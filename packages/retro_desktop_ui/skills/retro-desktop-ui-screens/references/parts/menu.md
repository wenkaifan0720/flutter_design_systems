# Menu: `RetroDesktopMenuAnchor`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`RetroDesktopSelect`](select.md) for an answer in a form.
- [`showRetroDesktopActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`RetroDesktopPopover`](popover.md) for a note or a control of another kind.

## How it is made

`RetroDesktopMenuAnchor<T>(…)`

- `required List<RetroDesktopMenuItem<T>> items`: The items.
- `required Widget Function(BuildContext, void Function()?) builder`: Builds the button; call the function you are given to open the menu.
- `ValueChanged<T>? onSelected`: Called with the value of the chosen item; null disables it.

## Its pieces

`RetroDesktopMenuItem<T>(value, label, …)`: An item of a `RetroDesktopMenu`.

- `T value`: What the menu returns for it.
- `String label`: Its label.
- `Widget? icon`: The icon before its label.
- `bool enabled = true`: Whether it can be chosen.
- `bool selected = false`: Whether it is marked as the chosen one.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopMenuAnchor<String>(
          items: [
            for (final sort in ['Name', 'Date'])
              RetroDesktopMenuItem(sort, sort, selected: order == sort),
          ],
          builder: (_, open) =>
              RetroDesktopButton(Text('Sort files'), onPressed: open),
          onSelected: (sort) => setState(() => order = sort),
        ),
        const SizedBox(height: 12),
        Text('Sort order: $order'),
      ],
    ),
  );
}
```
