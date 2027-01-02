# Menu in Mac OS 9

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/mac_os_9.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/mac_os_9.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/mac_os_9.md) for a note or a control of another kind.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a sort order

Press, drag to a command and let go, or click and choose. The chosen command blinks before it runs.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Menu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            MacOs9MenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => MacOs9Button(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `entries`: The rows, in order.
- `builder`: Builds the button, usually a `MacOs9BevelButton`.
- `onOpenChanged`: Called with true when it opens and false when it closes.
- `semanticLabel`: The name for a screen reader.

API: [MacOs9Menu](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Menu-class.html)

## Parameters of MacOs9ContextMenu

- `entries`: The rows, in order.
- `semanticLabel`: The name for a screen reader.
- `child`: The widget that the menu is for.

API: [MacOs9ContextMenu](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9ContextMenu-class.html)

## Parameters of MacOs9MenuEntry

- `label`: The item's text, also its name for a screen reader and for typed letters.
- `icon`: The picture before the label, 16 pixels large; null for none.
- `shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `detail`: A short note at the end of the row, such as how many there are; null for none.
- `checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `isRadio`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `children`: The items of its submenu; null for a command.
- `onPressed`: Called when it is selected, after the menu has started to close.

API: [MacOs9MenuEntry](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9MenuEntry-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In most design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
