# Tree view

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer.md) for the main places of an app.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cupertino.md).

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

- `controller`: The items, and which of them are open and selected.
- `labelOf`: The label of an item.
- `iconOf`: The icon of an item; null for none.
- `showLine`: Whether lines connect the items.
- `checked`: The checked items, without those that have items inside them.
- `onCheckedChanged`: Called with the new checked items.
- `onActivate`: Called when an item without items inside it is pressed, and for any item with Enter.
- `semanticLabel`: The name for a screen reader.

API: [AntTree](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTree-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
