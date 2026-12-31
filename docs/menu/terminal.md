# Menu in Terminal

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/terminal.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/terminal.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/terminal.md) for a note or a control of another kind.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Choose a sort order

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermMenu(
        semanticLabel: 'Sort files',
        anchorBuilder: (_, a) =>
            TermButton(label: Text('Sort files'), onPressed: a.toggle),
        items: [
          for (final sort in ['Name', 'Date'])
            TermMenuItem(
              label: Text(sort),
              checked: order == sort,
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
  const TermApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: The entries.
- `anchorBuilder`: Builds the button that opens it; call the anchor's `toggle` when it is pressed.
- `semanticLabel`: The name for a screen reader.

API: [TermMenu](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In some design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
