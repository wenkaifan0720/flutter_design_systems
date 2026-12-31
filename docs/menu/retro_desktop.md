# Menu in Retro Desktop

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/retro_desktop.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/retro_desktop.md) for a note or a control of another kind.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a sort order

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: The items.
- `builder`: Builds the button; call the function you are given to open the menu.
- `onSelected`: Called with the value of the chosen item; null disables it.

API: [RetroDesktopMenuAnchor](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopMenuAnchor-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In most design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
