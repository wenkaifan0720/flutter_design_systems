# Menu in Minimal

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/minimal.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/minimal.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/minimal.md) for a note or a control of another kind.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Choose a sort order

The button shows the current order; its name for a screen reader is Sort files.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalMenu.button(
        Icon(LucideIcons.arrowUpDown),
        text: Text(order),
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            MinimalMenuItem(
              sort,
              selected: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `icon`: The icon of a `MinimalMenu.button`.
- `text`: The label of a `MinimalMenu.button`; null shows only the icon.
- `semanticLabel`: The name for a screen reader, of the control and of the open menu; `MinimalLocalizations.moreActions` when null.
- `items`: The items.

API: [MinimalMenu](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In some design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
