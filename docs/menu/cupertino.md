# Menu in Cupertino (Flutter)

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cupertino.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cupertino.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cupertino.md) for a note or a control of another kind.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Choose a sort order

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
      CupertinoMenuAnchor(
        builder: (context, controller, child) => CupertinoButton(
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: const Text('Sort files'),
        ),
        menuChildren: [
          for (final sort in ['Name', 'Date'])
            CupertinoMenuItem(
              leading: order == sort
                  ? const Icon(CupertinoIcons.check_mark)
                  : null,
              onPressed: () => setState(() => order = sort),
              child: Text(sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: SortFiles())),
  ),
);
```

## Parameters

- `menuChildren`: The entries, usually CupertinoMenuItem widgets.
- `builder`: Builds the button that opens the menu, given its MenuController.
- `controller`: Opens and closes the menu from code.
- `enableLongPressToOpen`: Whether a long press on the button opens the menu.
- `onOpen`: Called when the menu opens.
- `onClose`: Called when the menu closes.

API: [CupertinoMenuAnchor](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoMenuAnchor-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
