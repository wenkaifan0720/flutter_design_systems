# Tree view in Hologram

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/hologram.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hologram.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hologram.md) for the main places of an app.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Browse folders

Up and Down move between rows, Home and End to the first and last. Right opens a branch and Left closes it (mirrored right to left); Enter opens or closes it, Space chooses it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = HologramTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) => switch (folder) {
      'Files' => const ['Notes', 'Maps'],
      'Notes' => const ['Ideas', 'Drafts'],
      _ => const [],
    },
    // Open at its first level, so the tree reads as one.
    expanded: const ['Files'],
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
      child: HologramTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: Holds the nodes, and which are open and selected.
- `labelOf`: The text of a node.
- `leading`: An icon before the text of a node.
- `onActivate`: Called with a node on Enter, or on a tap when it has no others inside.
- `levelHint`: What a screen reader says for the level of a row and its position.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `HologramThemeData.treeViewStyle`.

API: [HologramTreeView](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTreeView-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
