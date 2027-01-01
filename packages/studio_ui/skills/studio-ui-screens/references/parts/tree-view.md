# Tree view: `StudioTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`StudioBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`StudioAccordion`](accordion.md) for a single level.
- [`StudioSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`StudioTree<T>(…)`

- `required StudioTreeController<T> controller`: The nodes, and which are open and selected.
- `required String Function(T) labelOf`: The label of a node, which is also its name for a screen reader and for finding it by typing.
- `Widget? Function(T)? iconOf`: The icon of a node; null for none.
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: Builds the label of a node in place of the text of `labelOf`, for the states of its row.
- `ValueChanged<T>? onActivate`: Called with a node on Enter, or on a press on one without nodes inside.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StudioTreeController<T>(…)`: The nodes of a `StudioTree`, and which are open and selected.

- `required List<T> roots`: The nodes at the top.
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`: The nodes that are open, also those in a closed one.
- `bool multiSelectionEnabled = false`: Whether several nodes can be selected.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:studio_ui/studio_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = StudioTreeController<String>(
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
      child: StudioTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
