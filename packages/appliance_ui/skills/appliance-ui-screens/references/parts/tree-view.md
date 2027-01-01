# Tree view: `ApplianceTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`ApplianceBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`ApplianceAccordion`](accordion.md) for a single level.
- [`ApplianceSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`ApplianceTree<T>(…)`

- `required RawTreeController<T> controller`: The nodes, with which ones are open and selected.
- `required String Function(T) labelOf`: The text of a node, which a screen reader reads also when `itemBuilder` draws the row.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds the content of a row after its arrow, for its states; null shows `labelOf`.
- `ValueChanged<T>? onActivate`: Called when the user opens a node: with Enter, or with a press on one without children.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawTreeController<T>(…)`: Holds the nodes of a `RawTree`, and which are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `bool Function(T)? hasChildrenToLoad`: Whether a node has children that `childrenOf` doesn't know yet, such as a folder on a server.
- `Future<void> Function(T)? loadChildren`: Gets the children of a node that the user opens for the first time.
- `Iterable<T> expanded = const []`: The nodes that are open, also those in a closed one.
- `Iterable<T> selected = const []`: The selected nodes.
- `bool multiSelectionEnabled = false`: Whether several nodes can be selected.
- `bool selectsDescendants = false`: Whether a node is selected with everything under it, as in a tree with check boxes: one is selected while all its children are, and `isPartlySelected` while only some are.

Has to be true: `!selectsDescendants || multiSelectionEnabled`; `(hasChildrenToLoad == null) == (loadChildren == null)`.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      child: ApplianceTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
