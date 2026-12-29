# Menu in Civic

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/civic.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/civic.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/civic.md) for a note or a control of another kind.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a sort order

Enter or Space opens the menu on its first choice; the arrow keys move, Enter chooses and Escape closes it with the focus back on Sort files.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicMenu<String>(
        semanticLabel: 'Sort order',
        items: [
          for (final sort in ['Name', 'Date'])
            CivicMenuItem(value: sort, label: sort, checked: order == sort),
        ],
        onSelected: (next) => setState(() => order = next),
        builder: (context, anchor) => CivicButton.secondary(
          expand: false,
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: The choices, each with the value it returns and its text. `checked` marks the one in force.
- `onSelected`: Receives the value chosen.
- `builder`: Builds the button that opens the menu, given the menu’s anchor.
- `semanticLabel`: Names the list of choices.
- `align`: Which edge of the button the menu lines up with.

API: [CivicMenu](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
