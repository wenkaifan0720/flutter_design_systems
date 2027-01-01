# Tree view: `BrutalTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`BrutalBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`BrutalAccordion`](accordion.md) for a single level.
- [`BrutalSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`BrutalTree<T>(…)`

- `required BrutalTreeController<T> controller`: The items, and which are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T)? iconOf`: The icon of an item; null shows none.
- `ValueChanged<T>? onActivate`: Called for an item on Enter, or on a tap when it has no others inside.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`BrutalTreeController<T>(…)`: The items of a `BrutalTree`, and which of them are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: The nodes that are open, also those in a closed one.
- `bool multiSelectionEnabled = false`: Whether several nodes can be selected.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = BrutalTreeController<String>(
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
      child: BrutalTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
