# Tree view in HyperOS

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/hyper.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hyper.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hyper.md) for the main places of an app.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Browse folders

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = HyperTreeController<String>(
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
      child: HyperCard(
        style: const HyperStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
        ),
        child: HyperTree<String>(
          semanticLabel: 'Folders',
          controller: folders,
          labelOf: (folder) => folder,
        ),
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: Holds the items and which of them are open.
- `labelOf`: The text of an item.
- `iconOf`: The icon of an item. Null shows none.
- `onActivate`: Called when an item is opened with Enter, or when an item without children is tapped.
- `semanticLabel`: The name of the tree, for a screen reader.
- `style`: The levers for the rows: `press` is how dark one gets under a finger. Their text style, icons and least height can change too.

API: [HyperTree](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperTree-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
