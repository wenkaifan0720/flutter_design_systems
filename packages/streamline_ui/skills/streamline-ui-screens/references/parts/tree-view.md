# Tree view: `StreamlineTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`StreamlineBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`StreamlineAccordion`](accordion.md) for a single level.
- [`StreamlineNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`StreamlineTree<T>(…)`

- `required StreamlineTreeController<T> controller`: The nodes, and which are open and selected.
- `required String Function(T) labelOf`: The label of a node.
- `Widget? Function(T, {required bool expanded})? iconOf`: The icon of a node, usually a `StreamlineIcon`; null for none.
- `ValueChanged<T>? onActivate`: Called when a row without others inside is pressed, and with Enter on any row.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = StreamlineTreeController<String>(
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
      child: StreamlineTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
