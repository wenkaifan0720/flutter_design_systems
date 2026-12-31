# Tree view in Civic

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/civic.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/civic.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/civic.md) for the main places of an app.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Browse folders

The up and down arrows move between branches; right opens a branch and left closes it or goes to its parent.

```dart
import 'package:civic_ui/civic_ui.dart';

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
  Widget build(BuildContext context) => CivicTree<String>(
    controller: folders,
    semanticLabel: 'Folders',
    labelOf: (folder) => folder,
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: The items, and which of them are open and selected.
- `labelOf`: The label of an item.
- `iconOf`: The icon of an item; null for none.
- `onActivate`: Called when an item without items inside it is pressed.
- `semanticLabel`: The name for a screen reader.

API: [CivicTree](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicTree-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
