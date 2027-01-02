# Menu in Windows 95

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/windows_95.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/windows_95.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/windows_95.md) for a note or a control of another kind.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a sort order

With a mouse, press, drag to a command and let go, or click and choose. A letter after `&` in a label is underlined and runs the command.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Menu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            Win95MenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => Win95Button(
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
  const Win95App(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `entries`: The rows, in order.
- `builder`: Builds the button, usually a `Win95Button` or a `Win95ToolButton`.
- `banner`: A text that runs up along the start side of a menu with large rows, usually the name of the app; null for an ordinary menu.
- `onOpenChanged`: Called with true when it opens and false when it closes.
- `semanticLabel`: The name for a screen reader.

API: [Win95Menu](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Menu-class.html)

## Parameters of Win95ContextMenu

- `entries`: The rows, in order.
- `semanticLabel`: The name of the menu for a screen reader.
- `regionLabel`: The name of `child` for a screen reader, such as "Files"; null uses the text in it.
- `child`: The widget that the menu is for.

API: [Win95ContextMenu](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95ContextMenu-class.html)

## Parameters of Win95MenuEntry

- `label`: The item's text, also its name for a screen reader and for typed letters.
- `icon`: The picture before the label, 16 pixels large; null for none.
- `shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `isRadio`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `children`: The items of its submenu; null for a command.
- `onPressed`: Called when it is selected, after the menu has started to close.

API: [Win95MenuEntry](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95MenuEntry-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In most design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
