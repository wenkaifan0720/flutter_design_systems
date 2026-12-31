# Tree view: `CivicTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`CivicBreadcrumbs`](breadcrumbs.md) for the way back from one page.
- [`CivicAccordion`](accordion.md) for a single level.
- [`CivicSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`CivicTree<T>(…)`

- `required RawTreeController<T> controller`: The items, and which of them are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T)? iconOf`: The icon of an item; null for none.
- `ValueChanged<T>? onActivate`: Called when an item without items inside it is pressed.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawTreeController<T>(…)`: Holds the nodes of a `RawTree`, and which are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: What is open at first.
- `bool multiSelectionEnabled = false`: Whether several nodes can be selected.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:civic_ui/civic_ui.dart';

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
  Widget build(BuildContext context) => CivicTree<String>(
    controller: folders,
    semanticLabel: 'Folders',
    labelOf: (folder) => folder,
  );
}
```
