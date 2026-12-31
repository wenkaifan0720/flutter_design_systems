# Tree view: `AntTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`AntBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`AntCollapse`](accordion.md) for a single level.
- [`AntSider`](navigation-drawer.md) for the main places of an app.

## How it is made

`AntTree<T>(…)`

- `required AntTreeController<T> controller`: The items, and which of them are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T, {required bool expanded})? iconOf`: The icon of an item; null for none.
- `bool showLine = false`: Whether lines connect the items.
- `Set<T>? checked`: The checked items, without those that have items inside them.
- `ValueChanged<Set<T>>? onCheckedChanged`: Called with the new checked items.
- `ValueChanged<T>? onActivate`: Called when an item without items inside it is pressed, and for any item with Enter.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = AntTreeController<String>(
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
      child: AntTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
