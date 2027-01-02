# Tree view in Minimal

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/minimal.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/minimal.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/minimal.md) for the main places of an app.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Browse folders

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BrowseFolders extends StatelessWidget {
  const BrowseFolders({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MinimalTreeView<String>(
        semanticLabel: 'Folders',
        roots: const ['Files'],
        childrenOf: (folder) =>
            folder == 'Files' ? const ['Notes', 'Maps'] : const [],
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `roots`: The items at the top.
- `childrenOf`: The items inside an item; an empty list when there are none.
- `labelOf`: The label of an item.
- `iconBuilder`: The icon of an item, which can be another one while it is open; null for none.
- `initiallyExpanded`: The items that are open at first.
- `onSelected`: Called with the item that is selected.
- `onActivate`: Called with an item on Enter, or when one with nothing inside is pressed.
- `onMove`: Called when an item is put in another place; null for items that stay.
- `canMove`: Whether an item can go to a place, such as into a folder but not into a file; null for everywhere.
- `onAccept`: Called when something from elsewhere in the `RawDragArea` round the tree is put on an item, such as tasks on a folder.
- `onWillAccept`: Whether an item takes what is dragged there; null for everything.
- `feedbackBuilder`: Builds what goes along as an item is dragged, at most as large as its row.
- `semanticLabel`: The name for a screen reader.

API: [MinimalTreeView](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalTreeView-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
