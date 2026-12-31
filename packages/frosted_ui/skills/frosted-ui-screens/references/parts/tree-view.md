# Tree view: `FrostedTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`FrostedBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`FrostedAccordion`](accordion.md) for a single level.
- [`FrostedNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`FrostedTreeView<T>(…)`

- `required RawTreeController<T> controller`: The nodes, which of them are open, and which is selected.
- `required String Function(T) labelOf`: The label of a node.
- `Widget? Function(T)? leadingOf`: The icon of a node, before its label.
- `ValueChanged<T>? onActivate`: Called with a node at Enter, and also at a press on a node without children.
- `String? semanticLabel`: Its name for a screen reader.

## Its pieces

`RawTreeController<T>(…)`: Holds the nodes of a `RawTree`, and which are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: What is open at first.
- `bool multiSelectionEnabled = false`: Whether several nodes can be selected.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
