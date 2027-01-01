# Tree view: `GlossTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`GlossBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`GlossAccordion`](accordion.md) for a single level.
- [`GlossSidebar`](navigation-drawer.md) for the main places of an app.

## How it is made

`GlossTree<T>(…)`

- `required GlossTreeController<T> controller`: Its nodes and state.
- `required String Function(T) labelOf`: A node's text.
- `Widget? Function(T)? iconOf`: A node's icon; an `Icon` takes the row's size and colour.
- `Widget Function(BuildContext, T)? itemBuilder`: A label of your own for a node.
- `ValueChanged<T>? onActivate`: Called when a node is opened with Enter or a press.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`GlossTreeController<T>(…)`: The nodes of a `GlossTree` and which are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: The nodes that are open, also those in a closed one.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = GlossTreeController<String>(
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
      child: GlossTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
