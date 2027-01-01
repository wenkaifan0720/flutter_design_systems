# Tree view: `RetroDesktopTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`RetroDesktopBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`RetroDesktopAccordion`](accordion.md) for a single level.
- [`RetroDesktopNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`RetroDesktopTreeView<T>(…)`

- `required RawTreeController<T> controller`: Holds the tree, what is open and what is selected.
- `required String Function(T) labelOf`: Returns the text of a row.
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: Builds a widget in place of the text of a row.
- `Widget? Function(T)? iconOf`: Returns the icon of a row; null for none.
- `ValueChanged<T>? onActivate`: Called with an item on Enter, or when one with nothing inside is pressed.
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

Used with it: [`RetroDesktopSurface`](page.md).

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopTreeView<String>(
          semanticLabel: 'Folders',
          controller: folders,
          labelOf: (folder) => folder,
        ),
      ),
    ),
  );
}
```
