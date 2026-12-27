# Tree view in IBM Carbon

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/carbon.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/carbon.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/carbon.md) for the main places of an app.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Browse folders

```dart
import 'package:carbon_ui/carbon_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = CarbonTreeController<String>(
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
      child: CarbonTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: Its nodes.
- `labelOf`: A node's label.
- `iconOf`: A node's icon; null: none (an `Icon` is redrawn with square caps).
- `onActivate`: Called when a node is opened.
- `semanticLabel`: What a screen reader calls it.
- `style`: Overrides, over `CarbonThemeData.treeStyle`, for each row's state (hovered, pressed, selected, focused): its overlay (`RawStyle.overlayColor`), its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its chevron and icon (`RawStyle.iconColor`, `RawStyle.iconSize`), its padding (`RawStyle.padding`) and size (`RawStyle.minimumSize` over 32 of its own), the chosen node's rule (`RawStyle.sideColor`) and the caret's cursor.

API: [CarbonTree](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTree-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
