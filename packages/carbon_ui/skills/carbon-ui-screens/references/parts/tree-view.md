# Tree view: `CarbonTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`CarbonBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`CarbonAccordion`](accordion.md) for a single level.
- [`CarbonSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`CarbonTree<T>(…)`

- `required CarbonTreeController<T> controller`: Keeps the items, and which are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T)? iconOf`: The icon of an item; null for none.
- `ValueChanged<T>? onActivate`: Called with an item on Enter, or when one with nothing inside is pressed.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`CarbonTreeController<T>(…)`: Keeps the items of a `CarbonTree`: which are open and which are selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: The nodes that are open, also those in a closed one.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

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
```
