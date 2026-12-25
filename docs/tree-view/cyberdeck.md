# Tree view in Cyberdeck

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/cyberdeck.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cyberdeck.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cyberdeck.md) for the main places of an app.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Browse folders

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      child: CyberdeckTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: Tree hierarchy, expansion, and selection controller.
- `labelOf`: Formats a node's display label.
- `onActivate`: Called when a node is activated.
- `semanticLabel`: Screen-reader label.

API: [CyberdeckTreeView](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckTreeView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
