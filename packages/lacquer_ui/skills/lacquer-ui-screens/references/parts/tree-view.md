# Tree view: `LacquerTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`LacquerBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`LacquerAccordion`](accordion.md) for a single level.
- [`LacquerScaffold`](navigation-drawer.md) for the main places of an app.

## How it is made

`LacquerTree<T>(…)`

- `required LacquerTreeController<T> controller`: The items, and which of them are open and selected.
- `required String Function(T) labelOf`: The text of an item.
- `Widget Function(BuildContext, T)? labelBuilder`: Builds an item's label, in place of the text of `labelOf`.
- `Widget? Function(T)? iconOf`: The icon of an item; null for none.
- `ValueChanged<T>? onActivate`: Called with an item when the user presses Enter on it, or presses one without children.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`LacquerTreeController<T>(…)`: The items of a `LacquerTree`, and which of them are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: The nodes that are open, also those in a closed one.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = LacquerTreeController<String>(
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
      child: LacquerTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
