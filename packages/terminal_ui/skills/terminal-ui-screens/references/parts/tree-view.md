# Tree view: `TermTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`TermBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`TermAccordion`](accordion.md) for a single level.
- [`TermSideBar`](navigation-drawer.md) for the main places of an app.

## How it is made

`TermTree<T>(…)`

- `required RawTreeController<T> controller`: The entries, and which are open and selected.
- `required String Function(T) labelOf`: The name of an entry.
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: Builds what is shown for an entry in place of its name, such as an icon with a text.
- `ValueChanged<T>? onActivate`: Called with an entry without children when it is pressed.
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
import 'package:terminal_ui/terminal_ui.dart';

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
      child: TermTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
