# Tree view in Sketch

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/sketch.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/sketch.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/sketch.md) for the main places of an app.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Browse folders

```dart
import 'package:sketch_ui/sketch_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = SketchTreeController<String>(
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
      child: SketchTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: The nodes, and which are open and selected.
- `labelOf`: A node's text.
- `iconOf`: The icon of a node; null for none.
- `onActivate`: Called with a node on Enter, or on a press on a node with nothing inside; null makes Enter open and close it.
- `semanticLabel`: The name for a screen reader.

API: [SketchTree](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchTree-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
