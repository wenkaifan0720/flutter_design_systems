# Menu: `FrostedMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`FrostedSelect`](select.md) for an answer in a form.
- [`FrostedActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`FrostedPopover`](popover.md) for a note or a control of another kind.

## How it is made

`FrostedMenu<T>(…)`

- `required List<FrostedMenuItem<T>> items`: Commands and their return values.
- `required ValueChanged<T> onSelected`: Called with the chosen item's value.
- `Widget? title`: Optional heading above the commands.
- `String? semanticLabel`: Accessible name for the menu.
- `double? width`: The menu's width; null keeps Frosted's 288.

`FrostedMenu.show<T>(context, …)` gives `Future<T?>`: Opens a menu under the control `context` belongs to, over the whole app: the context of a `Builder` round that control, never the page's (whose box is the whole screen, so the menu would drop from nowhere).

- `BuildContext context`
- `required List<FrostedMenuItem<T>> items`: Commands and their return values.
- `String? title`: Optional heading above the commands.
- `String? semanticLabel`: Accessible name for the menu.
- `BuildContext? anchor`
- `bool fitAnchor = false`

## Its pieces

`FrostedMenuItem<T>(value, label, …)`

- `T value`: What choosing it hands back.
- `Widget label`: The item's words.
- `Color? hue`: A dot of this colour before the text.
- `Widget? trailing`: What stands at the item's end.
- `bool checked = false`: Whether it carries the check.
- `bool enabled = true`: Whether it can be chosen.
- `bool isDestructiveAction = false`: Whether choosing it loses something (Delete): its text stands in the over text colour.

Used with it: [`FrostedButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Reopen the menu and choose Name to switch back.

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
              items: const [
                FrostedMenuItem('Name', Text('Name')),
                FrostedMenuItem('Date', Text('Date')),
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
