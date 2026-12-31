# Tree view in Art Deco

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/lacquer.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/lacquer.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/lacquer.md) for the main places of an app.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Browse folders

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = LacquerTreeController<String>(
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
      child: LacquerTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: The items, and which of them are open and selected.
- `labelOf`: The text of an item.
- `iconOf`: The icon of an item; null for none.
- `onActivate`: Called with an item when the user presses Enter on it, or presses one without children.
- `semanticLabel`: The name for a screen reader.

API: [LacquerTree](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTree-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
