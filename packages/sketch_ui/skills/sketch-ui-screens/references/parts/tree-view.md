# Tree view: `SketchTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`SketchBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`SketchAccordion`](accordion.md) for a single level.
- [`SketchSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`SketchTree<T>(…)`

- `required SketchTreeController<T> controller`: The nodes, and which are open and selected.
- `required String Function(T) labelOf`: A node's text.
- `Widget? Function(T)? iconOf`: The icon of a node; null for none.
- `ValueChanged<T>? onActivate`: Called with a node on Enter, or on a press on a node with nothing inside; null makes Enter open and close it.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`SketchTreeController<T>(…)`: The nodes of a `SketchTree`, and which are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: The nodes that are open, also those in a closed one.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = SketchTreeController<String>(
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
      child: SketchTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
