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

- `controller`: The roots, the children, and which are open and chosen.
- `labelOf`: A row's label.
- `onActivate`: Called by Enter or a press on a row.
- `iconOf`: A row's icon.
- `semanticLabel`: What a screen reader calls the tree.

API: [NeumorphicTreeView](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicTreeView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
