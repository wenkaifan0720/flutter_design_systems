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
        items: const [
          ComicMenuItem('Name', 'Name'),
          ComicMenuItem('Date', 'Date'),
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

- `items`: Typed values and visible names.
- `builder`: Builds the trigger around the supplied open callback.
- `onSelected`: Receives the chosen sort order.
- `matchAnchorWidth`: Matches the panel to the trigger width.

API: [ComicMenuAnchor](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicMenuAnchor-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
