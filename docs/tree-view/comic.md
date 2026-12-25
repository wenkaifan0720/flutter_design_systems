# Tree view in Comic

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/comic.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/comic.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/comic.md) for the main places of an app.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Browse folders

```dart
import 'package:comic_ui/comic_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = RawTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) =>
        folder == 'Files' ? const ['Notes', 'Maps'] : const [],
  );
  @override
  void dispose() {
    folders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: ComicTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: The nodes, what is open and what is picked.
- `labelOf`: A node's label.
- `onActivate`: Told when a leaf is pressed, or a row gets Enter.
- `semanticLabel`: What a screen reader calls the tree.

API: [ComicTreeView](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicTreeView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
