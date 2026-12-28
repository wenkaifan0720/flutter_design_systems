# Tree view

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer.md) for the main places of an app.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cupertino.md).

## Browse folders

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = AntTreeController<String>(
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
      child: AntTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Parameters

- `controller`: The nodes.
- `labelOf`: A node's words.
- `iconOf`: A node's icon.
- `showLine`: Whether lines join the nodes.
- `checked`: The nodes without others in them that are ticked: each row has a check box then, and one that holds others is ticked when all in it are.
- `onCheckedChanged`: Called with the nodes that are to be ticked.
- `onActivate`: Called with a node that is opened: a double press, or Enter.
- `semanticLabel`: What a screen reader calls it.

API: [AntTree](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTree-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
