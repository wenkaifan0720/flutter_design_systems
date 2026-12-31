# Tree view: `HologramTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`HologramBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`HologramAccordion`](accordion.md) for a single level.
- [`HologramNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`HologramTreeView<T>(…)`

- `required HologramTreeController<T> controller`: Holds the nodes, and which are open and selected.
- `required String Function(T) labelOf`: The text of a node.
- `Widget? Function(BuildContext, T)? leading`: An icon before the text of a node.
- `ValueChanged<T>? onActivate`: Called with a node on Enter, or on a tap when it has no others inside.
- `String Function(int, int, int)? levelHint`: What a screen reader says for the level of a row and its position.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = HologramTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) => switch (folder) {
      'Files' => const ['Notes', 'Maps'],
      'Notes' => const ['Ideas', 'Drafts'],
      _ => const [],
    },
    // Open at its first level, so the tree reads as one.
    expanded: const ['Files'],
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
      child: HologramTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
