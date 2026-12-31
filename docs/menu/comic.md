# Menu in Comic

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/comic.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/comic.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/comic.md) for a note or a control of another kind.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Choose a sort order

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicMenuAnchor<String>(
        items: [
          for (final sort in ['Name', 'Date'])
            ComicMenuItem(sort, sort, selected: order == sort),
        ],
        builder: (_, open) =>
            ComicButton(onPressed: open, child: Text('Sort files')),
        onSelected: (sort) => setState(() => order = sort),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: The choices, in order.
- `builder`: Builds the button.
- `onSelected`: Called with the value that was chosen, but not when the menu is closed without a choice.
- `matchAnchorWidth`: Whether the menu is as wide as the button, as for a field.

API: [ComicMenuAnchor](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicMenuAnchor-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In some design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
