# Tree view in Neumorphism

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/neumorphism.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/neumorphism.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/neumorphism.md) for the main places of an app.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Browse folders

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: Holds the tree, what is open and what is selected.
- `labelOf`: Returns the text of a row.
- `onActivate`: Called when a row without children is pressed, such as to open a file, and on Enter for any row.
- `iconOf`: The icon of a row.
- `semanticLabel`: The name for a screen reader.

API: [NeumorphicTreeView](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicTreeView-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
