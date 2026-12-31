# Tree view: `NothingTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`NothingBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`NothingAccordion`](accordion.md) for a single level.
- [`NothingNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`NothingTree<T>(…)`

- `required NothingTreeController<T> controller`: The rows.
- `required String Function(T) labelOf`: The label of a row.
- `Widget? Function(T, {required bool expanded})? iconOf`: Builds what is before the label of a row.
- `ValueChanged<T>? onActivate`: Called when a row is opened with Enter, or when one without rows inside is pressed.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = NothingTreeController<String>(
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
      child: NothingTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
