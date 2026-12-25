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

- `roots`: The top nodes.
- `childrenOf`: Returns a node’s children. An empty list marks a leaf.
- `labelOf`: A node's label.
- `iconBuilder`: Builds the icon shown beside a tree node.
- `initiallyExpanded`: The nodes open at first.
- `onSelected`: Called with the node selected (a press, or Space).
- `onActivate`: A node's Enter, or a press on a leaf.
- `semanticLabel`: What a screen reader calls the tree.

API: [MinimalTreeView](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalTreeView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
